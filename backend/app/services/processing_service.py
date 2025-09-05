"""
Processing service for managing video processing jobs
"""

import logging
from typing import Dict, Any, Optional
from sqlalchemy.orm import Session
from datetime import datetime

from app.core.database import get_db
from app.models.processing_job import ProcessingJob
from app.models.video import Video
from app.models.short_video import ShortVideo
from app.services.video_service import VideoService
from app.core.logging_config import get_logger

logger = get_logger(__name__)


class ProcessingService:
    """Service for managing processing jobs"""
    
    def __init__(self):
        self.video_service = VideoService()
    
    async def process_job(self, job_id: int):
        """Process a specific job"""
        try:
            logger.info(f"Processing job: {job_id}")
            
            # Get database session
            db = next(get_db())
            
            # Get job from database
            job = db.query(ProcessingJob).filter(ProcessingJob.id == job_id).first()
            if not job:
                logger.error(f"Job not found: {job_id}")
                return
            
            # Update job status to running
            job.status = "running"
            job.started_at = datetime.utcnow()
            job.progress = 0
            db.commit()
            
            # Process based on job type
            if job.job_type == "transcript":
                await self._process_transcript_job(job, db)
            elif job.job_type == "analysis":
                await self._process_analysis_job(job, db)
            elif job.job_type == "cutting":
                await self._process_cutting_job(job, db)
            elif job.job_type == "metadata":
                await self._process_metadata_job(job, db)
            else:
                raise ValueError(f"Unknown job type: {job.job_type}")
            
            # Update job status to completed
            job.status = "completed"
            job.completed_at = datetime.utcnow()
            job.progress = 100
            if job.started_at:
                job.processing_time = int((job.completed_at - job.started_at).total_seconds())
            db.commit()
            
            logger.info(f"Job completed successfully: {job_id}")
            
        except Exception as e:
            logger.error(f"Error processing job {job_id}: {e}", exc_info=True)
            
            # Update job status to failed
            try:
                db = next(get_db())
                job = db.query(ProcessingJob).filter(ProcessingJob.id == job_id).first()
                if job:
                    job.status = "failed"
                    job.error_message = str(e)
                    job.completed_at = datetime.utcnow()
                    if job.started_at:
                        job.processing_time = int((job.completed_at - job.started_at).total_seconds())
                    db.commit()
            except Exception as db_error:
                logger.error(f"Error updating failed job status: {db_error}")
            
            raise
    
    async def _process_transcript_job(self, job: ProcessingJob, db: Session):
        """Process transcript download job"""
        try:
            logger.info(f"Processing transcript job: {job.id}")
            
            # Get video
            video = db.query(Video).filter(Video.id == job.video_id).first()
            if not video:
                raise ValueError(f"Video not found: {job.video_id}")
            
            # Update progress
            job.progress = 25
            db.commit()
            
            # Download transcript (this would be implemented in video service)
            # For now, just simulate
            await asyncio.sleep(1)
            
            # Update video status
            video.has_transcript = True
            video.processing_status = "transcript_completed"
            db.commit()
            
            job.progress = 50
            db.commit()
            
            logger.info(f"Transcript job completed: {job.id}")
            
        except Exception as e:
            logger.error(f"Error processing transcript job: {e}")
            raise
    
    async def _process_analysis_job(self, job: ProcessingJob, db: Session):
        """Process content analysis job"""
        try:
            logger.info(f"Processing analysis job: {job.id}")
            
            # Get video
            video = db.query(Video).filter(Video.id == job.video_id).first()
            if not video:
                raise ValueError(f"Video not found: {job.video_id}")
            
            # Update progress
            job.progress = 25
            db.commit()
            
            # Analyze content (this would be implemented in AI service)
            # For now, just simulate
            await asyncio.sleep(2)
            
            # Update video status
            video.processing_status = "analysis_completed"
            db.commit()
            
            job.progress = 50
            db.commit()
            
            logger.info(f"Analysis job completed: {job.id}")
            
        except Exception as e:
            logger.error(f"Error processing analysis job: {e}")
            raise
    
    async def _process_cutting_job(self, job: ProcessingJob, db: Session):
        """Process video cutting job"""
        try:
            logger.info(f"Processing cutting job: {job.id}")
            
            # Get video
            video = db.query(Video).filter(Video.id == job.video_id).first()
            if not video:
                raise ValueError(f"Video not found: {job.video_id}")
            
            # Update progress
            job.progress = 25
            db.commit()
            
            # Cut video segments (this would be implemented in video service)
            # For now, just simulate
            await asyncio.sleep(3)
            
            # Update video status
            video.processing_status = "cutting_completed"
            db.commit()
            
            job.progress = 50
            db.commit()
            
            logger.info(f"Cutting job completed: {job.id}")
            
        except Exception as e:
            logger.error(f"Error processing cutting job: {e}")
            raise
    
    async def _process_metadata_job(self, job: ProcessingJob, db: Session):
        """Process metadata generation job"""
        try:
            logger.info(f"Processing metadata job: {job.id}")
            
            # Get short video
            short_video = db.query(ShortVideo).filter(ShortVideo.id == job.video_id).first()
            if not short_video:
                raise ValueError(f"Short video not found: {job.video_id}")
            
            # Update progress
            job.progress = 25
            db.commit()
            
            # Generate metadata (this would be implemented in AI service)
            # For now, just simulate
            await asyncio.sleep(1)
            
            # Update short video status
            short_video.is_processed = True
            db.commit()
            
            job.progress = 50
            db.commit()
            
            logger.info(f"Metadata job completed: {job.id}")
            
        except Exception as e:
            logger.error(f"Error processing metadata job: {e}")
            raise
    
    async def create_processing_job(
        self, 
        video_id: int, 
        job_type: str, 
        input_data: Dict[str, Any] = None
    ) -> ProcessingJob:
        """Create a new processing job"""
        try:
            logger.info(f"Creating processing job: {job_type} for video {video_id}")
            
            db = next(get_db())
            
            job = ProcessingJob(
                video_id=video_id,
                job_type=job_type,
                input_data=input_data or {},
                status="pending"
            )
            
            db.add(job)
            db.commit()
            db.refresh(job)
            
            logger.info(f"Processing job created: {job.id}")
            return job
            
        except Exception as e:
            logger.error(f"Error creating processing job: {e}", exc_info=True)
            raise
    
    async def get_job_status(self, job_id: int) -> Optional[Dict[str, Any]]:
        """Get job status"""
        try:
            db = next(get_db())
            job = db.query(ProcessingJob).filter(ProcessingJob.id == job_id).first()
            
            if not job:
                return None
            
            return {
                "id": job.id,
                "video_id": job.video_id,
                "job_type": job.job_type,
                "status": job.status,
                "progress": job.progress,
                "error_message": job.error_message,
                "started_at": job.started_at,
                "completed_at": job.completed_at,
                "processing_time": job.processing_time
            }
            
        except Exception as e:
            logger.error(f"Error getting job status: {e}", exc_info=True)
            return None




