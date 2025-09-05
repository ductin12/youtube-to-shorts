# Script cấu hình database PostgreSQL
# Chạy với quyền Administrator

Write-Host "🐘 Cấu hình database PostgreSQL..." -ForegroundColor Green

# Kiểm tra quyền Administrator
if (-NOT ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")) {
    Write-Host "❌ Cần chạy với quyền Administrator!" -ForegroundColor Red
    exit 1
}

# Cấu hình biến môi trường
$env:PGPASSWORD = "misa@cl1508"

# Tạo database và user
Write-Host "`n📊 Tạo database và user..." -ForegroundColor Yellow

$sqlCommands = @"
-- Tạo database
CREATE DATABASE youtube_short_creator;

-- Tạo user
CREATE USER youtube_user WITH PASSWORD 'youtube_password_2024';

-- Cấp quyền
GRANT ALL PRIVILEGES ON DATABASE youtube_short_creator TO youtube_user;

-- Kết nối database và cấp quyền schema
\c youtube_short_creator;
GRANT ALL ON SCHEMA public TO youtube_user;
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO youtube_user;
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public TO youtube_user;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON TABLES TO youtube_user;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON SEQUENCES TO youtube_user;
"@

# Lưu SQL commands vào file tạm
$tempSqlFile = "C:\temp\setup_database.sql"
$sqlCommands | Out-File -FilePath $tempSqlFile -Encoding UTF8

try {
    # Chạy SQL commands
    Write-Host "Chạy SQL commands..."
    psql -U postgres -f $tempSqlFile
    
    Write-Host "✅ Database và user đã được tạo thành công!" -ForegroundColor Green
} catch {
    Write-Host "❌ Lỗi khi tạo database: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
} finally {
    # Xóa file tạm
    if (Test-Path $tempSqlFile) {
        Remove-Item $tempSqlFile
    }
}

# Tạo file .env cho database
Write-Host "`n📝 Tạo file .env..." -ForegroundColor Yellow

$envContent = @"
# Database Configuration
DATABASE_URL=postgresql://youtube_user:youtube_password_2024@localhost:5432/youtube_short_creator

# API Keys (Cần cập nhật)
GEMINI_API_KEY=your_gemini_api_key_here
YOUTUBE_API_KEY=your_youtube_api_key_here

# Application Settings
DEBUG=False
LOG_LEVEL=INFO
SECRET_KEY=your_secret_key_here_$(Get-Random)

# Video Processing
MAX_VIDEO_DURATION=3600
MAX_SHORT_DURATION=59
MIN_SHORT_DURATION=15

# File Storage
TEMP_DIR=C:\youtube-short-creator\temp
LOG_DIR=C:\youtube-short-creator\logs
MAX_FILE_SIZE=104857600

# Security
ALLOWED_HOSTS=ai.thecliffresort.com.vn,localhost,127.0.0.1

# AI Settings
GEMINI_MODEL=gemini-pro
MAX_TOKENS=1000

# YouTube Settings
YOUTUBE_DL_OPTIONS={"format": "best[height<=720]", "writesubtitles": true, "writeautomaticsub": true, "subtitleslangs": ["vi", "en"], "skip_download": false}

# Redis (for caching)
REDIS_URL=redis://localhost:6379
"@

$envFile = "C:\youtube-short-creator\.env"
$envContent | Out-File -FilePath $envFile -Encoding UTF8

Write-Host "✅ File .env đã được tạo tại: $envFile" -ForegroundColor Green

# Tạo thư mục cần thiết
Write-Host "`n📁 Tạo thư mục cần thiết..." -ForegroundColor Yellow

$directories = @(
    "C:\youtube-short-creator",
    "C:\youtube-short-creator\temp",
    "C:\youtube-short-creator\logs",
    "C:\youtube-short-creator\backend",
    "C:\youtube-short-creator\frontend"
)

foreach ($dir in $directories) {
    if (-not (Test-Path $dir)) {
        New-Item -ItemType Directory -Path $dir -Force
        Write-Host "✅ Tạo thư mục: $dir" -ForegroundColor Green
    } else {
        Write-Host "ℹ️ Thư mục đã tồn tại: $dir" -ForegroundColor Blue
    }
}

# Kiểm tra kết nối database
Write-Host "`n🔍 Kiểm tra kết nối database..." -ForegroundColor Yellow

try {
    $testQuery = "SELECT version();"
    $result = psql -U youtube_user -d youtube_short_creator -c $testQuery
    Write-Host "✅ Kết nối database thành công!" -ForegroundColor Green
    Write-Host "Database version: $($result[1])" -ForegroundColor Blue
} catch {
    Write-Host "❌ Không thể kết nối database: $($_.Exception.Message)" -ForegroundColor Red
}

# Tạo script backup database
Write-Host "`n💾 Tạo script backup database..." -ForegroundColor Yellow

$backupScript = @"
# Script backup database
# Chạy hàng ngày để backup database

`$backupDir = "C:\youtube-short-creator\backups"
`$timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
`$backupFile = "`$backupDir\youtube_short_creator_`$timestamp.sql"

# Tạo thư mục backup nếu chưa có
if (-not (Test-Path `$backupDir)) {
    New-Item -ItemType Directory -Path `$backupDir -Force
}

# Backup database
`$env:PGPASSWORD = "youtube_password_2024"
pg_dump -U youtube_user -h localhost youtube_short_creator > `$backupFile

Write-Host "Backup completed: `$backupFile"
"@

$backupScriptFile = "C:\youtube-short-creator\backup-database.ps1"
$backupScript | Out-File -FilePath $backupScriptFile -Encoding UTF8

Write-Host "✅ Script backup đã được tạo tại: $backupScriptFile" -ForegroundColor Green

Write-Host "`n🎉 Cấu hình database hoàn tất!" -ForegroundColor Green
Write-Host "`n📋 Thông tin database:" -ForegroundColor Cyan
Write-Host "• Database: youtube_short_creator" -ForegroundColor White
Write-Host "• User: youtube_user" -ForegroundColor White
Write-Host "• Password: youtube_password_2024" -ForegroundColor White
Write-Host "• Host: localhost" -ForegroundColor White
Write-Host "• Port: 5432" -ForegroundColor White
Write-Host "`n⚠️ Nhớ cập nhật API keys trong file .env!" -ForegroundColor Yellow
