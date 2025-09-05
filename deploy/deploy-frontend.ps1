# Script triển khai frontend React
# Chạy với quyền Administrator

Write-Host "🎨 Triển khai frontend React..." -ForegroundColor Green

# Kiểm tra quyền Administrator
if (-NOT ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")) {
    Write-Host "❌ Cần chạy với quyền Administrator!" -ForegroundColor Red
    exit 1
}

# Đường dẫn dự án
$projectPath = "C:\youtube-short-creator"
$frontendPath = "$projectPath\frontend"

# Tạo thư mục frontend nếu chưa có
if (-not (Test-Path $frontendPath)) {
    New-Item -ItemType Directory -Path $frontendPath -Force
    Write-Host "✅ Tạo thư mục frontend: $frontendPath" -ForegroundColor Green
}

# Copy code frontend
Write-Host "`n📁 Copy code frontend..." -ForegroundColor Yellow

$sourceFrontend = ".\frontend"
if (Test-Path $sourceFrontend) {
    Copy-Item -Path "$sourceFrontend\*" -Destination $frontendPath -Recurse -Force
    Write-Host "✅ Code frontend đã được copy" -ForegroundColor Green
} else {
    Write-Host "❌ Không tìm thấy thư mục frontend source" -ForegroundColor Red
    exit 1
}

# Cài đặt dependencies
Write-Host "`n📦 Cài đặt dependencies..." -ForegroundColor Yellow

Set-Location $frontendPath

# Cài đặt npm packages
npm install
if ($LASTEXITCODE -eq 0) {
    Write-Host "✅ Dependencies đã được cài đặt" -ForegroundColor Green
} else {
    Write-Host "❌ Lỗi khi cài đặt dependencies" -ForegroundColor Red
    exit 1
}

# Tạo file .env cho frontend
Write-Host "`n📝 Tạo file .env cho frontend..." -ForegroundColor Yellow

$frontendEnvContent = @"
REACT_APP_API_URL=http://ai.thecliffresort.com.vn:8000
REACT_APP_APP_NAME=YouTube Short Creator
REACT_APP_VERSION=1.0.0
"@

$frontendEnvFile = "$frontendPath\.env"
$frontendEnvContent | Out-File -FilePath $frontendEnvFile -Encoding UTF8

Write-Host "✅ File .env frontend đã được tạo" -ForegroundColor Green

# Build production
Write-Host "`n🏗️ Build production..." -ForegroundColor Yellow

npm run build
if ($LASTEXITCODE -eq 0) {
    Write-Host "✅ Build production thành công" -ForegroundColor Green
} else {
    Write-Host "❌ Lỗi khi build production" -ForegroundColor Red
    exit 1
}

# Tạo script chạy frontend
Write-Host "`n⚡ Tạo script chạy frontend..." -ForegroundColor Yellow

$runFrontendScript = @"
# Script chạy frontend React
cd $frontendPath
npm start
"@

$runFrontendFile = "$projectPath\run-frontend.ps1"
$runFrontendScript | Out-File -FilePath $runFrontendFile -Encoding UTF8

Write-Host "✅ Script chạy frontend đã được tạo: $runFrontendFile" -ForegroundColor Green

# Tạo PM2 ecosystem file
Write-Host "`n⚡ Tạo PM2 ecosystem file..." -ForegroundColor Yellow

$pm2EcosystemContent = @"
module.exports = {
  apps: [{
    name: 'youtube-short-creator-frontend',
    script: 'npm',
    args: 'start',
    cwd: '$frontendPath',
    env: {
      NODE_ENV: 'production',
      PORT: 3000
    },
    instances: 1,
    autorestart: true,
    watch: false,
    max_memory_restart: '1G',
    error_file: 'C:\\youtube-short-creator\\logs\\frontend-error.log',
    out_file: 'C:\\youtube-short-creator\\logs\\frontend-out.log',
    log_file: 'C:\\youtube-short-creator\\logs\\frontend-combined.log',
    time: true
  }]
}
"@

$pm2EcosystemFile = "$projectPath\ecosystem.config.js"
$pm2EcosystemContent | Out-File -FilePath $pm2EcosystemFile -Encoding UTF8

Write-Host "✅ PM2 ecosystem file đã được tạo: $pm2EcosystemFile" -ForegroundColor Green

# Tạo Windows Service cho frontend với PM2
Write-Host "`n🔧 Tạo Windows Service cho frontend..." -ForegroundColor Yellow

# Cài đặt PM2 Windows Service
pm2 install pm2-windows-service
pm2-service-install

# Khởi động frontend với PM2
Write-Host "`n🚀 Khởi động frontend với PM2..." -ForegroundColor Yellow

pm2 start $pm2EcosystemFile
pm2 save
pm2 startup

Write-Host "✅ Frontend đã được khởi động với PM2" -ForegroundColor Green

# Tạo script quản lý PM2
Write-Host "`n📋 Tạo script quản lý PM2..." -ForegroundColor Yellow

$pm2ManagementScript = @"
# Script quản lý PM2 cho frontend

param(
    [Parameter(Mandatory=`$true)]
    [ValidateSet("start", "stop", "restart", "status", "logs", "monit")]
    [string]`$Action
)

`$appName = "youtube-short-creator-frontend"

switch (`$Action) {
    "start" {
        Write-Host "🚀 Khởi động frontend..." -ForegroundColor Green
        pm2 start `$appName
    }
    "stop" {
        Write-Host "🛑 Dừng frontend..." -ForegroundColor Yellow
        pm2 stop `$appName
    }
    "restart" {
        Write-Host "🔄 Khởi động lại frontend..." -ForegroundColor Blue
        pm2 restart `$appName
    }
    "status" {
        Write-Host "📊 Trạng thái frontend:" -ForegroundColor Cyan
        pm2 status `$appName
    }
    "logs" {
        Write-Host "📋 Logs frontend:" -ForegroundColor Cyan
        pm2 logs `$appName
    }
    "monit" {
        Write-Host "📊 Monitor frontend:" -ForegroundColor Cyan
        pm2 monit
    }
}
"@

$pm2ManagementFile = "$projectPath\manage-frontend-pm2.ps1"
$pm2ManagementScript | Out-File -FilePath $pm2ManagementFile -Encoding UTF8

Write-Host "✅ Script quản lý PM2 đã được tạo: $pm2ManagementFile" -ForegroundColor Green

# Tạo script serve static files với Nginx
Write-Host "`n🌐 Tạo script serve static files..." -ForegroundColor Yellow

$serveStaticScript = @"
# Script serve static files với Nginx
# Frontend build files sẽ được serve bởi Nginx

`$buildPath = "$frontendPath\build"
`$nginxPath = "C:\tools\nginx\nginx.exe"

if (Test-Path `$buildPath) {
    Write-Host "✅ Build files đã sẵn sàng tại: `$buildPath" -ForegroundColor Green
    Write-Host "Frontend sẽ được serve bởi Nginx tại port 80" -ForegroundColor Blue
} else {
    Write-Host "❌ Không tìm thấy build files" -ForegroundColor Red
}
"@

$serveStaticFile = "$projectPath\serve-static.ps1"
$serveStaticScript | Out-File -FilePath $serveStaticFile -Encoding UTF8

Write-Host "✅ Script serve static đã được tạo: $serveStaticFile" -ForegroundColor Green

# Kiểm tra frontend
Write-Host "`n🔍 Kiểm tra frontend..." -ForegroundColor Yellow

try {
    $response = Invoke-RestMethod -Uri "http://localhost:3000" -Method GET -TimeoutSec 10
    Write-Host "✅ Frontend đang hoạt động tại http://localhost:3000" -ForegroundColor Green
} catch {
    Write-Host "⚠️ Frontend chưa sẵn sàng, có thể cần thời gian khởi động" -ForegroundColor Yellow
}

# Tạo script build và deploy
Write-Host "`n🏗️ Tạo script build và deploy..." -ForegroundColor Yellow

$buildDeployScript = @"
# Script build và deploy frontend

Write-Host "🏗️ Building frontend..." -ForegroundColor Green
cd $frontendPath
npm run build

if (`$LASTEXITCODE -eq 0) {
    Write-Host "✅ Build thành công" -ForegroundColor Green
    
    Write-Host "🔄 Restarting PM2..." -ForegroundColor Blue
    pm2 restart youtube-short-creator-frontend
    
    Write-Host "✅ Frontend đã được deploy thành công!" -ForegroundColor Green
} else {
    Write-Host "❌ Build thất bại" -ForegroundColor Red
    exit 1
}
"@

$buildDeployFile = "$projectPath\build-deploy-frontend.ps1"
$buildDeployScript | Out-File -FilePath $buildDeployFile -Encoding UTF8

Write-Host "✅ Script build và deploy đã được tạo: $buildDeployFile" -ForegroundColor Green

Write-Host "`n🎉 Triển khai frontend hoàn tất!" -ForegroundColor Green
Write-Host "`n📋 Thông tin frontend:" -ForegroundColor Cyan
Write-Host "• URL: http://localhost:3000" -ForegroundColor White
Write-Host "• Build: $frontendPath\build" -ForegroundColor White
Write-Host "• PM2 App: youtube-short-creator-frontend" -ForegroundColor White
Write-Host "• Logs: C:\youtube-short-creator\logs" -ForegroundColor White
Write-Host "`n🔧 Quản lý PM2:" -ForegroundColor Yellow
Write-Host "• Khởi động: .\manage-frontend-pm2.ps1 start" -ForegroundColor White
Write-Host "• Dừng: .\manage-frontend-pm2.ps1 stop" -ForegroundColor White
Write-Host "• Khởi động lại: .\manage-frontend-pm2.ps1 restart" -ForegroundColor White
Write-Host "• Trạng thái: .\manage-frontend-pm2.ps1 status" -ForegroundColor White
Write-Host "• Logs: .\manage-frontend-pm2.ps1 logs" -ForegroundColor White
Write-Host "• Monitor: .\manage-frontend-pm2.ps1 monit" -ForegroundColor White
Write-Host "`n🏗️ Build và Deploy:" -ForegroundColor Yellow
Write-Host "• Build và deploy: .\build-deploy-frontend.ps1" -ForegroundColor White
