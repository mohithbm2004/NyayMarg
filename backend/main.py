import logging
from contextlib import asynccontextmanager
from typing import List, Optional

import faiss
import numpy as np
from fastapi import FastAPI, Depends, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
from sentence_transformers import SentenceTransformer
from sqlalchemy import func, text
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy.future import select

from database import engine, Base, get_db, AsyncSessionLocal
from models import Court, Judge, Case

logging.basicConfig(level=logging.INFO, format="%(asctime)s [%(levelname)s] %(message)s")
logger = logging.getLogger(__name__)

# ---------------------------------------------------------------------------
# Sentence-Transformer model — loaded once at module import (CPU-only, ~80MB)
# ---------------------------------------------------------------------------
logger.info("Loading SentenceTransformer model (all-MiniLM-L6-v2)…")
_st_model = SentenceTransformer("all-MiniLM-L6-v2")
logger.info("SentenceTransformer model ready.")


# ---------------------------------------------------------------------------
# Helpers: fetch + embed + index
# ---------------------------------------------------------------------------

async def fetch_cases_for_similarity(session: AsyncSession) -> list[dict]:
    """Fetch up to 1500 cases from PostgreSQL for building the FAISS index."""
    result = await session.execute(
        text(
            "SELECT case_id, case_title, case_type, court_name, state, "
            "outcome, filing_date, case_summary "
            "FROM cases "
            "WHERE case_summary IS NOT NULL AND case_summary != '' "
            "LIMIT 1500"
        )
    )
    rows = result.fetchall()
    return [dict(r._mapping) for r in rows]


def build_faiss_index(cases: list[dict]):
    """Encode case summaries and build an in-memory FAISS IndexFlatL2."""
    texts = [c["case_summary"] or "" for c in cases]
    logger.info("Encoding %d case summaries…", len(texts))
    embeddings = _st_model.encode(
        texts,
        batch_size=32,
        show_progress_bar=False,
        convert_to_numpy=True,
    ).astype("float32")

    dim = embeddings.shape[1]
    index = faiss.IndexFlatL2(dim)
    index.add(embeddings)
    logger.info("FAISS index built: %d vectors, dim=%d", index.ntotal, dim)
    return index, cases


# ---------------------------------------------------------------------------
# FastAPI lifespan — build FAISS on startup, store in app.state
# ---------------------------------------------------------------------------

@asynccontextmanager
async def lifespan(app: FastAPI):
    # ------- startup -------
    logger.info("Creating DB tables (if not exist)…")
    async with engine.begin() as conn:
        await conn.run_sync(Base.metadata.create_all)

    logger.info("Fetching cases from DB for similarity index…")
    app.state.sim_index = None
    app.state.sim_metadata = []

    try:
        async with AsyncSessionLocal() as session:
            cases = await fetch_cases_for_similarity(session)

        if cases:
            idx, meta = build_faiss_index(cases)
            app.state.sim_index = idx
            app.state.sim_metadata = meta
            logger.info("Similarity engine ready. %d cases indexed.", len(meta))
        else:
            logger.warning("No cases found in DB — similarity engine disabled.")
    except Exception as exc:
        logger.error("Failed to build FAISS index: %s", exc)

    yield  # -------- app runs --------

    # ------- shutdown -------
    await engine.dispose()
    logger.info("Engine disposed.")


# ---------------------------------------------------------------------------
# App
# ---------------------------------------------------------------------------

app = FastAPI(title="NyayMarg API", version="2.0", lifespan=lifespan)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)


# ---------------------------------------------------------------------------
# Pydantic models
# ---------------------------------------------------------------------------

class SimilarRequest(BaseModel):
    query: str
    top_n: int = 5

class PredictRiskRequest(BaseModel):
    judge_strength: int
    pending_cases: int
    monthly_filing_rate: int
    monthly_disposal_rate: int
    avg_disposal_time_days: int
    infrastructure_score: float
    digitization_level: float


# ---------------------------------------------------------------------------
# Courts endpoints
# ---------------------------------------------------------------------------

@app.get("/api/v1/courts")
async def get_courts(
    state: Optional[str] = None,
    court_type: Optional[str] = None,
    risk: Optional[str] = None,
    page: int = 1,
    page_size: int = 20,
    db: AsyncSession = Depends(get_db),
):
    stmt = select(Court)
    if state and state != "All":
        stmt = stmt.where(Court.state == state)
    if court_type and court_type != "All":
        stmt = stmt.where(Court.court_type == court_type)
    if risk and risk != "All":
        stmt = stmt.where(Court.risk_category == risk)
    
    # Simple pagination
    offset = (page - 1) * page_size
    stmt = stmt.offset(offset).limit(page_size)
    
    result = await db.execute(stmt)
    items = result.scalars().all()
    
    # Count total for pagination (optional but good)
    # count_stmt = select(func.count()).select_from(Court)
    # ...
    
    return {"items": items, "page": page, "page_size": page_size}


@app.get("/api/v1/courts/stats")
async def get_court_stats(db: AsyncSession = Depends(get_db)):
    stmt = select(
        Court.state,
        func.count(Court.court_id).label("court_count"),
        func.sum(Court.pending_cases).label("total_pending_cases"),
    ).group_by(Court.state)
    result = await db.execute(stmt)
    rows = result.fetchall()
    return [
        {"state": r[0], "court_count": r[1], "total_pending_cases": r[2]}
        for r in rows
    ]


@app.get("/api/v1/courts/{court_id}")
async def get_court_by_id(court_id: str, db: AsyncSession = Depends(get_db)):
    result = await db.execute(select(Court).where(Court.court_id == court_id))
    court = result.scalars().first()
    if not court:
        raise HTTPException(status_code=404, detail="Court not found")
    return court


@app.get("/api/v1/courts/{court_id}/judges")
async def get_court_judges(court_id: str, db: AsyncSession = Depends(get_db)):
    result = await db.execute(select(Judge).where(Judge.court_id == court_id))
    return result.scalars().all()


@app.get("/api/v1/courts/{court_id}/cases")
async def get_court_cases(court_id: str, page: int = 1, db: AsyncSession = Depends(get_db)):
    page_size = 10
    offset = (page - 1) * page_size
    stmt = select(Case).where(Case.court_id == court_id).offset(offset).limit(page_size)
    result = await db.execute(stmt)
    items = result.scalars().all()
    return {"items": items}


@app.post("/api/v1/courts/predict-risk")
async def predict_risk(request: PredictRiskRequest):
    # Core ratios
    backlog_pressure = request.pending_cases / ((request.monthly_disposal_rate * 12) + 1)
    disposal_efficiency = request.monthly_disposal_rate / (request.monthly_filing_rate + 1)
    judge_load = request.pending_cases / (request.judge_strength + 1)

    # Normalize components
    pressure_score = min(1.0, backlog_pressure / 2)
    efficiency_score = 1 - min(1.0, disposal_efficiency)
    load_score = min(1.0, judge_load / 2000)
    infra_penalty = (10 - request.infrastructure_score) / 10
    digital_penalty = (1 - request.digitization_level)
    delay_penalty = min(1.0, request.avg_disposal_time_days / 500)

    # Final risk score
    risk_score = (
        0.25 * pressure_score +
        0.20 * efficiency_score +
        0.15 * load_score +
        0.15 * infra_penalty +
        0.10 * digital_penalty +
        0.15 * delay_penalty
    )

    if risk_score < 0.33:
        risk_label = "Low Risk"
    elif risk_score < 0.66:
        risk_label = "Moderate Risk"
    else:
        risk_label = "High Risk"

    risk_probability = round(risk_score * 100, 2)

    return {
        "risk_label": risk_label,
        "risk_probability": risk_probability,
        "risk_score": round(risk_score, 2),
        "contributing_factors": {
            "backlog_pressure": round(pressure_score, 2),
            "efficiency": round(efficiency_score, 2),
            "judge_load": round(load_score, 2),
            "infrastructure_penalty": round(infra_penalty, 2),
            "digitization_penalty": round(digital_penalty, 2),
            "delay_penalty": round(delay_penalty, 2)
        }
    }


# ---------------------------------------------------------------------------
# Judges endpoints
# ---------------------------------------------------------------------------

@app.get("/api/v1/judges")
async def get_judges(
    state: Optional[str] = None,
    specialization: Optional[str] = None,
    page: int = 1,
    page_size: int = 20,
    db: AsyncSession = Depends(get_db),
):
    stmt = select(Judge)
    if state and state != "All":
        stmt = stmt.where(Judge.state == state)
    if specialization and specialization != "All":
        stmt = stmt.where(Judge.specialization == specialization)
    
    offset = (page - 1) * page_size
    stmt = stmt.offset(offset).limit(page_size)
    
    result = await db.execute(stmt)
    items = result.scalars().all()
    return {"items": items, "page": page, "page_size": page_size}


@app.get("/api/v1/judges/leaderboard")
async def get_judge_leaderboard(db: AsyncSession = Depends(get_db)):
    result = await db.execute(
        select(Judge).order_by(Judge.rating_score.desc()).limit(10)
    )
    return result.scalars().all()


@app.get("/api/v1/judges/performance")
async def get_judge_performance(db: AsyncSession = Depends(get_db)):
    stmt = select(
        Judge.specialization,
        func.avg(Judge.reversal_rate).label("avg_reversal_rate"),
        func.avg(Judge.bias_index).label("avg_bias_index"),
    ).group_by(Judge.specialization)
    result = await db.execute(stmt)
    rows = result.fetchall()
    return [
        {
            "specialization": r[0],
            "avg_reversal_rate": round(float(r[1] or 0), 4),
            "avg_bias_index": round(float(r[2] or 0), 4),
        }
        for r in rows
    ]


@app.get("/api/v1/judges/{judge_id}")
async def get_judge_by_id(judge_id: str, db: AsyncSession = Depends(get_db)):
    result = await db.execute(select(Judge).where(Judge.judge_id == judge_id))
    judge = result.scalars().first()
    if not judge:
        raise HTTPException(status_code=404, detail="Judge not found")
    return judge


# ---------------------------------------------------------------------------
# Cases endpoints
# ---------------------------------------------------------------------------

@app.get("/api/v1/cases")
async def get_cases(
    case_type: Optional[str] = None,
    status: Optional[str] = None,
    state: Optional[str] = None,
    court_id: Optional[str] = None,
    search: Optional[str] = None,
    limit: int = 10,
    offset: int = 0,
    db: AsyncSession = Depends(get_db),
):
    stmt = select(Case)
    if case_type:
        stmt = stmt.where(Case.case_type == case_type)
    if status:
        stmt = stmt.where(Case.status == status)
    if state:
        stmt = stmt.where(Case.state == state)
    if court_id:
        stmt = stmt.where(Case.court_id == court_id)
    if search:
        pattern = f"%{search}%"
        stmt = stmt.where(
            (Case.case_title.ilike(pattern)) | (Case.case_summary.ilike(pattern))
        )
    stmt = stmt.offset(offset).limit(limit)
    result = await db.execute(stmt)
    return result.scalars().all()


# ---------------------------------------------------------------------------
# Similarity / FAISS endpoints
# ---------------------------------------------------------------------------

@app.post("/api/v1/similar/search")
async def search_similar(request: SimilarRequest):
    """
    Accepts a free-text legal query and returns the top-N similar cases
    using an in-memory FAISS index built from the database at startup.
    """
    sim_index = app.state.sim_index
    sim_metadata = app.state.sim_metadata

    if sim_index is None or not sim_metadata:
        raise HTTPException(
            status_code=503,
            detail="Similarity engine is not ready. DB may still be loading.",
        )

    if not request.query.strip():
        raise HTTPException(status_code=400, detail="Query must not be empty.")

    top_n = max(1, min(request.top_n, 20))  # clamp 1–20

    query_vec = _st_model.encode([request.query]).astype("float32")
    distances, indices = sim_index.search(query_vec, top_n)

    results: List[dict] = []
    for rank, (idx, dist) in enumerate(zip(indices[0], distances[0])):
        if idx < 0 or idx >= len(sim_metadata):
            continue
        case = sim_metadata[idx]
        filing = case.get("filing_date")
        results.append(
            {
                "rank": rank + 1,
                "case_id": case.get("case_id"),
                "case_title": case.get("case_title"),
                "case_type": case.get("case_type"),
                "court_name": case.get("court_name"),
                "state": case.get("state"),
                "outcome_label": case.get("outcome"),
                "similarity_score": round(float(1.0 / (1.0 + dist)), 4),
                "filing_date": str(filing) if filing else None,
            }
        )

    return {"query": request.query, "results": results}


@app.get("/api/v1/similar/status")
async def similarity_status():
    """Health-check for the in-memory FAISS index."""
    idx = app.state.sim_index
    meta = app.state.sim_metadata
    return {
        "ready": idx is not None,
        "indexed_cases": idx.ntotal if idx else 0,
        "metadata_count": len(meta),
    }
