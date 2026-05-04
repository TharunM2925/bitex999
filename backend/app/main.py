"""
FastAPI application factory with lifespan, middleware, routers, and OpenAPI config.
"""
import logging
from contextlib import asynccontextmanager
from pathlib import Path

from fastapi import FastAPI
from fastapi.responses import HTMLResponse

from app.config import get_settings
from app.exceptions import register_exception_handlers
from app.middleware import register_middleware
from app.redis_client import close_redis, init_redis
from app.routers import auth, users, addresses, restaurants, menu, cart, orders, reviews, coupons
from app.routers.delivery import kyc, profile, admin_kyc, duty, assignments

settings = get_settings()

logging.basicConfig(
    level=logging.DEBUG if settings.DEBUG else logging.INFO,
    format="%(asctime)s | %(levelname)-8s | %(name)s | %(message)s",
)
logger = logging.getLogger(__name__)


@asynccontextmanager
async def lifespan(app: FastAPI):
    logger.info("🚀  %s v%s starting…", settings.APP_NAME, settings.APP_VERSION)
    await init_redis()
    yield
    await close_redis()
    logger.info("🛑  %s shut down", settings.APP_NAME)


app = FastAPI(
    title=settings.APP_NAME,
    version=settings.APP_VERSION,
    description="Production-grade Zomato customer API: OTP auth, restaurant discovery, cart, orders, reviews.",
    docs_url="/docs",
    redoc_url="/redoc",
    lifespan=lifespan,
    redirect_slashes=False,
)

register_middleware(app)
register_exception_handlers(app)

# ── Routers ───────────────────────────────────────────────────────────────────
app.include_router(auth.router)
app.include_router(users.router)
app.include_router(addresses.router)
app.include_router(restaurants.router)
app.include_router(menu.router)
app.include_router(cart.router)
app.include_router(orders.router)
app.include_router(reviews.router)
app.include_router(coupons.router)
app.include_router(kyc.router)
app.include_router(profile.router)
app.include_router(admin_kyc.router)
app.include_router(duty.router)
app.include_router(assignments.router)

import os
from fastapi.staticfiles import StaticFiles

os.makedirs("uploads", exist_ok=True)
app.mount("/uploads", StaticFiles(directory="uploads"), name="uploads")
# ── Health ────────────────────────────────────────────────────────────────────
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import text
from fastapi import Depends
from app.database import get_db
from app.redis_client import get_redis
import redis.asyncio as aioredis

@app.get("/api/v1/health", tags=["Health"], include_in_schema=True)
async def health(
    db: AsyncSession = Depends(get_db),
    redis: aioredis.Redis = Depends(get_redis),
) -> dict:
    from datetime import UTC, datetime
    db_status = "ok"
    redis_status = "ok"

    try:
        await db.execute(text("SELECT 1"))
    except Exception as e:
        logger.error("DB health check failed: %s", e)
        db_status = "error"

    try:
        await redis.ping()
    except Exception as e:
        logger.error("Redis health check failed: %s", e)
        redis_status = "error"

    overall = "ok" if db_status == "ok" and redis_status == "ok" else "degraded"
    return {
        "success": True,
        "data": {
            "status": overall,
            "db": db_status,
            "redis": redis_status,
            "version": settings.APP_VERSION,
            "timestamp": datetime.now(UTC).isoformat(),
        },
    }


# ── Frontend test UI ──────────────────────────────────────────────────────────
_STATIC = Path(__file__).parent.parent / "static" / "index.html"


@app.get("/", response_class=HTMLResponse, include_in_schema=False)
async def frontend() -> HTMLResponse:
    return HTMLResponse(content=_STATIC.read_text(encoding="utf-8"))
