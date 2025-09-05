"""
AI service for content analysis and metadata generation using Gemini
"""

import google.generativeai as genai
import logging
from typing import List, Dict, Any, Optional
import json
import re

from app.core.config import settings
from app.core.logging_config import get_logger

logger = get_logger(__name__)


class AIService:
    """Service for AI operations using Gemini"""
    
    def __init__(self):
        genai.configure(api_key=settings.GEMINI_API_KEY)
        self.model = genai.GenerativeModel(settings.GEMINI_MODEL)
    
    async def analyze_transcript(self, transcript: str) -> Dict[str, Any]:
        """Analyze transcript to find engaging segments"""
        try:
            logger.info("Analyzing transcript for engaging segments")
            
            prompt = f"""
            Phân tích transcript sau và tìm ra các đoạn nổi bật, hấp dẫn nhất để tạo YouTube Shorts.
            Mỗi đoạn phải có độ dài từ 15-59 giây và chứa nội dung thú vị, có ý nghĩa.
            
            Transcript:
            {transcript}
            
            Hãy trả về kết quả dưới dạng JSON với format:
            {{
                "segments": [
                    {{
                        "start_time": 120.5,
                        "end_time": 179.5,
                        "content": "Nội dung đoạn này...",
                        "reason": "Lý do tại sao đoạn này hấp dẫn",
                        "engagement_score": 8.5,
                        "keywords": ["keyword1", "keyword2"]
                    }}
                ],
                "summary": "Tóm tắt nội dung chính của video"
            }}
            """
            
            response = self.model.generate_content(prompt)
            result = json.loads(response.text)
            
            logger.info(f"Found {len(result.get('segments', []))} engaging segments")
            return result
            
        except Exception as e:
            logger.error(f"Error analyzing transcript: {e}")
            raise
    
    async def generate_short_metadata(self, content: str, keywords: List[str] = None) -> Dict[str, Any]:
        """Generate metadata for a short video"""
        try:
            logger.info("Generating short video metadata")
            
            keywords_str = ", ".join(keywords) if keywords else ""
            
            prompt = f"""
            Tạo metadata cho YouTube Short dựa trên nội dung sau:
            
            Nội dung: {content}
            Từ khóa: {keywords_str}
            
            Hãy tạo:
            1. Tiêu đề hấp dẫn (dưới 100 ký tự)
            2. Mô tả ngắn gọn (dưới 200 ký tự)
            3. 20 hashtags liên quan
            4. Điểm SEO (1-10)
            5. Điểm engagement dự đoán (1-10)
            
            Trả về kết quả dưới dạng JSON:
            {{
                "title": "Tiêu đề hấp dẫn",
                "description": "Mô tả ngắn gọn...",
                "hashtags": ["#hashtag1", "#hashtag2", ...],
                "seo_score": 8.5,
                "engagement_score": 7.2,
                "keywords": ["keyword1", "keyword2", ...]
            }}
            """
            
            response = self.model.generate_content(prompt)
            result = json.loads(response.text)
            
            logger.info("Short metadata generated successfully")
            return result
            
        except Exception as e:
            logger.error(f"Error generating short metadata: {e}")
            raise
    
    async def optimize_title(self, title: str, content: str) -> str:
        """Optimize title for better engagement"""
        try:
            logger.info("Optimizing title for engagement")
            
            prompt = f"""
            Tối ưu hóa tiêu đề sau để tăng engagement trên YouTube Shorts:
            
            Tiêu đề gốc: {title}
            Nội dung: {content}
            
            Yêu cầu:
            - Dưới 100 ký tự
            - Hấp dẫn, gây tò mò
            - Chứa từ khóa quan trọng
            - Phù hợp với xu hướng YouTube Shorts
            
            Trả về chỉ tiêu đề đã tối ưu.
            """
            
            response = self.model.generate_content(prompt)
            optimized_title = response.text.strip()
            
            logger.info(f"Title optimized: {optimized_title}")
            return optimized_title
            
        except Exception as e:
            logger.error(f"Error optimizing title: {e}")
            return title
    
    async def generate_hashtags(self, content: str, topic: str = None) -> List[str]:
        """Generate relevant hashtags"""
        try:
            logger.info("Generating hashtags")
            
            topic_str = f"Chủ đề: {topic}" if topic else ""
            
            prompt = f"""
            Tạo 20 hashtags liên quan cho YouTube Shorts dựa trên nội dung:
            
            {topic_str}
            Nội dung: {content}
            
            Yêu cầu:
            - Mix hashtags phổ biến và niche
            - Bao gồm hashtags trending
            - Phù hợp với nội dung
            - Tối ưu cho YouTube Shorts
            
            Trả về danh sách hashtags, mỗi hashtag một dòng.
            """
            
            response = self.model.generate_content(prompt)
            hashtags = [line.strip() for line in response.text.split('\n') if line.strip()]
            
            # Ensure hashtags start with #
            hashtags = [f"#{tag}" if not tag.startswith('#') else tag for tag in hashtags]
            
            logger.info(f"Generated {len(hashtags)} hashtags")
            return hashtags[:20]  # Limit to 20 hashtags
            
        except Exception as e:
            logger.error(f"Error generating hashtags: {e}")
            return []
    
    async def analyze_engagement_potential(self, content: str, metadata: Dict[str, Any]) -> float:
        """Analyze engagement potential of content"""
        try:
            logger.info("Analyzing engagement potential")
            
            prompt = f"""
            Phân tích tiềm năng engagement của YouTube Short dựa trên:
            
            Nội dung: {content}
            Tiêu đề: {metadata.get('title', '')}
            Mô tả: {metadata.get('description', '')}
            Hashtags: {', '.join(metadata.get('hashtags', []))}
            
            Đánh giá từ 1-10 dựa trên:
            - Mức độ hấp dẫn của nội dung
            - Khả năng viral
            - Phù hợp với xu hướng
            - Chất lượng tiêu đề và mô tả
            
            Trả về chỉ số điểm (1-10).
            """
            
            response = self.model.generate_content(prompt)
            score = float(response.text.strip())
            
            logger.info(f"Engagement potential score: {score}")
            return min(max(score, 1.0), 10.0)  # Clamp between 1-10
            
        except Exception as e:
            logger.error(f"Error analyzing engagement potential: {e}")
            return 5.0  # Default score




