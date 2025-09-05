"""
Main API router
"""

from fastapi import APIRouter
from app.api.endpoints import videos, processing, shorts

# Create main API router
api_router = APIRouter()

# Include endpoint routers
api_router.include_router(
    videos.router,
    prefix="/videos",
    tags=["videos"]
)

api_router.include_router(
    processing.router,
    prefix="/processing",
    tags=["processing"]
)

api_router.include_router(
    shorts.router,
    prefix="/shorts",
    tags=["shorts"]
)

