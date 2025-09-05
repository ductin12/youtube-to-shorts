"""
Short video model for storing generated YouTube Shorts
"""

from sqlalchemy import Column, Integer, String, Text, DateTime, Boolean, ForeignKey, Float, JSON
from sqlalchemy.sql import func
from sqlalchemy.orm import relationship

from app.core.database import Base


class ShortVideo(Base):
    """Short video model"""
    
    __tablename__ = "short_videos"
    
    id = Column(Integer, primary_key=True, index=True)
    original_video_id = Column(Integer, ForeignKey("videos.id"), nullable=False)
    
    # Video details
    title = Column(String(200), nullable=False)
    description = Column(Text)
    hashtags = Column(JSON)  # List of hashtags
    duration = Column(Float)  # in seconds
    start_time = Column(Float)  # Start time in original video
    end_time = Column(Float)  # End time in original video
    
    # File paths
    video_path = Column(String(500))
    thumbnail_path = Column(String(500))
    
    # SEO and metadata
    seo_score = Column(Float)  # AI-generated SEO score
    engagement_score = Column(Float)  # Predicted engagement score
    keywords = Column(JSON)  # Extracted keywords
    
    # Status
    is_processed = Column(Boolean, default=False)
    is_downloaded = Column(Boolean, default=False)
    
    # Timestamps
    created_at = Column(DateTime(timezone=True), server_default=func.now())
    updated_at = Column(DateTime(timezone=True), onupdate=func.now())
    
    # Relationships
    original_video = relationship("Video", back_populates="short_videos")
    
    def __repr__(self):
        return f"<ShortVideo(id={self.id}, title='{self.title[:30]}...', duration={self.duration}s)>"

