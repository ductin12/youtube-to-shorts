"""
Video endpoints for YouTube video processing
"""

from fastapi import APIRouter, Depends, HTTPException, BackgroundTasks
from sqlalchemy.orm import Session
from typing import List, Optional
import logging

from app.core.database import get_db
from app.models.video import Video
from app.schemas.video import VideoCreate, VideoResponse, VideoUpdate
from app.services.youtube_service import YouTubeService
from app.services.video_service import VideoService
from app.core.logging_config import get_logger

router = APIRouter()
logger = get_logger(__name__)


@router.post("/", response_model=VideoResponse)
async def create_video(
    video_data: VideoCreate,
    background_tasks: BackgroundTasks,
    db: Session = Depends(get_db)
):
    """Tạo video mới từ YouTube URL"""
    try:
        logger.info(f"Creating video from URL: {video_data.youtube_url}")
        
        # Extract YouTube ID from URL
        youtube_service = YouTubeService()
        youtube_id = youtube_service.extract_video_id(video_data.youtube_url)
        
        if not youtube_id:
            raise HTTPException(status_code=400, detail="Invalid YouTube URL")
        
        # Check if video already exists
        existing_video = db.query(Video).filter(Video.youtube_id == youtube_id).first()
        if existing_video:
            return VideoResponse.from_orm(existing_video)
        
        # Get video information from YouTube
        video_info = await youtube_service.get_video_info(youtube_id)
        
        # Create video record
        video = Video(
            youtube_id=youtube_id,
            title=video_info.get("title", ""),
            description=video_info.get("description", ""),
            duration=video_info.get("duration", 0),
            thumbnail_url=video_info.get("thumbnail_url", ""),
            channel_name=video_info.get("channel_name", ""),
            channel_id=video_info.get("channel_id", ""),
            view_count=video_info.get("view_count", 0),
            like_count=video_info.get("like_count", 0),
            published_at=video_info.get("published_at")
        )
        
        db.add(video)
        db.commit()
        db.refresh(video)
        
        # Start background processing
        background_tasks.add_task(
            process_video_background,
            video.id,
            video_data.youtube_url
        )
        
        logger.info(f"Video created successfully: {video.id}")
        return VideoResponse.from_orm(video)
        
    except Exception as e:
        logger.error(f"Error creating video: {e}", exc_info=True)
        raise HTTPException(status_code=500, detail=str(e))


@router.get("/{video_id}", response_model=VideoResponse)
async def get_video(video_id: int, db: Session = Depends(get_db)):
    """Lấy thông tin video theo ID"""
    video = db.query(Video).filter(Video.id == video_id).first()
    if not video:
        raise HTTPException(status_code=404, detail="Video not found")
    return VideoResponse.from_orm(video)


@router.get("/", response_model=List[VideoResponse])
async def list_videos(
    skip: int = 0,
    limit: int = 100,
    db: Session = Depends(get_db)
):
    """Lấy danh sách video"""
    videos = db.query(Video).offset(skip).limit(limit).all()
    return [VideoResponse.from_orm(video) for video in videos]


@router.put("/{video_id}", response_model=VideoResponse)
async def update_video(
    video_id: int,
    video_update: VideoUpdate,
    db: Session = Depends(get_db)
):
    """Cập nhật thông tin video"""
    video = db.query(Video).filter(Video.id == video_id).first()
    if not video:
        raise HTTPException(status_code=404, detail="Video not found")
    
    # Update fields
    for field, value in video_update.dict(exclude_unset=True).items():
        setattr(video, field, value)
    
    db.commit()
    db.refresh(video)
    
    return VideoResponse.from_orm(video)


@router.delete("/{video_id}")
async def delete_video(video_id: int, db: Session = Depends(get_db)):
    """Xóa video"""
    video = db.query(Video).filter(Video.id == video_id).first()
    if not video:
        raise HTTPException(status_code=404, detail="Video not found")
    
    db.delete(video)
    db.commit()
    
    return {"message": "Video deleted successfully"}


async def process_video_background(video_id: int, youtube_url: str):
    """Background task để xử lý video"""
    try:
        logger.info(f"Starting background processing for video {video_id}")
        
        # This will be implemented in the video service
        video_service = VideoService()
        await video_service.process_video(video_id, youtube_url)
        
        logger.info(f"Background processing completed for video {video_id}")
        
    except Exception as e:
        logger.error(f"Background processing failed for video {video_id}: {e}", exc_info=True)

