"""
One-time data ingestion script.
Run manually: python scripts/ingest_data.py

Uses its own synchronous SQLAlchemy engine (separate from the async backend)
so that pandas .to_sql() works without asyncio complexity.
"""
import os
import sys
import pandas as pd
from sqlalchemy import create_engine
from sqlalchemy.orm import declarative_base
from dotenv import load_dotenv

# ── path setup ────────────────────────────────────────────────────────────────
base_dir    = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
backend_dir = os.path.join(base_dir, "backend")
sys.path.insert(0, backend_dir)

# Load .env from project root
env_path = os.path.join(base_dir, ".env")
load_dotenv(env_path if os.path.exists(env_path) else None)

# ── import ORM models ─────────────────────────────────────────────────────────
import models  # noqa: E402  (models use declarative Base from database.py)

def get_sync_engine():
    """Build a synchronous SQLAlchemy engine from DATABASE_URL."""
    url = os.getenv("DATABASE_URL", "")
    if not url:
        raise RuntimeError("DATABASE_URL environment variable is not set.")

    # Normalise to synchronous psycopg2 driver
    for async_prefix, sync_prefix in [
        ("postgresql+asyncpg://", "postgresql://"),
        ("postgres://",           "postgresql://"),
    ]:
        if url.startswith(async_prefix):
            url = url.replace(async_prefix, sync_prefix, 1)
            break

    return create_engine(url, pool_pre_ping=True)


def main():
    print("=== NyayMarg Data Ingestion ===")

    try:
        engine = get_sync_engine()
    except RuntimeError as e:
        print(f"Error: {e}")
        sys.exit(1)

    # ── schema ────────────────────────────────────────────────────────────────
    print("Dropping old tables…")
    models.Base.metadata.drop_all(bind=engine)
    print("Creating tables from models…")
    models.Base.metadata.create_all(bind=engine)

    # ── CSV paths ─────────────────────────────────────────────────────────────
    dataset_dir = os.path.join(base_dir, "Dataset")
    courts_csv  = os.path.join(dataset_dir, "courts.csv")
    judges_csv  = os.path.join(dataset_dir, "judges.csv")
    cases_csv   = os.path.join(dataset_dir, "cases.csv")

    for path, label in [(courts_csv, "courts"), (judges_csv, "judges"), (cases_csv, "cases")]:
        if not os.path.exists(path):
            print(f"  ⚠ Skipping {label}: {path} not found.")

    # ── upload ────────────────────────────────────────────────────────────────
    try:
        print("Uploading courts…")
        df_courts = pd.read_csv(courts_csv)
        df_courts.to_sql("courts", con=engine, if_exists="append", index=False, chunksize=500)
        print(f"  ✓ {len(df_courts)} courts inserted.")

        print("Uploading judges…")
        df_judges = pd.read_csv(judges_csv)
        df_judges.to_sql("judges", con=engine, if_exists="append", index=False, chunksize=500)
        print(f"  ✓ {len(df_judges)} judges inserted.")

        print("Uploading cases…")
        df_cases = pd.read_csv(cases_csv, low_memory=False)
        if "filing_date" in df_cases.columns:
            df_cases["filing_date"] = pd.to_datetime(
                df_cases["filing_date"], errors="coerce"
            ).dt.date
        df_cases.to_sql("cases", con=engine, if_exists="append", index=False, chunksize=500)
        print(f"  ✓ {len(df_cases)} cases inserted.")

        print("\n✅ Ingestion complete.")
    except Exception as e:
        print(f"\n❌ Error during ingestion: {e}")
        sys.exit(1)


if __name__ == "__main__":
    main()
