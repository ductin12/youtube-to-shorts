"""
Processing job schemas for API requests and responses
"""

from pydantic import BaseModel
from typing import Optional, Dict, Any
from datetime import datetime


class ProcessingJobCreate(BaseModel):
    """Schema for creating a processing job"""
    video_id: int
    job_type: str
    input_data: Optional[Dict[str, Any]] = None


class ProcessingJobResponse(BaseModel):
    """Schema for processing job response"""
    id: int
    video_id: int
    job_type: str
    status: str
    progress: int
    input_data: Optional[Dict[str, Any]]
    output_data: Optional[Dict[str, Any]]
    error_message: Optional[str]
    started_at: Optional[datetime]
    completed_at: Optional[datetime]
    processing_time: Optional[int]
    created_at: datetime
    updated_at: Optional[datetime]
    
    class Config:
        from_attributes = True




