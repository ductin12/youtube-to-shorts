# Script triển khai backend FastAPI
# Chạy với quyền Administrator

Write-Host "🚀 Triển khai backend FastAPI..." -ForegroundColor Green

# Kiểm tra quyền Administrator
if (-NOT ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")) {
    Write-Host "❌ Cần chạy với quyền Administrator!" -ForegroundColor Red
    exit 1
}

# Đường dẫn dự án
$projectPath = "C:\youtube-short-creator"
$backendPath = "$projectPath\backend"

# Tạo thư mục backend nếu chưa có
if (-not (Test-Path $backendPath)) {
    New-Item -ItemType Directory -Path $backendPath -Force
    Write-Host "✅ Tạo thư mục backend: $backendPath" -ForegroundColor Green
}

# Copy code backend
Write-Host "`n📁 Copy code backend..." -ForegroundColor Yellow

$sourceBackend = ".\backend"
if (Test-Path $sourceBackend) {
    Copy-Item -Path "$sourceBackend\*" -Destination $backendPath -Recurse -Force
    Write-Host "✅ Code backend đã được copy" -ForegroundColor Green
} else {
    Write-Host "❌ Không tìm thấy thư mục backend source" -ForegroundColor Red
    exit 1
}

# Tạo virtual environment
Write-Host "`n🐍 Tạo virtual environment..." -ForegroundColor Yellow

$venvPath = "$backendPath\venv"
if (Test-Path $venvPath) {
    Remove-Item -Path $venvPath -Recurse -Force
}

python -m venv $venvPath
Write-Host "✅ Virtual environment đã được tạo" -ForegroundColor Green

# Activate virtual environment và cài đặt dependencies
Write-Host "`n📦 Cài đặt dependencies..." -ForegroundColor Yellow

$activateScript = "$venvPath\Scripts\Activate.ps1"
& $activateScript

# Upgrade pip
python -m pip install --upgrade pip

# Cài đặt requirements
$requirementsFile = "$backendPath\requirements.txt"
if (Test-Path $requirementsFile) {
    pip install -r $requirementsFile
    Write-Host "✅ Dependencies đã được cài đặt" -ForegroundColor Green
} else {
    Write-Host "❌ Không tìm thấy requirements.txt" -ForegroundColor Red
    exit 1
}

# Tạo file .env cho backend
Write-Host "`n📝 Tạo file .env cho backend..." -ForegroundColor Yellow

$backendEnvContent = @"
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

$backendEnvFile = "$backendPath\.env"
$backendEnvContent | Out-File -FilePath $backendEnvFile -Encoding UTF8

Write-Host "✅ File .env backend đã được tạo" -ForegroundColor Green

# Tạo script chạy backend
Write-Host "`n⚡ Tạo script chạy backend..." -ForegroundColor Yellow

$runBackendScript = @"
# Script chạy backend FastAPI
cd $backendPath
& "$venvPath\Scripts\Activate.ps1"
uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload
"@

$runBackendFile = "$projectPath\run-backend.ps1"
$runBackendScript | Out-File -FilePath $runBackendFile -Encoding UTF8

Write-Host "✅ Script chạy backend đã được tạo: $runBackendFile" -ForegroundColor Green

# Tạo Windows Service cho backend
Write-Host "`n🔧 Tạo Windows Service cho backend..." -ForegroundColor Yellow

# Cài đặt NSSM nếu chưa có
try {
    $nssmVersion = nssm version 2>&1
    Write-Host "✅ NSSM đã có: $nssmVersion" -ForegroundColor Green
} catch {
    Write-Host "Cài đặt NSSM..."
    choco install nssm -y
    Write-Host "✅ NSSM đã được cài đặt" -ForegroundColor Green
}

# Tạo service
$serviceName = "YouTubeShortCreatorBackend"
$serviceDisplayName = "YouTube Short Creator Backend"
$serviceDescription = "Backend API service for YouTube Short Creator"

# Xóa service cũ nếu có
try {
    nssm stop $serviceName
    nssm remove $serviceName confirm
    Write-Host "✅ Service cũ đã được xóa" -ForegroundColor Green
} catch {
    Write-Host "ℹ️ Không có service cũ để xóa" -ForegroundColor Blue
}

# Tạo service mới
$pythonExe = "$venvPath\Scripts\python.exe"
$appPath = "$backendPath\app\main.py"

nssm install $serviceName $pythonExe
nssm set $serviceName Parameters "-m uvicorn app.main:app --host 0.0.0.0 --port 8000"
nssm set $serviceName AppDirectory $backendPath
nssm set $serviceName DisplayName $serviceDisplayName
nssm set $serviceName Description $serviceDescription
nssm set $serviceName Start SERVICE_AUTO_START

Write-Host "✅ Windows Service đã được tạo: $serviceName" -ForegroundColor Green

# Tạo script quản lý service
Write-Host "`n📋 Tạo script quản lý service..." -ForegroundColor Yellow

$serviceManagementScript = @"
# Script quản lý Windows Service cho backend

param(
    [Parameter(Mandatory=`$true)]
    [ValidateSet("start", "stop", "restart", "status", "install", "uninstall")]
    [string]`$Action
)

`$serviceName = "YouTubeShortCreatorBackend"

switch (`$Action) {
    "start" {
        Write-Host "🚀 Khởi động service..." -ForegroundColor Green
        nssm start `$serviceName
    }
    "stop" {
        Write-Host "🛑 Dừng service..." -ForegroundColor Yellow
        nssm stop `$serviceName
    }
    "restart" {
        Write-Host "🔄 Khởi động lại service..." -ForegroundColor Blue
        nssm restart `$serviceName
    }
    "status" {
        Write-Host "📊 Trạng thái service:" -ForegroundColor Cyan
        nssm status `$serviceName
    }
    "install" {
        Write-Host "📦 Cài đặt service..." -ForegroundColor Green
        nssm install `$serviceName
    }
    "uninstall" {
        Write-Host "🗑️ Gỡ cài đặt service..." -ForegroundColor Red
        nssm stop `$serviceName
        nssm remove `$serviceName confirm
    }
}
"@

$serviceManagementFile = "$projectPath\manage-backend-service.ps1"
$serviceManagementScript | Out-File -FilePath $serviceManagementFile -Encoding UTF8

Write-Host "✅ Script quản lý service đã được tạo: $serviceManagementFile" -ForegroundColor Green

# Khởi động service
Write-Host "`n🚀 Khởi động backend service..." -ForegroundColor Yellow

try {
    nssm start $serviceName
    Start-Sleep -Seconds 5
    
    # Kiểm tra trạng thái
    $status = nssm status $serviceName
    if ($status -like "*SERVICE_RUNNING*") {
        Write-Host "✅ Backend service đã khởi động thành công!" -ForegroundColor Green
    } else {
        Write-Host "⚠️ Backend service có thể chưa khởi động hoàn toàn" -ForegroundColor Yellow
    }
} catch {
    Write-Host "❌ Lỗi khi khởi động service: $($_.Exception.Message)" -ForegroundColor Red
}

# Kiểm tra API
Write-Host "`n🔍 Kiểm tra API..." -ForegroundColor Yellow

try {
    $response = Invoke-RestMethod -Uri "http://localhost:8000/health" -Method GET
    Write-Host "✅ API đang hoạt động: $($response.status)" -ForegroundColor Green
} catch {
    Write-Host "⚠️ API chưa sẵn sàng, có thể cần thời gian khởi động" -ForegroundColor Yellow
}

Write-Host "`n🎉 Triển khai backend hoàn tất!" -ForegroundColor Green
Write-Host "`n📋 Thông tin backend:" -ForegroundColor Cyan
Write-Host "• URL: http://localhost:8000" -ForegroundColor White
Write-Host "• API Docs: http://localhost:8000/docs" -ForegroundColor White
Write-Host "• Service: $serviceName" -ForegroundColor White
Write-Host "• Logs: C:\youtube-short-creator\logs" -ForegroundColor White
Write-Host "`n🔧 Quản lý service:" -ForegroundColor Yellow
Write-Host "• Khởi động: .\manage-backend-service.ps1 start" -ForegroundColor White
Write-Host "• Dừng: .\manage-backend-service.ps1 stop" -ForegroundColor White
Write-Host "• Khởi động lại: .\manage-backend-service.ps1 restart" -ForegroundColor White
Write-Host "• Trạng thái: .\manage-backend-service.ps1 status" -ForegroundColor White
