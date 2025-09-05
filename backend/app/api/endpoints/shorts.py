"""
Short video endpoints for generated YouTube Shorts
"""

from fastapi import APIRouter, Depends, HTTPException, Response
from sqlalchemy.orm import Session
from typing import List, Optional
import logging
import os
from pathlib import Path

from app.core.database import get_db
from app.models.short_video import ShortVideo
from app.schemas.short_video import ShortVideoResponse, ShortVideoCreate
from app.services.short_video_service import ShortVideoService
from app.core.logging_config import get_logger
from app.core.config import settings

router = APIRouter()
logger = get_logger(__name__)


@router.get("/", response_model=List[ShortVideoResponse])
async def list_short_videos(
    video_id: Optional[int] = None,
    skip: int = 0,
    limit: int = 100,
    db: Session = Depends(get_db)
):
    """Lấy danh sách short videos"""
    query = db.query(ShortVideo)
    
    if video_id:
        query = query.filter(ShortVideo.original_video_id == video_id)
    
    shorts = query.offset(skip).limit(limit).all()
    return [ShortVideoResponse.from_orm(short) for short in shorts]


@router.get("/{short_id}", response_model=ShortVideoResponse)
async def get_short_video(short_id: int, db: Session = Depends(get_db)):
    """Lấy thông tin short video"""
    short = db.query(ShortVideo).filter(ShortVideo.id == short_id).first()
    if not short:
        raise HTTPException(status_code=404, detail="Short video not found")
    return ShortVideoResponse.from_orm(short)


@router.get("/{short_id}/preview")
async def preview_short_video(short_id: int, db: Session = Depends(get_db)):
    """Xem trước short video"""
    short = db.query(ShortVideo).filter(ShortVideo.id == short_id).first()
    if not short:
        raise HTTPException(status_code=404, detail="Short video not found")
    
    if not short.video_path or not os.path.exists(short.video_path):
        raise HTTPException(status_code=404, detail="Video file not found")
    
    # Return video file
    video_path = Path(short.video_path)
    return Response(
        content=video_path.read_bytes(),
        media_type="video/mp4",
        headers={"Content-Disposition": f"inline; filename={video_path.name}"}
    )


@router.get("/{short_id}/download")
async def download_short_video(short_id: int, db: Session = Depends(get_db)):
    """Tải xuống short video"""
    short = db.query(ShortVideo).filter(ShortVideo.id == short_id).first()
    if not short:
        raise HTTPException(status_code=404, detail="Short video not found")
    
    if not short.video_path or not os.path.exists(short.video_path):
        raise HTTPException(status_code=404, detail="Video file not found")
    
    # Return video file for download
    video_path = Path(short.video_path)
    return Response(
        content=video_path.read_bytes(),
        media_type="video/mp4",
        headers={"Content-Disposition": f"attachment; filename={video_path.name}"}
    )


@router.get("/{short_id}/metadata")
async def get_short_metadata(short_id: int, db: Session = Depends(get_db)):
    """Lấy metadata của short video (tiêu đề, mô tả, hashtags)"""
    short = db.query(ShortVideo).filter(ShortVideo.id == short_id).first()
    if not short:
        raise HTTPException(status_code=404, detail="Short video not found")
    
    return {
        "title": short.title,
        "description": short.description,
        "hashtags": short.hashtags,
        "keywords": short.keywords,
        "seo_score": short.seo_score,
        "engagement_score": short.engagement_score,
        "duration": short.duration,
        "start_time": short.start_time,
        "end_time": short.end_time
    }


@router.post("/{short_id}/regenerate")
async def regenerate_short_metadata(
    short_id: int,
    background_tasks: BackgroundTasks,
    db: Session = Depends(get_db)
):
    """Tạo lại metadata cho short video"""
    short = db.query(ShortVideo).filter(ShortVideo.id == short_id).first()
    if not short:
        raise HTTPException(status_code=404, detail="Short video not found")
    
    # Start background task to regenerate metadata
    background_tasks.add_task(
        regenerate_metadata_background,
        short_id
    )
    
    return {"message": "Metadata regeneration started"}


@router.delete("/{short_id}")
async def delete_short_video(short_id: int, db: Session = Depends(get_db)):
    """Xóa short video"""
    short = db.query(ShortVideo).filter(ShortVideo.id == short_id).first()
    if not short:
        raise HTTPException(status_code=404, detail="Short video not found")
    
    # Delete video file if exists
    if short.video_path and os.path.exists(short.video_path):
        try:
            os.remove(short.video_path)
        except Exception as e:
            logger.warning(f"Failed to delete video file {short.video_path}: {e}")
    
    # Delete thumbnail if exists
    if short.thumbnail_path and os.path.exists(short.thumbnail_path):
        try:
            os.remove(short.thumbnail_path)
        except Exception as e:
            logger.warning(f"Failed to delete thumbnail {short.thumbnail_path}: {e}")
    
    db.delete(short)
    db.commit()
    
    return {"message": "Short video deleted successfully"}


async def regenerate_metadata_background(short_id: int):
    """Background task để tạo lại metadata"""
    try:
        logger.info(f"Starting metadata regeneration for short {short_id}")
        
        short_video_service = ShortVideoService()
        await short_video_service.regenerate_metadata(short_id)
        
        logger.info(f"Metadata regeneration completed for short {short_id}")
        
    except Exception as e:
        logger.error(f"Metadata regeneration failed for short {short_id}: {e}", exc_info=True)




