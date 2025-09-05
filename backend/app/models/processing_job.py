"""
Processing job model for tracking video processing tasks
"""

from sqlalchemy import Column, Integer, String, Text, DateTime, Boolean, ForeignKey, JSON
from sqlalchemy.sql import func
from sqlalchemy.orm import relationship

from app.core.database import Base


class ProcessingJob(Base):
    """Processing job model"""
    
    __tablename__ = "processing_jobs"
    
    id = Column(Integer, primary_key=True, index=True)
    video_id = Column(Integer, ForeignKey("videos.id"), nullable=False)
    
    # Job details
    job_type = Column(String(50), nullable=False)  # transcript, analysis, cutting, etc.
    status = Column(String(50), default="pending")  # pending, running, completed, failed
    progress = Column(Integer, default=0)  # 0-100
    
    # Job data
    input_data = Column(JSON)  # Input parameters
    output_data = Column(JSON)  # Output results
    error_message = Column(Text)
    
    # Processing info
    started_at = Column(DateTime(timezone=True))
    completed_at = Column(DateTime(timezone=True))
    processing_time = Column(Integer)  # in seconds
    
    # Timestamps
    created_at = Column(DateTime(timezone=True), server_default=func.now())
    updated_at = Column(DateTime(timezone=True), onupdate=func.now())
    
    # Relationships
    video = relationship("Video", back_populates="processing_jobs")
    
    def __repr__(self):
        return f"<ProcessingJob(id={self.id}, video_id={self.video_id}, type='{self.job_type}', status='{self.status}')>"

