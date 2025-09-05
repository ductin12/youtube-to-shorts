"""
Short video service for managing generated YouTube Shorts
"""

import logging
from typing import List, Dict, Any, Optional
from sqlalchemy.orm import Session
from datetime import datetime

from app.core.database import get_db
from app.models.short_video import ShortVideo
from app.models.video import Video
from app.services.ai_service import AIService
from app.services.processing_service import ProcessingService
from app.core.logging_config import get_logger

logger = get_logger(__name__)


class ShortVideoService:
    """Service for managing short videos"""
    
    def __init__(self):
        self.ai_service = AIService()
        self.processing_service = ProcessingService()
    
    async def create_short_video(self, video_data: Dict[str, Any]) -> ShortVideo:
        """Create a new short video record"""
        try:
            logger.info(f"Creating short video for original video {video_data['original_video_id']}")
            
            db = next(get_db())
            
            short_video = ShortVideo(
                original_video_id=video_data['original_video_id'],
                title=video_data['title'],
                description=video_data.get('description', ''),
                hashtags=video_data.get('hashtags', []),
                duration=video_data['duration'],
                start_time=video_data['start_time'],
                end_time=video_data['end_time'],
                video_path=video_data.get('video_path'),
                seo_score=video_data.get('seo_score'),
                engagement_score=video_data.get('engagement_score'),
                keywords=video_data.get('keywords', []),
                is_processed=video_data.get('is_processed', False)
            )
            
            db.add(short_video)
            db.commit()
            db.refresh(short_video)
            
            logger.info(f"Short video created: {short_video.id}")
            return short_video
            
        except Exception as e:
            logger.error(f"Error creating short video: {e}", exc_info=True)
            raise
    
    async def get_short_videos_by_original_video(self, original_video_id: int) -> List[ShortVideo]:
        """Get all short videos for an original video"""
        try:
            db = next(get_db())
            short_videos = db.query(ShortVideo).filter(
                ShortVideo.original_video_id == original_video_id
            ).all()
            
            return short_videos
            
        except Exception as e:
            logger.error(f"Error getting short videos: {e}", exc_info=True)
            return []
    
    async def get_short_video(self, short_id: int) -> Optional[ShortVideo]:
        """Get a specific short video"""
        try:
            db = next(get_db())
            short_video = db.query(ShortVideo).filter(ShortVideo.id == short_id).first()
            return short_video
            
        except Exception as e:
            logger.error(f"Error getting short video: {e}", exc_info=True)
            return None
    
    async def update_short_video(self, short_id: int, update_data: Dict[str, Any]) -> Optional[ShortVideo]:
        """Update short video information"""
        try:
            logger.info(f"Updating short video: {short_id}")
            
            db = next(get_db())
            short_video = db.query(ShortVideo).filter(ShortVideo.id == short_id).first()
            
            if not short_video:
                return None
            
            # Update fields
            for field, value in update_data.items():
                if hasattr(short_video, field):
                    setattr(short_video, field, value)
            
            short_video.updated_at = datetime.utcnow()
            db.commit()
            db.refresh(short_video)
            
            logger.info(f"Short video updated: {short_id}")
            return short_video
            
        except Exception as e:
            logger.error(f"Error updating short video: {e}", exc_info=True)
            return None
    
    async def regenerate_metadata(self, short_id: int) -> bool:
        """Regenerate metadata for a short video"""
        try:
            logger.info(f"Regenerating metadata for short video: {short_id}")
            
            db = next(get_db())
            short_video = db.query(ShortVideo).filter(ShortVideo.id == short_id).first()
            
            if not short_video:
                logger.error(f"Short video not found: {short_id}")
                return False
            
            # Get original video for context
            original_video = db.query(Video).filter(Video.id == short_video.original_video_id).first()
            if not original_video:
                logger.error(f"Original video not found: {short_video.original_video_id}")
                return False
            
            # Create content for AI analysis
            content = f"Title: {original_video.title}\nDescription: {original_video.description or ''}"
            
            # Generate new metadata
            metadata = await self.ai_service.generate_short_metadata(
                content,
                short_video.keywords or []
            )
            
            # Update short video with new metadata
            update_data = {
                'title': metadata['title'],
                'description': metadata['description'],
                'hashtags': metadata['hashtags'],
                'seo_score': metadata['seo_score'],
                'engagement_score': metadata['engagement_score'],
                'keywords': metadata['keywords']
            }
            
            await self.update_short_video(short_id, update_data)
            
            logger.info(f"Metadata regenerated for short video: {short_id}")
            return True
            
        except Exception as e:
            logger.error(f"Error regenerating metadata: {e}", exc_info=True)
            return False
    
    async def optimize_title(self, short_id: int) -> bool:
        """Optimize title for better engagement"""
        try:
            logger.info(f"Optimizing title for short video: {short_id}")
            
            db = next(get_db())
            short_video = db.query(ShortVideo).filter(ShortVideo.id == short_id).first()
            
            if not short_video:
                logger.error(f"Short video not found: {short_id}")
                return False
            
            # Get original video for context
            original_video = db.query(Video).filter(Video.id == short_video.original_video_id).first()
            if not original_video:
                logger.error(f"Original video not found: {short_video.original_video_id}")
                return False
            
            # Create content for AI analysis
            content = f"Title: {original_video.title}\nDescription: {original_video.description or ''}"
            
            # Optimize title
            optimized_title = await self.ai_service.optimize_title(
                short_video.title,
                content
            )
            
            # Update title
            await self.update_short_video(short_id, {'title': optimized_title})
            
            logger.info(f"Title optimized for short video: {short_id}")
            return True
            
        except Exception as e:
            logger.error(f"Error optimizing title: {e}", exc_info=True)
            return False
    
    async def generate_hashtags(self, short_id: int) -> bool:
        """Generate new hashtags for a short video"""
        try:
            logger.info(f"Generating hashtags for short video: {short_id}")
            
            db = next(get_db())
            short_video = db.query(ShortVideo).filter(ShortVideo.id == short_id).first()
            
            if not short_video:
                logger.error(f"Short video not found: {short_id}")
                return False
            
            # Get original video for context
            original_video = db.query(Video).filter(Video.id == short_video.original_video_id).first()
            if not original_video:
                logger.error(f"Original video not found: {short_video.original_video_id}")
                return False
            
            # Create content for AI analysis
            content = f"Title: {original_video.title}\nDescription: {original_video.description or ''}"
            
            # Generate hashtags
            hashtags = await self.ai_service.generate_hashtags(
                content,
                original_video.title
            )
            
            # Update hashtags
            await self.update_short_video(short_id, {'hashtags': hashtags})
            
            logger.info(f"Hashtags generated for short video: {short_id}")
            return True
            
        except Exception as e:
            logger.error(f"Error generating hashtags: {e}", exc_info=True)
            return False
    
    async def delete_short_video(self, short_id: int) -> bool:
        """Delete a short video and its files"""
        try:
            logger.info(f"Deleting short video: {short_id}")
            
            db = next(get_db())
            short_video = db.query(ShortVideo).filter(ShortVideo.id == short_id).first()
            
            if not short_video:
                logger.error(f"Short video not found: {short_id}")
                return False
            
            # Delete video file if exists
            if short_video.video_path:
                try:
                    import os
                    if os.path.exists(short_video.video_path):
                        os.remove(short_video.video_path)
                        logger.info(f"Video file deleted: {short_video.video_path}")
                except Exception as e:
                    logger.warning(f"Failed to delete video file: {e}")
            
            # Delete thumbnail if exists
            if short_video.thumbnail_path:
                try:
                    import os
                    if os.path.exists(short_video.thumbnail_path):
                        os.remove(short_video.thumbnail_path)
                        logger.info(f"Thumbnail deleted: {short_video.thumbnail_path}")
                except Exception as e:
                    logger.warning(f"Failed to delete thumbnail: {e}")
            
            # Delete from database
            db.delete(short_video)
            db.commit()
            
            logger.info(f"Short video deleted: {short_id}")
            return True
            
        except Exception as e:
            logger.error(f"Error deleting short video: {e}", exc_info=True)
            return False
    
    async def get_short_video_statistics(self, original_video_id: int) -> Dict[str, Any]:
        """Get statistics for short videos of an original video"""
        try:
            db = next(get_db())
            short_videos = db.query(ShortVideo).filter(
                ShortVideo.original_video_id == original_video_id
            ).all()
            
            if not short_videos:
                return {
                    "total_shorts": 0,
                    "total_duration": 0,
                    "average_duration": 0,
                    "average_seo_score": 0,
                    "average_engagement_score": 0
                }
            
            total_shorts = len(short_videos)
            total_duration = sum(short.duration for short in short_videos)
            average_duration = total_duration / total_shorts
            
            seo_scores = [short.seo_score for short in short_videos if short.seo_score]
            engagement_scores = [short.engagement_score for short in short_videos if short.engagement_score]
            
            average_seo_score = sum(seo_scores) / len(seo_scores) if seo_scores else 0
            average_engagement_score = sum(engagement_scores) / len(engagement_scores) if engagement_scores else 0
            
            return {
                "total_shorts": total_shorts,
                "total_duration": total_duration,
                "average_duration": average_duration,
                "average_seo_score": average_seo_score,
                "average_engagement_score": average_engagement_score
            }
            
        except Exception as e:
            logger.error(f"Error getting short video statistics: {e}", exc_info=True)
            return {}




