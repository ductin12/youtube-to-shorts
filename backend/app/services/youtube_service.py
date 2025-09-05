"""
YouTube service for video information extraction and transcript download
"""

import re
import yt_dlp
import logging
from typing import Optional, Dict, Any
from datetime import datetime
import os
from pathlib import Path

from app.core.config import settings
from app.core.logging_config import get_logger

logger = get_logger(__name__)


class YouTubeService:
    """Service for YouTube operations"""
    
    def __init__(self):
        self.ydl_opts = {
            'quiet': True,
            'no_warnings': True,
            'extract_flat': False,
        }
    
    def extract_video_id(self, url: str) -> Optional[str]:
        """Extract YouTube video ID from URL"""
        try:
            # Pattern for youtube.com/watch?v=VIDEO_ID
            pattern1 = r'(?:youtube\.com\/watch\?v=|youtu\.be\/)([a-zA-Z0-9_-]{11})'
            match1 = re.search(pattern1, url)
            if match1:
                return match1.group(1)
            
            # Pattern for youtube.com/embed/VIDEO_ID
            pattern2 = r'youtube\.com\/embed\/([a-zA-Z0-9_-]{11})'
            match2 = re.search(pattern2, url)
            if match2:
                return match2.group(1)
            
            return None
            
        except Exception as e:
            logger.error(f"Error extracting video ID from URL {url}: {e}")
            return None
    
    async def get_video_info(self, video_id: str) -> Dict[str, Any]:
        """Get video information from YouTube"""
        try:
            logger.info(f"Getting video info for ID: {video_id}")
            
            with yt_dlp.YoutubeDL(self.ydl_opts) as ydl:
                url = f"https://www.youtube.com/watch?v={video_id}"
                info = ydl.extract_info(url, download=False)
                
                # Extract relevant information
                video_info = {
                    "title": info.get("title", ""),
                    "description": info.get("description", ""),
                    "duration": info.get("duration", 0),
                    "thumbnail_url": info.get("thumbnail", ""),
                    "channel_name": info.get("uploader", ""),
                    "channel_id": info.get("channel_id", ""),
                    "view_count": info.get("view_count", 0),
                    "like_count": info.get("like_count", 0),
                    "published_at": datetime.fromisoformat(
                        info.get("upload_date", "19700101")
                    ) if info.get("upload_date") else None,
                    "has_subtitles": bool(info.get("subtitles") or info.get("automatic_captions"))
                }
                
                logger.info(f"Video info retrieved successfully: {video_info['title']}")
                return video_info
                
        except Exception as e:
            logger.error(f"Error getting video info for {video_id}: {e}")
            raise
    
    async def download_transcript(self, video_id: str, output_dir: str) -> Optional[str]:
        """Download transcript for a video"""
        try:
            logger.info(f"Downloading transcript for video: {video_id}")
            
            # Create output directory
            output_path = Path(output_dir)
            output_path.mkdir(parents=True, exist_ok=True)
            
            # Configure yt-dlp for transcript download
            transcript_opts = {
                'writesubtitles': True,
                'writeautomaticsub': True,
                'subtitleslangs': ['vi', 'en'],
                'skip_download': True,
                'outtmpl': str(output_path / f"{video_id}.%(ext)s"),
                'quiet': True,
                'no_warnings': True,
            }
            
            with yt_dlp.YoutubeDL(transcript_opts) as ydl:
                url = f"https://www.youtube.com/watch?v={video_id}"
                ydl.download([url])
            
            # Find the downloaded transcript file
            transcript_files = list(output_path.glob(f"{video_id}.*.vtt"))
            if transcript_files:
                transcript_path = str(transcript_files[0])
                logger.info(f"Transcript downloaded: {transcript_path}")
                return transcript_path
            
            # Try SRT format
            srt_files = list(output_path.glob(f"{video_id}.*.srt"))
            if srt_files:
                transcript_path = str(srt_files[0])
                logger.info(f"Transcript downloaded: {transcript_path}")
                return transcript_path
            
            logger.warning(f"No transcript found for video: {video_id}")
            return None
            
        except Exception as e:
            logger.error(f"Error downloading transcript for {video_id}: {e}")
            return None
    
    async def download_video(self, video_id: str, output_dir: str, start_time: float = None, end_time: float = None) -> Optional[str]:
        """Download video segment"""
        try:
            logger.info(f"Downloading video segment for: {video_id}")
            
            # Create output directory
            output_path = Path(output_dir)
            output_path.mkdir(parents=True, exist_ok=True)
            
            # Configure download options
            download_opts = {
                'format': 'best[height<=720]',
                'outtmpl': str(output_path / f"{video_id}_segment.%(ext)s"),
                'quiet': True,
                'no_warnings': True,
            }
            
            # Add time range if specified
            if start_time is not None and end_time is not None:
                download_opts['postprocessors'] = [{
                    'key': 'FFmpegVideoRemuxer',
                    'preferedformat': 'mp4',
                }]
                download_opts['postprocessor_args'] = [
                    '-ss', str(start_time),
                    '-t', str(end_time - start_time)
                ]
            
            with yt_dlp.YoutubeDL(download_opts) as ydl:
                url = f"https://www.youtube.com/watch?v={video_id}"
                ydl.download([url])
            
            # Find the downloaded video file
            video_files = list(output_path.glob(f"{video_id}_segment.*"))
            if video_files:
                video_path = str(video_files[0])
                logger.info(f"Video segment downloaded: {video_path}")
                return video_path
            
            logger.warning(f"No video file found for: {video_id}")
            return None
            
        except Exception as e:
            logger.error(f"Error downloading video segment for {video_id}: {e}")
            return None




