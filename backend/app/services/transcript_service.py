"""
Transcript service for parsing and processing video transcripts
"""

import re
import logging
from typing import Dict, List, Any, Optional
from pathlib import Path
import json

from app.core.logging_config import get_logger

logger = get_logger(__name__)


class TranscriptService:
    """Service for transcript processing"""
    
    def __init__(self):
        pass
    
    async def parse_transcript(self, transcript_path: str) -> Dict[str, Any]:
        """Parse transcript file and extract text with timestamps"""
        try:
            logger.info(f"Parsing transcript: {transcript_path}")
            
            file_path = Path(transcript_path)
            if not file_path.exists():
                raise FileNotFoundError(f"Transcript file not found: {transcript_path}")
            
            # Determine file format and parse accordingly
            if file_path.suffix.lower() == '.vtt':
                return await self._parse_vtt(transcript_path)
            elif file_path.suffix.lower() == '.srt':
                return await self._parse_srt(transcript_path)
            else:
                raise ValueError(f"Unsupported transcript format: {file_path.suffix}")
                
        except Exception as e:
            logger.error(f"Error parsing transcript: {e}", exc_info=True)
            raise
    
    async def _parse_vtt(self, file_path: str) -> Dict[str, Any]:
        """Parse VTT (WebVTT) format transcript"""
        try:
            with open(file_path, 'r', encoding='utf-8') as f:
                content = f.read()
            
            # Remove VTT header
            content = re.sub(r'^WEBVTT.*?\n\n', '', content, flags=re.MULTILINE)
            
            # Parse VTT format
            segments = []
            text_parts = []
            
            # Split by double newlines
            blocks = content.split('\n\n')
            
            for block in blocks:
                if not block.strip():
                    continue
                
                lines = block.strip().split('\n')
                if len(lines) < 2:
                    continue
                
                # First line should be timestamp
                timestamp_line = lines[0]
                timestamp_match = re.search(r'(\d{2}:\d{2}:\d{2}\.\d{3}) --> (\d{2}:\d{2}:\d{2}\.\d{3})', timestamp_line)
                
                if timestamp_match:
                    start_time = self._parse_timestamp(timestamp_match.group(1))
                    end_time = self._parse_timestamp(timestamp_match.group(2))
                    
                    # Remaining lines are the text
                    text = ' '.join(lines[1:])
                    text = self._clean_text(text)
                    
                    if text.strip():
                        segments.append({
                            'start_time': start_time,
                            'end_time': end_time,
                            'text': text
                        })
                        text_parts.append(text)
            
            full_text = ' '.join(text_parts)
            
            return {
                'segments': segments,
                'text': full_text,
                'format': 'vtt',
                'total_segments': len(segments)
            }
            
        except Exception as e:
            logger.error(f"Error parsing VTT file: {e}", exc_info=True)
            raise
    
    async def _parse_srt(self, file_path: str) -> Dict[str, Any]:
        """Parse SRT (SubRip) format transcript"""
        try:
            with open(file_path, 'r', encoding='utf-8') as f:
                content = f.read()
            
            segments = []
            text_parts = []
            
            # Split by double newlines
            blocks = content.split('\n\n')
            
            for block in blocks:
                if not block.strip():
                    continue
                
                lines = block.strip().split('\n')
                if len(lines) < 3:
                    continue
                
                # Second line should be timestamp
                timestamp_line = lines[1]
                timestamp_match = re.search(r'(\d{2}:\d{2}:\d{2},\d{3}) --> (\d{2}:\d{2}:\d{2},\d{3})', timestamp_line)
                
                if timestamp_match:
                    start_time = self._parse_timestamp(timestamp_match.group(1).replace(',', '.'))
                    end_time = self._parse_timestamp(timestamp_match.group(2).replace(',', '.'))
                    
                    # Remaining lines are the text
                    text = ' '.join(lines[2:])
                    text = self._clean_text(text)
                    
                    if text.strip():
                        segments.append({
                            'start_time': start_time,
                            'end_time': end_time,
                            'text': text
                        })
                        text_parts.append(text)
            
            full_text = ' '.join(text_parts)
            
            return {
                'segments': segments,
                'text': full_text,
                'format': 'srt',
                'total_segments': len(segments)
            }
            
        except Exception as e:
            logger.error(f"Error parsing SRT file: {e}", exc_info=True)
            raise
    
    def _parse_timestamp(self, timestamp_str: str) -> float:
        """Parse timestamp string to seconds"""
        try:
            # Format: HH:MM:SS.mmm
            parts = timestamp_str.split(':')
            hours = int(parts[0])
            minutes = int(parts[1])
            seconds_parts = parts[2].split('.')
            seconds = int(seconds_parts[0])
            milliseconds = int(seconds_parts[1]) if len(seconds_parts) > 1 else 0
            
            total_seconds = hours * 3600 + minutes * 60 + seconds + milliseconds / 1000.0
            return total_seconds
            
        except Exception as e:
            logger.error(f"Error parsing timestamp {timestamp_str}: {e}")
            return 0.0
    
    def _clean_text(self, text: str) -> str:
        """Clean transcript text"""
        try:
            # Remove HTML tags
            text = re.sub(r'<[^>]+>', '', text)
            
            # Remove extra whitespace
            text = re.sub(r'\s+', ' ', text)
            
            # Remove special characters that might be in subtitles
            text = re.sub(r'[^\w\s.,!?;:\-()]', '', text)
            
            return text.strip()
            
        except Exception as e:
            logger.error(f"Error cleaning text: {e}")
            return text
    
    async def get_segments_by_time_range(
        self, 
        transcript_data: Dict[str, Any], 
        start_time: float, 
        end_time: float
    ) -> List[Dict[str, Any]]:
        """Get transcript segments within a time range"""
        try:
            segments = transcript_data.get('segments', [])
            filtered_segments = []
            
            for segment in segments:
                segment_start = segment['start_time']
                segment_end = segment['end_time']
                
                # Check if segment overlaps with the time range
                if (segment_start < end_time and segment_end > start_time):
                    filtered_segments.append(segment)
            
            return filtered_segments
            
        except Exception as e:
            logger.error(f"Error filtering segments by time range: {e}", exc_info=True)
            return []
    
    async def get_text_by_time_range(
        self, 
        transcript_data: Dict[str, Any], 
        start_time: float, 
        end_time: float
    ) -> str:
        """Get transcript text within a time range"""
        try:
            segments = await self.get_segments_by_time_range(transcript_data, start_time, end_time)
            text_parts = [segment['text'] for segment in segments]
            return ' '.join(text_parts)
            
        except Exception as e:
            logger.error(f"Error getting text by time range: {e}", exc_info=True)
            return ""




