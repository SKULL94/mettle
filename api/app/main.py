import asyncio
import contextlib
import logging
from collections.abc import AsyncIterator
from contextlib import asynccontextmanager

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from .api.public import router as public_router
from .api.v1.routes import router as v1_router
from .config import get_settings
from .data.catalog import content_counts, content_sources
from .graph.build import build_graph
from .session import registry
from .store import pool
from .store.checkpointer import open_checkpointer

# 10.0.2.2 is how the Android emulator reaches the host machine.
LOCAL_ORIGINS = r"http://(localhost|127\.0\.0\.1|10\.0\.2\.2)(:\d+)?"

log = logging.getLogger("mettle")


@asynccontextmanager
async def lifespan(app: FastAPI) -> AsyncIterator[None]:
    settings = get_settings()
    logging.basicConfig(
        level=getattr(logging, settings.log_level.upper(), logging.INFO),
        format="%(asctime)s %(levelname)s %(name)s %(message)s",
    )

    log.info(
        "starting version=%s model=%s configured=%s",
        settings.version,
        settings.anthropic_model,
        settings.has_api_key,
    )

    counts = content_counts()
    log.info(
        "question content topics=%s questions=%s answer_keys=%s seeds=%s sources=%s",
        counts["topics"],
        counts["questions"],
        counts["answer_keys"],
        counts["seeds"],
        content_sources(),
    )
    if counts["questions"] == 0 and counts["seeds"] == 0:
        log.warning(
            "question_bank.yaml and question_seeds.yaml were not found in app/data or "
            "/etc/secrets; every question will be generated from topics.yaml alone"
        )

    if not settings.has_api_key:
        log.warning("ANTHROPIC_API_KEY is not set; POST /v1/sessions will return 503")

    if not settings.auth_enforced:
        log.warning("SUPABASE_URL is not set; every request runs as a single local user")
    elif settings.checkpoint_backend != "postgres":
        raise RuntimeError(
            "SUPABASE_URL is set but DATABASE_URL is not postgres: quotas and the spend cap "
            "would silently not be enforced. Point DATABASE_URL at Supabase."
        )

    async with open_checkpointer(settings) as checkpointer:
        registry.set_graph(build_graph(checkpointer))
        await pool.open_pool(settings)
        sweeper = asyncio.create_task(registry.sweep_idle())
        try:
            yield
        finally:
            sweeper.cancel()
            with contextlib.suppress(asyncio.CancelledError):
                await sweeper
            await registry.close_all()
            await pool.close_pool()

    log.info("shutdown complete")


def create_app() -> FastAPI:
    settings = get_settings()

    app = FastAPI(
        title="Mettle API",
        version=settings.version,
        lifespan=lifespan,
    )

    app.add_middleware(
        CORSMiddleware,
        allow_origins=settings.origins,
        allow_origin_regex=LOCAL_ORIGINS,
        allow_credentials=False,
        allow_methods=["*"],
        allow_headers=["*"],
    )

    app.include_router(v1_router, prefix="/v1")
    app.include_router(public_router)

    @app.get("/healthz")
    async def healthz() -> dict[str, str | bool]:
        return {
            "status": "ok",
            "model": settings.anthropic_model,
            "checkpointer": settings.checkpoint_backend,
            "configured": settings.has_api_key,
        }

    return app


app = create_app()
