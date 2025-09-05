"""
Video schemas for API requests and responses
"""

from pydantic import BaseModel, HttpUrl, validator
from typing import Optional, List
from datetime import datetime


class VideoCreate(BaseModel):
    """Schema for creating a new video"""
    youtube_url: HttpUrl
    
    @validator('youtube_url')
    def validate_youtube_url(cls, v):
        url_str = str(v)
        if 'youtube.com' not in url_str and 'youtu.be' not in url_str:
            raise ValueError('Must be a valid YouTube URL')
        return v


class VideoUpdate(BaseModel):
    """Schema for updating video information"""
    title: Optional[str] = None
    description: Optional[str] = None
    processing_status: Optional[str] = None
    has_transcript: Optional[bool] = None
    transcript_path: Optional[str] = None


class VideoResponse(BaseModel):
    """Schema for video response"""
    id: int
    youtube_id: str
    title: str
    description: Optional[str]
    duration: Optional[float]
    thumbnail_url: Optional[str]
    channel_name: Optional[str]
    channel_id: Optional[str]
    view_count: Optional[int]
    like_count: Optional[int]
    published_at: Optional[datetime]
    has_transcript: bool
    transcript_path: Optional[str]
    processing_status: str
    created_at: datetime
    updated_at: Optional[datetime]
    
    class Config:
        from_attributes = True




