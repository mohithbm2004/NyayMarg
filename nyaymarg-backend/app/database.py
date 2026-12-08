"""
app/database.py — Async SQLAlchemy engine + session factory.
"""
from __future__ import annotations

import ssl
from typing import AsyncGenerator
from urllib.parse import parse_qs, urlencode, urlparse, urlunparse

from sqlalchemy.ext.asyncio import AsyncSession, async_sessionmaker, create_async_engine
from sqlalchemy import text

from app.config import settings


def _prepare_db_connection(raw_url: str) -> tuple[str, ssl.SSLContext | bool]:
    """
    Strips invalid URL query parameters (like sslmode) that asyncpg rejects,
    and returns a cleaned DATABASE_URL along with the appropriate SSL configuration.
    """
    if raw_url.startswith("sqlite"):
        return raw_url, False

    parsed = urlparse(raw_url)
    query_params = parse_qs(parsed.query)

    # Check if URL explicitly requested SSL via sslmode or ssl query parameters
    url_requests_ssl = any(param in query_params for param in ["sslmode", "ssl"])

    # Remove params that asyncpg does not accept directly in URL query string
    query_params.pop("sslmode", None)
    query_params.pop("ssl", None)

    clean_query = urlencode(query_params, doseq=True)
    clean_url = urlunparse(parsed._replace(query=clean_query))

    # Detect SSL requirement based on Azure cloud host or explicit SSL URL parameters
    is_azure = "postgres.database.azure.com" in raw_url or "azure.com" in raw_url

    if is_azure or url_requests_ssl:
        ssl_ctx = ssl.create_default_context()
        ssl_ctx.check_hostname = False
        ssl_ctx.verify_mode = ssl.CERT_NONE
        ssl_config: ssl.SSLContext | bool = ssl_ctx
    else:
        ssl_config = False

    return clean_url, ssl_config


_clean_db_url, _ssl_config = _prepare_db_connection(settings.DATABASE_URL)

_engine_kwargs: dict = {
    "echo": settings.DEBUG,
    "future": True,
}
if "postgres" in _clean_db_url:
    _connect_args: dict = {
        "command_timeout": 60,
        "server_settings": {
            "application_name": "nyaymarg_backend",
        },
    }
    if _ssl_config:
        _connect_args["ssl"] = _ssl_config

    _engine_kwargs.update({
        "pool_size": settings.DATABASE_POOL_SIZE,
        "max_overflow": settings.DATABASE_MAX_OVERFLOW,
        "connect_args": _connect_args,
    })

engine = create_async_engine(_clean_db_url, **_engine_kwargs)

AsyncSessionLocal = async_sessionmaker(
    engine,
    class_=AsyncSession,
    expire_on_commit=False,
    autoflush=False,
    autocommit=False,
)


async def get_db() -> AsyncGenerator[AsyncSession, None]:
    """FastAPI dependency — yields a session per request."""
    async with AsyncSessionLocal() as session:
        try:
            yield session
            await session.commit()
        except Exception:
            await session.rollback()
            raise


async def run_migrations() -> None:
    """
    Executes Alembic migrations programmatically up to 'head'.
    Runs Alembic command upgrade head safely in a separate thread pool
    to prevent event loop conflicts during FastAPI startup.
    """
    import asyncio
    import os
    from alembic import command
    from alembic.config import Config

    def _upgrade():
        base_dir = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
        alembic_ini_path = os.path.join(base_dir, "alembic.ini")
        if not os.path.exists(alembic_ini_path):
            raise FileNotFoundError(f"alembic.ini configuration not found at {alembic_ini_path}")
        alembic_cfg = Config(alembic_ini_path)
        command.upgrade(alembic_cfg, "head")

    await asyncio.to_thread(_upgrade)


async def create_tables() -> None:
    """Legacy helper for test suites — production schema creation should use run_migrations()."""
    from app.models.base import Base  # noqa: F401 — side-effect imports
    import app.models.user           # noqa: F401
    import app.models.court          # noqa: F401
    import app.models.judge          # noqa: F401
    import app.models.case           # noqa: F401
    import app.models.prediction     # noqa: F401
    import app.models.bookmark       # noqa: F401
    import app.models.notification   # noqa: F401
    import app.models.chat_message   # noqa: F401
    import app.models.ml_model       # noqa: F401
    import app.models.dataset        # noqa: F401
    import app.models.audit_log      # noqa: F401

    async with engine.begin() as conn:
        await conn.run_sync(Base.metadata.create_all)


async def check_db_connection() -> str:
    """Health-check helper — returns 'ok' or an error message."""
    try:
        async with AsyncSessionLocal() as session:
            await session.execute(text("SELECT 1"))
        return "ok"
    except Exception as exc:
        return f"error: {exc}"

