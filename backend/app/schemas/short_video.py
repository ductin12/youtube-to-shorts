"""
Short video schemas for API requests and responses
"""

from pydantic import BaseModel
from typing import Optional, List, Dict, Any
from datetime import datetime


class ShortVideoCreate(BaseModel):
    """Schema for creating a short video"""
    original_video_id: int
    title: str
    description: Optional[str] = None
    hashtags: Optional[List[str]] = None
    duration: float
    start_time: float
    end_time: float
    keywords: Optional[List[str]] = None


class ShortVideoResponse(BaseModel):
    """Schema for short video response"""
    id: int
    original_video_id: int
    title: str
    description: Optional[str]
    hashtags: Optional[List[str]]
    duration: float
    start_time: float
    end_time: float
    video_path: Optional[str]
    thumbnail_path: Optional[str]
    seo_score: Optional[float]
    engagement_score: Optional[float]
    keywords: Optional[List[str]]
    is_processed: bool
    is_downloaded: bool
    created_at: datetime
    updated_at: Optional[datetime]
    
    class Config:
        from_attributes = True




