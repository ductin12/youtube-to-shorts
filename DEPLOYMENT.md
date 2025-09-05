# Hướng dẫn Triển khai YouTube Short Creator

## Yêu cầu hệ thống

### Phần cứng tối thiểu
- CPU: 2 cores
- RAM: 4GB
- Storage: 20GB SSD
- Network: 100Mbps

### Phần cứng khuyến nghị
- CPU: 4+ cores
- RAM: 8GB+
- Storage: 50GB+ SSD
- Network: 1Gbps

## Cài đặt Dependencies

### 1. Cài đặt FFmpeg
```bash
# Ubuntu/Debian
sudo apt update
sudo apt install ffmpeg

# CentOS/RHEL
sudo yum install epel-release
sudo yum install ffmpeg

# macOS
brew install ffmpeg

# Windows
# Tải từ https://ffmpeg.org/download.html
```

### 2. Cài đặt Python Dependencies
```bash
cd backend
pip install -r requirements.txt
```

### 3. Cài đặt Node.js Dependencies
```bash
cd frontend
npm install
```

## Cấu hình Environment

### 1. Tạo file .env
```bash
cp env.example .env
```

### 2. Cấu hình các biến môi trường
```env
# API Keys
GEMINI_API_KEY=your_gemini_api_key_here
YOUTUBE_API_KEY=your_youtube_api_key_here

# Database
DATABASE_URL=postgresql://user:password@localhost:5432/youtube_short_creator

# Application Settings
DEBUG=False
LOG_LEVEL=INFO
SECRET_KEY=your_secret_key_here

# Security
ALLOWED_HOSTS=yourdomain.com,www.yourdomain.com
```

## Triển khai với Docker

### 1. Build và chạy với Docker Compose
```bash
docker-compose up -d
```

### 2. Kiểm tra trạng thái
```bash
docker-compose ps
docker-compose logs -f
```

## Triển khai Production

### 1. Sử dụng Nginx + Gunicorn

#### Cài đặt Gunicorn
```bash
pip install gunicorn
```

#### Tạo file gunicorn.conf.py
```python
bind = "0.0.0.0:8000"
workers = 4
worker_class = "uvicorn.workers.UvicornWorker"
worker_connections = 1000
max_requests = 1000
max_requests_jitter = 100
timeout = 30
keepalive = 2
```

#### Chạy với Gunicorn
```bash
gunicorn -c gunicorn.conf.py app.main:app
```

### 2. Cấu hình Nginx
```nginx
server {
    listen 80;
    server_name yourdomain.com;

    location / {
        proxy_pass http://127.0.0.1:3000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
    }

    location /api/ {
        proxy_pass http://127.0.0.1:8000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
    }
}
```

### 3. SSL với Let's Encrypt
```bash
sudo apt install certbot python3-certbot-nginx
sudo certbot --nginx -d yourdomain.com
```

## Monitoring và Logging

### 1. Cấu hình Log Rotation
```bash
sudo nano /etc/logrotate.d/youtube-short-creator
```

```conf
/var/log/youtube-short-creator/*.log {
    daily
    missingok
    rotate 30
    compress
    delaycompress
    notifempty
    create 644 www-data www-data
}
```

### 2. Monitoring với Prometheus
```yaml
# prometheus.yml
global:
  scrape_interval: 15s

scrape_configs:
  - job_name: 'youtube-short-creator'
    static_configs:
      - targets: ['localhost:8000']
```

### 3. Health Checks
```bash
# Kiểm tra API
curl http://localhost:8000/health

# Kiểm tra database
psql -h localhost -U user -d youtube_short_creator -c "SELECT 1;"
```

## Backup và Recovery

### 1. Backup Database
```bash
pg_dump -h localhost -U user youtube_short_creator > backup_$(date +%Y%m%d_%H%M%S).sql
```

### 2. Backup Files
```bash
tar -czf files_backup_$(date +%Y%m%d_%H%M%S).tar.gz /path/to/temp /path/to/logs
```

### 3. Restore Database
```bash
psql -h localhost -U user youtube_short_creator < backup_file.sql
```

## Scaling

### 1. Horizontal Scaling
- Sử dụng load balancer (Nginx, HAProxy)
- Deploy multiple backend instances
- Sử dụng Redis cho session storage

### 2. Database Scaling
- Sử dụng PostgreSQL read replicas
- Implement connection pooling
- Consider database sharding for large datasets

### 3. File Storage
- Sử dụng cloud storage (AWS S3, Google Cloud Storage)
- Implement CDN cho static files
- Sử dụng distributed file system

## Security

### 1. Firewall Configuration
```bash
# UFW
sudo ufw allow 22
sudo ufw allow 80
sudo ufw allow 443
sudo ufw enable
```

### 2. SSL/TLS
- Sử dụng Let's Encrypt cho SSL certificates
- Implement HSTS headers
- Sử dụng strong cipher suites

### 3. API Security
- Implement rate limiting
- Sử dụng API keys
- Validate all inputs
- Implement CORS properly

## Troubleshooting

### 1. Common Issues

#### FFmpeg not found
```bash
# Kiểm tra FFmpeg installation
ffmpeg -version

# Cài đặt lại nếu cần
sudo apt install ffmpeg
```

#### Database connection issues
```bash
# Kiểm tra PostgreSQL status
sudo systemctl status postgresql

# Kiểm tra connection
psql -h localhost -U user -d youtube_short_creator
```

#### Memory issues
```bash
# Kiểm tra memory usage
free -h
htop

# Tăng swap nếu cần
sudo fallocate -l 2G /swapfile
sudo chmod 600 /swapfile
sudo mkswap /swapfile
sudo swapon /swapfile
```

### 2. Log Analysis
```bash
# Xem logs
tail -f /var/log/youtube-short-creator/app.log
tail -f /var/log/youtube-short-creator/error.log

# Tìm lỗi
grep "ERROR" /var/log/youtube-short-creator/*.log
```

### 3. Performance Monitoring
```bash
# CPU usage
top
htop

# Disk usage
df -h
du -sh /path/to/app

# Network usage
iftop
nethogs
```

## Maintenance

### 1. Regular Tasks
- Backup database daily
- Clean up temporary files
- Monitor disk space
- Update dependencies
- Review logs

### 2. Updates
```bash
# Update application
git pull origin main
docker-compose down
docker-compose up -d

# Update dependencies
pip install -r requirements.txt --upgrade
npm update
```

### 3. Health Monitoring
- Set up monitoring alerts
- Monitor API response times
- Track error rates
- Monitor resource usage

