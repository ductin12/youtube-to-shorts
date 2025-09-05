# 🎬 YouTube Short Creator

Ứng dụng web tự động tạo YouTube Shorts từ video dài bằng AI.

[![Python](https://img.shields.io/badge/Python-3.8+-blue.svg)](https://python.org)
[![FastAPI](https://img.shields.io/badge/FastAPI-0.104+-green.svg)](https://fastapi.tiangolo.com)
[![React](https://img.shields.io/badge/React-18.2+-blue.svg)](https://reactjs.org)
[![TypeScript](https://img.shields.io/badge/TypeScript-4.9+-blue.svg)](https://www.typescriptlang.org)
[![License](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

## ✨ Tính năng chính

- 🔗 **Nhập liên kết YouTube** - Dễ dàng nhập URL video YouTube
- 📝 **Tự động trích xuất transcript** - Sử dụng AI để lấy nội dung video
- 🤖 **Phân tích nội dung bằng AI** - Google Gemini AI phân tích và tìm điểm hay
- ✂️ **Cắt video thông minh** - Tự động cắt thành các đoạn ngắn dưới 59s
- 🏷️ **Tạo metadata SEO** - Tự động tạo tiêu đề, mô tả và hashtags
- 👀 **Xem trước và tải xuống** - Preview và download video đã xử lý
- 📊 **Dashboard quản lý** - Theo dõi và quản lý video đã xử lý
- 🔄 **Xử lý hàng loạt** - Xử lý nhiều video cùng lúc

## 🚀 Demo

![Demo](docs/images/demo.gif)

## 🛠️ Công nghệ sử dụng

### Backend
- **FastAPI** - Web framework hiện đại và nhanh
- **Python 3.8+** - Ngôn ngữ lập trình chính
- **PostgreSQL** - Database chính
- **SQLAlchemy** - ORM cho database
- **Alembic** - Database migration
- **Pydantic** - Data validation
- **Uvicorn** - ASGI server

### Frontend
- **React 18** - UI framework
- **TypeScript** - Type safety
- **Material-UI** - Component library
- **React Router** - Client-side routing
- **Axios** - HTTP client
- **Framer Motion** - Animations

### AI & Video Processing
- **Google Gemini API** - AI content analysis
- **FFmpeg** - Video processing
- **yt-dlp** - YouTube video download
- **MoviePy** - Python video editing
- **NLTK** - Natural language processing
- **SpaCy** - Advanced NLP

### Infrastructure
- **Nginx** - Reverse proxy và load balancer
- **PM2** - Process manager cho Node.js
- **Docker** - Containerization
- **Redis** - Caching (optional)
- **Celery** - Background tasks (optional)

## 📦 Cài đặt

### Yêu cầu hệ thống

- **Python 3.8+**
- **Node.js 16+**
- **PostgreSQL 12+**
- **FFmpeg**
- **Git**

### Cài đặt nhanh

```bash
# Clone repository
git clone https://github.com/yourusername/youtube-short-creator.git
cd youtube-short-creator

# Cài đặt dependencies
# Backend
cd backend
python -m venv venv
source venv/bin/activate  # Windows: venv\Scripts\activate
pip install -r requirements.txt

# Frontend
cd ../frontend
npm install
```

### Cài đặt với Docker

```bash
# Chạy với Docker Compose
docker-compose up -d

# Hoặc build từng service
docker build -t youtube-short-creator-backend ./backend
docker build -t youtube-short-creator-frontend ./frontend
```

## ⚙️ Cấu hình

### 1. Tạo file .env

```bash
cp .env.example .env
```

### 2. Cấu hình biến môi trường

```env
# API Keys
GEMINI_API_KEY=your_gemini_api_key_here
YOUTUBE_API_KEY=your_youtube_api_key_here

# Database
DATABASE_URL=postgresql://user:password@localhost:5432/youtube_short_creator

# Application
DEBUG=False
LOG_LEVEL=INFO
SECRET_KEY=your_secret_key_here

# Video Processing
MAX_VIDEO_DURATION=3600
MAX_SHORT_DURATION=59
MIN_SHORT_DURATION=15

# File Storage
TEMP_DIR=./temp
LOG_DIR=./logs
MAX_FILE_SIZE=104857600

# Security
ALLOWED_HOSTS=localhost,127.0.0.1,yourdomain.com
```

### 3. Khởi tạo database

```bash
# Tạo database
createdb youtube_short_creator

# Chạy migrations
cd backend
alembic upgrade head
```

## 🚀 Chạy ứng dụng

### Development

```bash
# Backend (Terminal 1)
cd backend
source venv/bin/activate
uvicorn app.main:app --reload

# Frontend (Terminal 2)
cd frontend
npm start
```

### Production

```bash
# Sử dụng script triển khai
cd deploy
./deploy-all.sh  # Linux/Mac
# hoặc
.\deploy-all.ps1  # Windows
```

## 📖 Sử dụng

### 1. Truy cập ứng dụng

Mở trình duyệt và truy cập: http://localhost:3000

### 2. Nhập URL YouTube

- Dán URL video YouTube vào ô input
- Nhấn "Xử lý video"

### 3. Chờ xử lý

- Hệ thống sẽ tự động:
  - Tải video
  - Trích xuất transcript
  - Phân tích nội dung bằng AI
  - Cắt video thành các đoạn ngắn
  - Tạo metadata SEO

### 4. Xem kết quả

- Xem danh sách video đã xử lý
- Preview từng video
- Tải xuống video
- Copy metadata để upload lên YouTube

## 🔧 API Documentation

Sau khi chạy backend, truy cập: http://localhost:8000/docs

### Endpoints chính

- `POST /api/v1/videos/process` - Xử lý video
- `GET /api/v1/videos` - Lấy danh sách video
- `GET /api/v1/shorts` - Lấy danh sách shorts
- `GET /api/v1/health` - Health check

## 📁 Cấu trúc dự án

```
youtube-short-creator/
├── backend/                 # Backend API (FastAPI)
│   ├── app/
│   │   ├── api/            # API endpoints
│   │   ├── core/           # Cấu hình và settings
│   │   ├── models/         # Database models
│   │   ├── services/       # Business logic
│   │   └── utils/          # Utilities
│   ├── tests/              # Unit tests
│   └── requirements.txt    # Python dependencies
├── frontend/               # Frontend (React)
│   ├── src/
│   │   ├── components/     # React components
│   │   ├── pages/          # Pages
│   │   ├── services/       # API services
│   │   └── utils/          # Utilities
│   └── package.json        # Node dependencies
├── deploy/                 # Deployment scripts
│   ├── deploy-all.ps1      # Windows deployment
│   ├── deploy-all.sh       # Linux/Mac deployment
│   └── README-DEPLOYMENT.md
├── docs/                   # Documentation
├── logs/                   # Application logs
├── temp/                   # Temporary files
├── docker-compose.yml      # Docker configuration
└── README.md              # This file
```

## 🧪 Testing

```bash
# Backend tests
cd backend
pytest

# Frontend tests
cd frontend
npm test

# E2E tests
npm run test:e2e
```

## 📊 Monitoring

### Health Check

```bash
curl http://localhost:8000/health
```

### Logs

```bash
# Backend logs
tail -f logs/app.log

# Frontend logs
pm2 logs youtube-short-creator-frontend
```

### Metrics

- **CPU Usage**: Monitor qua PM2 hoặc system tools
- **Memory Usage**: Xem trong dashboard
- **Database**: PostgreSQL stats
- **API Response Time**: Logs và monitoring tools

## 🔒 Security

### API Security

- Rate limiting
- Input validation
- CORS configuration
- Authentication (optional)

### File Security

- File type validation
- Size limits
- Virus scanning (optional)

### Database Security

- Connection encryption
- Query parameterization
- Access control

## 🚀 Deployment

### Windows Server

```powershell
# Chạy script triển khai
cd deploy
.\deploy-all.ps1
```

### Linux/Mac

```bash
# Chạy script triển khai
cd deploy
./deploy-all.sh
```

### Docker

```bash
# Production với Docker
docker-compose -f docker-compose.prod.yml up -d
```

### Cloud Platforms

- **AWS**: EC2 + RDS + S3
- **Google Cloud**: Compute Engine + Cloud SQL + Storage
- **Azure**: Virtual Machines + Database + Blob Storage
- **DigitalOcean**: Droplets + Managed Database + Spaces

## 🤝 Contributing

1. Fork repository
2. Tạo feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to branch (`git push origin feature/AmazingFeature`)
5. Tạo Pull Request

## 📝 License

Distributed under the MIT License. See `LICENSE` for more information.

## 👥 Authors

- **Your Name** - *Initial work* - [YourGitHub](https://github.com/yourusername)

## 🙏 Acknowledgments

- [FastAPI](https://fastapi.tiangolo.com/) - Web framework
- [React](https://reactjs.org/) - UI library
- [Material-UI](https://mui.com/) - Component library
- [Google Gemini](https://ai.google.dev/) - AI API
- [FFmpeg](https://ffmpeg.org/) - Video processing
- [yt-dlp](https://github.com/yt-dlp/yt-dlp) - YouTube downloader

## 📞 Support

- **Email**: support@youtubeshortcreator.com
- **GitHub Issues**: [Create an issue](https://github.com/yourusername/youtube-short-creator/issues)
- **Documentation**: [Wiki](https://github.com/yourusername/youtube-short-creator/wiki)

## 🗺️ Roadmap

- [ ] **v1.1**: Thêm support cho TikTok, Instagram Reels
- [ ] **v1.2**: AI voice-over và subtitle generation
- [ ] **v1.3**: Batch processing và scheduling
- [ ] **v1.4**: Advanced analytics và reporting
- [ ] **v2.0**: Multi-language support
- [ ] **v2.1**: Mobile app (React Native)
- [ ] **v2.2**: API marketplace và integrations

---

⭐ **Nếu project này hữu ích, hãy cho một star!** ⭐