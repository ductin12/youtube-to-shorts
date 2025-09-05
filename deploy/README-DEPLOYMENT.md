# 🚀 HƯỚNG DẪN TRIỂN KHAI YOUTUBE SHORT CREATOR

## 📋 TỔNG QUAN

Hướng dẫn triển khai ứng dụng YouTube Short Creator trên Windows Server với địa chỉ `ai.thecliffresort.com.vn`.

## 🎯 YÊU CẦU HỆ THỐNG

### Phần cứng tối thiểu:
- **CPU**: 2 cores (khuyến nghị 4+ cores)
- **RAM**: 4GB (khuyến nghị 8GB+)
- **Storage**: 20GB trống (khuyến nghị 50GB+)
- **Network**: Kết nối internet ổn định

### Phần mềm cần thiết:
- **Windows Server** 2016+ hoặc Windows 10/11
- **PowerShell** 5.1+
- **Quyền Administrator**

## 🚀 TRIỂN KHAI NHANH

### Bước 1: Chuẩn bị
```powershell
# Mở PowerShell với quyền Administrator
# Tải code về server
# Giải nén vào thư mục bất kỳ
```

### Bước 2: Chạy script triển khai tự động
```powershell
# Di chuyển vào thư mục deploy
cd .\deploy

# Chạy script triển khai toàn bộ
.\deploy-all.ps1
```

### Bước 3: Cập nhật API Keys
```powershell
# Mở file .env
notepad C:\youtube-short-creator\.env

# Cập nhật các API keys:
GEMINI_API_KEY=your_actual_gemini_api_key_here
YOUTUBE_API_KEY=your_actual_youtube_api_key_here

# Restart backend service
.\manage-backend-service.ps1 restart
```

## 📁 CẤU TRÚC THƯ MỤC SAU KHI TRIỂN KHAI

```
C:\youtube-short-creator\
├── backend\                 # Backend FastAPI
│   ├── app\                # Source code
│   ├── venv\               # Virtual environment
│   └── .env                # Environment variables
├── frontend\               # Frontend React
│   ├── src\                # Source code
│   ├── build\              # Production build
│   └── .env                # Environment variables
├── logs\                   # Application logs
│   ├── app.log
│   ├── error.log
│   ├── nginx_access.log
│   └── nginx_error.log
├── monitoring\             # Monitoring scripts
│   ├── health-check.ps1
│   ├── real-time-monitoring.ps1
│   ├── log-analysis.ps1
│   └── alert-system.ps1
├── temp\                   # Temporary files
└── deploy\                 # Deployment scripts
```

## 🔧 QUẢN LÝ ỨNG DỤNG

### Backend Service
```powershell
# Khởi động
.\manage-backend-service.ps1 start

# Dừng
.\manage-backend-service.ps1 stop

# Khởi động lại
.\manage-backend-service.ps1 restart

# Xem trạng thái
.\manage-backend-service.ps1 status
```

### Frontend PM2
```powershell
# Khởi động
.\manage-frontend-pm2.ps1 start

# Dừng
.\manage-frontend-pm2.ps1 stop

# Khởi động lại
.\manage-frontend-pm2.ps1 restart

# Xem trạng thái
.\manage-frontend-pm2.ps1 status

# Xem logs
.\manage-frontend-pm2.ps1 logs

# Monitor real-time
.\manage-frontend-pm2.ps1 monit
```

### Nginx
```powershell
# Khởi động
.\manage-nginx.ps1 start

# Dừng
.\manage-nginx.ps1 stop

# Khởi động lại
.\manage-nginx.ps1 restart

# Reload config
.\manage-nginx.ps1 reload

# Xem trạng thái
.\manage-nginx.ps1 status

# Kiểm tra config
.\manage-nginx.ps1 test

# Xem logs
.\manage-nginx.ps1 logs
```

## 📊 MONITORING

### Health Check
```powershell
# Chạy health check một lần
.\monitoring\health-check.ps1

# Chạy health check định kỳ (mỗi 5 phút)
# Đã được cấu hình tự động trong scheduled task
```

### Real-time Monitoring
```powershell
# Monitor real-time (30 giây/lần)
.\monitoring\real-time-monitoring.ps1 -Continuous

# Monitor với interval tùy chỉnh
.\monitoring\real-time-monitoring.ps1 -Interval 60 -Continuous
```

### Log Analysis
```powershell
# Xem tất cả logs
.\monitoring\log-analysis.ps1 -LogType all

# Xem log cụ thể
.\monitoring\log-analysis.ps1 -LogType app
.\monitoring\log-analysis.ps1 -LogType error
.\monitoring\log-analysis.ps1 -LogType nginx_access
.\monitoring\log-analysis.ps1 -LogType nginx_error
.\monitoring\log-analysis.ps1 -LogType frontend

# Xem số dòng tùy chỉnh
.\monitoring\log-analysis.ps1 -LogType all -Lines 100
```

### Alert System
```powershell
# Chạy alert check
.\monitoring\alert-system.ps1

# Gửi alert qua webhook
.\monitoring\alert-system.ps1 -Webhook "https://hooks.slack.com/your-webhook-url"

# Gửi alert qua email (cần cấu hình thêm)
.\monitoring\alert-system.ps1 -Email "admin@example.com"
```

## 🌐 TRUY CẬP ỨNG DỤNG

### URLs chính:
- **Ứng dụng**: http://ai.thecliffresort.com.vn
- **API**: http://ai.thecliffresort.com.vn/api/
- **API Docs**: http://ai.thecliffresort.com.vn/docs
- **Health Check**: http://ai.thecliffresort.com.vn/health

### URLs phụ:
- **Frontend trực tiếp**: http://localhost:3000
- **Backend trực tiếp**: http://localhost:8000
- **Nginx trực tiếp**: http://localhost:8080

## 🔒 BẢO MẬT

### Firewall
```powershell
# Mở port 80 (HTTP)
New-NetFirewallRule -DisplayName "HTTP" -Direction Inbound -Protocol TCP -LocalPort 80 -Action Allow

# Mở port 443 (HTTPS) - nếu cần
New-NetFirewallRule -DisplayName "HTTPS" -Direction Inbound -Protocol TCP -LocalPort 443 -Action Allow

# Mở port 8000 (Backend) - chỉ local
New-NetFirewallRule -DisplayName "Backend" -Direction Inbound -Protocol TCP -LocalPort 8000 -Action Allow -RemoteAddress LocalSubnet

# Mở port 3000 (Frontend) - chỉ local
New-NetFirewallRule -DisplayName "Frontend" -Direction Inbound -Protocol TCP -LocalPort 3000 -Action Allow -RemoteAddress LocalSubnet
```

### SSL Certificate (Tùy chọn)
```powershell
# Cài đặt Let's Encrypt
# Sử dụng Certbot hoặc Win-ACME
# Cấu hình Nginx để sử dụng SSL
```

## 🗄️ DATABASE

### Thông tin kết nối:
- **Host**: localhost
- **Port**: 5432
- **Database**: youtube_short_creator
- **Username**: youtube_user
- **Password**: youtube_password_2024

### Backup Database:
```powershell
# Chạy script backup tự động
.\backup-database.ps1

# Backup thủ công
$env:PGPASSWORD = "youtube_password_2024"
pg_dump -U youtube_user -h localhost youtube_short_creator > backup_$(Get-Date -Format 'yyyyMMdd_HHmmss').sql
```

### Restore Database:
```powershell
# Restore từ backup
$env:PGPASSWORD = "youtube_password_2024"
psql -U youtube_user -h localhost youtube_short_creator < backup_file.sql
```

## 🔄 CẬP NHẬT ỨNG DỤNG

### Cập nhật Backend:
```powershell
# Dừng service
.\manage-backend-service.ps1 stop

# Copy code mới
# Cập nhật dependencies
cd C:\youtube-short-creator\backend
.\venv\Scripts\Activate.ps1
pip install -r requirements.txt

# Khởi động lại
.\manage-backend-service.ps1 start
```

### Cập nhật Frontend:
```powershell
# Build và deploy
.\build-deploy-frontend.ps1
```

## 🐛 TROUBLESHOOTING

### Lỗi thường gặp:

#### 1. Backend không khởi động
```powershell
# Kiểm tra logs
Get-Content C:\youtube-short-creator\logs\app.log -Tail 20

# Kiểm tra port 8000
netstat -an | findstr :8000

# Kiểm tra service
Get-Service -Name "YouTubeShortCreatorBackend"
```

#### 2. Frontend không khởi động
```powershell
# Kiểm tra PM2
pm2 status

# Kiểm tra logs
pm2 logs youtube-short-creator-frontend

# Restart PM2
pm2 restart youtube-short-creator-frontend
```

#### 3. Nginx không hoạt động
```powershell
# Kiểm tra config
.\manage-nginx.ps1 test

# Kiểm tra port 80
netstat -an | findstr :80

# Kiểm tra service
Get-Service -Name "YouTubeShortCreatorNginx"
```

#### 4. Database không kết nối
```powershell
# Kiểm tra PostgreSQL service
Get-Service -Name "postgresql*"

# Kiểm tra kết nối
$env:PGPASSWORD = "youtube_password_2024"
psql -U youtube_user -d youtube_short_creator -c "SELECT 1;"
```

### Logs quan trọng:
- **Backend**: `C:\youtube-short-creator\logs\app.log`
- **Error**: `C:\youtube-short-creator\logs\error.log`
- **Nginx Access**: `C:\youtube-short-creator\logs\nginx_access.log`
- **Nginx Error**: `C:\youtube-short-creator\logs\nginx_error.log`
- **Frontend**: `C:\youtube-short-creator\logs\frontend-out.log`

## 📞 HỖ TRỢ

### Thông tin hệ thống:
- **Server**: ai.thecliffresort.com.vn
- **OS**: Windows Server
- **Application Path**: C:\youtube-short-creator
- **Logs Path**: C:\youtube-short-creator\logs

### Scripts hữu ích:
- **Health Check**: `.\monitoring\health-check.ps1`
- **Real-time Monitor**: `.\monitoring\real-time-monitoring.ps1 -Continuous`
- **Log Analysis**: `.\monitoring\log-analysis.ps1 -LogType all`
- **Alert System**: `.\monitoring\alert-system.ps1`

## ✅ CHECKLIST SAU KHI TRIỂN KHAI

- [ ] Ứng dụng truy cập được tại http://ai.thecliffresort.com.vn
- [ ] API hoạt động tại http://ai.thecliffresort.com.vn/api/
- [ ] API Docs truy cập được tại http://ai.thecliffresort.com.vn/docs
- [ ] Health check trả về "healthy" tại http://ai.thecliffresort.com.vn/health
- [ ] Cập nhật API keys trong file .env
- [ ] Restart backend service sau khi cập nhật API keys
- [ ] Kiểm tra firewall và mở port cần thiết
- [ ] Cấu hình DNS trỏ về server
- [ ] Test chức năng upload và xử lý video
- [ ] Thiết lập backup database định kỳ
- [ ] Cấu hình monitoring và alerting

---

**🎉 Chúc mừng! Ứng dụng YouTube Short Creator đã sẵn sàng hoạt động!**
