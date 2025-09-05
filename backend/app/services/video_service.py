"""
Video processing service for cutting and editing videos
"""

import ffmpeg
import logging
from typing import List, Dict, Any, Optional
import os
from pathlib import Path
import asyncio
from concurrent.futures import ThreadPoolExecutor

from app.core.config import settings
from app.core.logging_config import get_logger
from app.services.youtube_service import YouTubeService
from app.services.ai_service import AIService
from app.services.transcript_service import TranscriptService

logger = get_logger(__name__)


class VideoService:
    """Service for video processing operations"""
    
    def __init__(self):
        self.youtube_service = YouTubeService()
        self.ai_service = AIService()
        self.transcript_service = TranscriptService()
        self.executor = ThreadPoolExecutor(max_workers=4)
    
    async def process_video(self, video_id: int, youtube_url: str) -> List[Dict[str, Any]]:
        """Process a video to create shorts"""
        try:
            logger.info(f"Starting video processing for video {video_id}")
            
            # Extract YouTube ID
            youtube_id = self.youtube_service.extract_video_id(youtube_url)
            if not youtube_id:
                raise ValueError("Invalid YouTube URL")
            
            # Download transcript
            transcript_path = await self.youtube_service.download_transcript(
                youtube_id, 
                os.path.join(settings.TEMP_DIR, "transcripts")
            )
            
            if not transcript_path:
                raise ValueError("No transcript available for this video")
            
            # Parse transcript
            transcript_data = await self.transcript_service.parse_transcript(transcript_path)
            
            # Analyze transcript with AI
            analysis_result = await self.ai_service.analyze_transcript(transcript_data['text'])
            
            # Create video segments
            segments = []
            for segment_data in analysis_result.get('segments', []):
                segment = await self._create_video_segment(
                    youtube_id,
                    segment_data,
                    video_id
                )
                if segment:
                    segments.append(segment)
            
            logger.info(f"Video processing completed. Created {len(segments)} segments")
            return segments
            
        except Exception as e:
            logger.error(f"Error processing video {video_id}: {e}", exc_info=True)
            raise
    
    async def _create_video_segment(
        self, 
        youtube_id: str, 
        segment_data: Dict[str, Any], 
        original_video_id: int
    ) -> Optional[Dict[str, Any]]:
        """Create a video segment from the original video"""
        try:
            start_time = segment_data['start_time']
            end_time = segment_data['end_time']
            content = segment_data['content']
            
            logger.info(f"Creating segment: {start_time}s - {end_time}s")
            
            # Download video segment
            segment_path = await self.youtube_service.download_video(
                youtube_id,
                os.path.join(settings.TEMP_DIR, "segments"),
                start_time,
                end_time
            )
            
            if not segment_path:
                logger.warning(f"Failed to download segment: {start_time}s - {end_time}s")
                return None
            
            # Generate metadata for the segment
            metadata = await self.ai_service.generate_short_metadata(
                content,
                segment_data.get('keywords', [])
            )
            
            # Create final video file
            final_path = await self._process_video_segment(
                segment_path,
                start_time,
                end_time,
                original_video_id
            )
            
            if not final_path:
                return None
            
            return {
                'original_video_id': original_video_id,
                'title': metadata['title'],
                'description': metadata['description'],
                'hashtags': metadata['hashtags'],
                'duration': end_time - start_time,
                'start_time': start_time,
                'end_time': end_time,
                'video_path': final_path,
                'seo_score': metadata['seo_score'],
                'engagement_score': metadata['engagement_score'],
                'keywords': metadata['keywords'],
                'content': content
            }
            
        except Exception as e:
            logger.error(f"Error creating video segment: {e}", exc_info=True)
            return None
    
    async def _process_video_segment(
        self, 
        input_path: str, 
        start_time: float, 
        end_time: float, 
        video_id: int
    ) -> Optional[str]:
        """Process video segment with FFmpeg"""
        try:
            # Create output directory
            output_dir = Path(settings.TEMP_DIR) / "processed" / str(video_id)
            output_dir.mkdir(parents=True, exist_ok=True)
            
            # Generate output filename
            output_filename = f"short_{int(start_time)}_{int(end_time)}.mp4"
            output_path = output_dir / output_filename
            
            # Run FFmpeg in thread pool
            loop = asyncio.get_event_loop()
            await loop.run_in_executor(
                self.executor,
                self._run_ffmpeg,
                input_path,
                str(output_path),
                start_time,
                end_time
            )
            
            if output_path.exists():
                logger.info(f"Video segment processed: {output_path}")
                return str(output_path)
            else:
                logger.error(f"FFmpeg processing failed for: {input_path}")
                return None
                
        except Exception as e:
            logger.error(f"Error processing video segment: {e}", exc_info=True)
            return None
    
    def _run_ffmpeg(self, input_path: str, output_path: str, start_time: float, end_time: float):
        """Run FFmpeg command synchronously"""
        try:
            duration = end_time - start_time
            
            # FFmpeg command to cut and optimize video
            (
                ffmpeg
                .input(input_path, ss=start_time, t=duration)
                .output(
                    output_path,
                    vcodec='libx264',
                    acodec='aac',
                    preset='fast',
                    crf=23,
                    movflags='faststart',
                    pix_fmt='yuv420p',
                    s='720x1280',  # Vertical format for Shorts
                    r=30,  # 30 FPS
                    **{'b:v': '2M', 'b:a': '128k'}  # Bitrate settings
                )
                .overwrite_output()
                .run(quiet=True)
            )
            
        except ffmpeg.Error as e:
            logger.error(f"FFmpeg error: {e}")
            raise
    
    async def create_thumbnail(self, video_path: str, timestamp: float = None) -> Optional[str]:
        """Create thumbnail for video"""
        try:
            if not timestamp:
                timestamp = 1.0  # Default to 1 second
            
            video_path_obj = Path(video_path)
            thumbnail_path = video_path_obj.parent / f"{video_path_obj.stem}_thumb.jpg"
            
            loop = asyncio.get_event_loop()
            await loop.run_in_executor(
                self.executor,
                self._extract_thumbnail,
                video_path,
                str(thumbnail_path),
                timestamp
            )
            
            if thumbnail_path.exists():
                logger.info(f"Thumbnail created: {thumbnail_path}")
                return str(thumbnail_path)
            else:
                logger.error(f"Thumbnail creation failed for: {video_path}")
                return None
                
        except Exception as e:
            logger.error(f"Error creating thumbnail: {e}", exc_info=True)
            return None
    
    def _extract_thumbnail(self, video_path: str, thumbnail_path: str, timestamp: float):
        """Extract thumbnail using FFmpeg"""
        try:
            (
                ffmpeg
                .input(video_path, ss=timestamp)
                .output(
                    thumbnail_path,
                    vframes=1,
                    s='720x1280',
                    q=2
                )
                .overwrite_output()
                .run(quiet=True)
            )
            
        except ffmpeg.Error as e:
            logger.error(f"FFmpeg thumbnail error: {e}")
            raise




