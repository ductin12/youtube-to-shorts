"""
Video model for storing YouTube video information
"""

from sqlalchemy import Column, Integer, String, Text, DateTime, Boolean, Float
from sqlalchemy.sql import func
from sqlalchemy.orm import relationship

from app.core.database import Base


class Video(Base):
    """Video model"""
    
    __tablename__ = "videos"
    
    id = Column(Integer, primary_key=True, index=True)
    youtube_id = Column(String(50), unique=True, index=True, nullable=False)
    title = Column(String(500), nullable=False)
    description = Column(Text)
    duration = Column(Float)  # in seconds
    thumbnail_url = Column(String(500))
    channel_name = Column(String(200))
    channel_id = Column(String(100))
    view_count = Column(Integer)
    like_count = Column(Integer)
    published_at = Column(DateTime)
    
    # Processing status
    has_transcript = Column(Boolean, default=False)
    transcript_path = Column(String(500))
    processing_status = Column(String(50), default="pending")  # pending, processing, completed, failed
    
    # Timestamps
    created_at = Column(DateTime(timezone=True), server_default=func.now())
    updated_at = Column(DateTime(timezone=True), onupdate=func.now())
    
    # Relationships
    processing_jobs = relationship("ProcessingJob", back_populates="video")
    short_videos = relationship("ShortVideo", back_populates="original_video")
    
    def __repr__(self):
        return f"<Video(id={self.id}, youtube_id='{self.youtube_id}', title='{self.title[:50]}...')>"

