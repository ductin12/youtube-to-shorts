"""
Processing endpoints for video processing jobs
"""

from fastapi import APIRouter, Depends, HTTPException, BackgroundTasks
from sqlalchemy.orm import Session
from typing import List, Optional
import logging

from app.core.database import get_db
from app.models.processing_job import ProcessingJob
from app.schemas.processing import ProcessingJobResponse, ProcessingJobCreate
from app.services.processing_service import ProcessingService
from app.core.logging_config import get_logger

router = APIRouter()
logger = get_logger(__name__)


@router.post("/", response_model=ProcessingJobResponse)
async def create_processing_job(
    job_data: ProcessingJobCreate,
    background_tasks: BackgroundTasks,
    db: Session = Depends(get_db)
):
    """Tạo job xử lý mới"""
    try:
        logger.info(f"Creating processing job for video {job_data.video_id}")
        
        # Create processing job
        job = ProcessingJob(
            video_id=job_data.video_id,
            job_type=job_data.job_type,
            input_data=job_data.input_data
        )
        
        db.add(job)
        db.commit()
        db.refresh(job)
        
        # Start background processing
        background_tasks.add_task(
            process_job_background,
            job.id
        )
        
        logger.info(f"Processing job created: {job.id}")
        return ProcessingJobResponse.from_orm(job)
        
    except Exception as e:
        logger.error(f"Error creating processing job: {e}", exc_info=True)
        raise HTTPException(status_code=500, detail=str(e))


@router.get("/{job_id}", response_model=ProcessingJobResponse)
async def get_processing_job(job_id: int, db: Session = Depends(get_db)):
    """Lấy thông tin job xử lý"""
    job = db.query(ProcessingJob).filter(ProcessingJob.id == job_id).first()
    if not job:
        raise HTTPException(status_code=404, detail="Processing job not found")
    return ProcessingJobResponse.from_orm(job)


@router.get("/", response_model=List[ProcessingJobResponse])
async def list_processing_jobs(
    video_id: Optional[int] = None,
    status: Optional[str] = None,
    skip: int = 0,
    limit: int = 100,
    db: Session = Depends(get_db)
):
    """Lấy danh sách job xử lý"""
    query = db.query(ProcessingJob)
    
    if video_id:
        query = query.filter(ProcessingJob.video_id == video_id)
    if status:
        query = query.filter(ProcessingJob.status == status)
    
    jobs = query.offset(skip).limit(limit).all()
    return [ProcessingJobResponse.from_orm(job) for job in jobs]


@router.put("/{job_id}/status")
async def update_job_status(
    job_id: int,
    status: str,
    progress: Optional[int] = None,
    error_message: Optional[str] = None,
    db: Session = Depends(get_db)
):
    """Cập nhật trạng thái job"""
    job = db.query(ProcessingJob).filter(ProcessingJob.id == job_id).first()
    if not job:
        raise HTTPException(status_code=404, detail="Processing job not found")
    
    job.status = status
    if progress is not None:
        job.progress = progress
    if error_message:
        job.error_message = error_message
    
    db.commit()
    db.refresh(job)
    
    logger.info(f"Job {job_id} status updated to {status}")
    return {"message": "Status updated successfully"}


@router.delete("/{job_id}")
async def delete_processing_job(job_id: int, db: Session = Depends(get_db)):
    """Xóa job xử lý"""
    job = db.query(ProcessingJob).filter(ProcessingJob.id == job_id).first()
    if not job:
        raise HTTPException(status_code=404, detail="Processing job not found")
    
    db.delete(job)
    db.commit()
    
    return {"message": "Processing job deleted successfully"}


async def process_job_background(job_id: int):
    """Background task để xử lý job"""
    try:
        logger.info(f"Starting background processing for job {job_id}")
        
        processing_service = ProcessingService()
        await processing_service.process_job(job_id)
        
        logger.info(f"Background processing completed for job {job_id}")
        
    except Exception as e:
        logger.error(f"Background processing failed for job {job_id}: {e}", exc_info=True)




