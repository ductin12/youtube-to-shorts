"""
Application configuration settings
"""

from pydantic_settings import BaseSettings
from typing import List, Optional
import os


class Settings(BaseSettings):
    """Application settings"""
    
    # API Keys
    GEMINI_API_KEY: str
    YOUTUBE_API_KEY: Optional[str] = None
    
    # Database
    DATABASE_URL: str = "sqlite:///./youtube_short_creator.db"
    
    # Application
    DEBUG: bool = False
    LOG_LEVEL: str = "INFO"
    SECRET_KEY: str = "your-secret-key-here"
    
    # Video Processing
    MAX_VIDEO_DURATION: int = 3600  # seconds
    MAX_SHORT_DURATION: int = 59    # seconds
    MIN_SHORT_DURATION: int = 15    # seconds
    
    # File Storage
    TEMP_DIR: str = "./temp"
    LOG_DIR: str = "./logs"
    MAX_FILE_SIZE: int = 100 * 1024 * 1024  # 100MB
    
    # Security
    ALLOWED_HOSTS: List[str] = ["localhost", "127.0.0.1"]
    
    # AI Settings
    GEMINI_MODEL: str = "gemini-pro"
    MAX_TOKENS: int = 1000
    
    # YouTube Settings
    YOUTUBE_DL_OPTIONS: dict = {
        "format": "best[height<=720]",
        "writesubtitles": True,
        "writeautomaticsub": True,
        "subtitleslangs": ["vi", "en"],
        "skip_download": False,
    }
    
    # Redis (for caching)
    REDIS_URL: str = "redis://localhost:6379"
    
    class Config:
        env_file = ".env"
        case_sensitive = True


# Create settings instance
settings = Settings()

# Ensure directories exist
os.makedirs(settings.TEMP_DIR, exist_ok=True)
os.makedirs(settings.LOG_DIR, exist_ok=True)

