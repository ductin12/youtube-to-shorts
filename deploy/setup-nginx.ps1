# Script cấu hình Nginx reverse proxy
# Chạy với quyền Administrator

Write-Host "🌐 Cấu hình Nginx reverse proxy..." -ForegroundColor Green

# Kiểm tra quyền Administrator
if (-NOT ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")) {
    Write-Host "❌ Cần chạy với quyền Administrator!" -ForegroundColor Red
    exit 1
}

# Đường dẫn dự án
$projectPath = "C:\youtube-short-creator"
$nginxPath = "C:\tools\nginx"
$nginxConfPath = "$nginxPath\conf\nginx.conf"

# Kiểm tra Nginx
Write-Host "`n🔍 Kiểm tra Nginx..." -ForegroundColor Yellow

if (-not (Test-Path $nginxPath)) {
    Write-Host "❌ Nginx chưa được cài đặt tại $nginxPath" -ForegroundColor Red
    Write-Host "Vui lòng chạy script cài đặt dependencies trước" -ForegroundColor Yellow
    exit 1
}

# Backup cấu hình cũ
Write-Host "`n💾 Backup cấu hình cũ..." -ForegroundColor Yellow

if (Test-Path $nginxConfPath) {
    $backupPath = "$nginxConfPath.backup.$(Get-Date -Format 'yyyyMMdd_HHmmss')"
    Copy-Item -Path $nginxConfPath -Destination $backupPath
    Write-Host "✅ Cấu hình cũ đã được backup: $backupPath" -ForegroundColor Green
}

# Tạo cấu hình Nginx
Write-Host "`n📝 Tạo cấu hình Nginx..." -ForegroundColor Yellow

$nginxConfig = @"
worker_processes auto;
error_log C:\youtube-short-creator\logs\nginx_error.log;
pid C:\youtube-short-creator\logs\nginx.pid;

events {
    worker_connections 1024;
    use select;
}

http {
    include       mime.types;
    default_type  application/octet-stream;
    
    log_format main '`$remote_addr - `$remote_user [`$time_local] "`$request" '
                    '`$status `$body_bytes_sent "`$http_referer" '
                    '"`$http_user_agent" "`$http_x_forwarded_for"';
    
    access_log C:\youtube-short-creator\logs\nginx_access.log main;
    
    sendfile        on;
    tcp_nopush      on;
    tcp_nodelay     on;
    keepalive_timeout  65;
    types_hash_max_size 2048;
    
    # Gzip compression
    gzip on;
    gzip_vary on;
    gzip_min_length 1024;
    gzip_proxied any;
    gzip_comp_level 6;
    gzip_types
        text/plain
        text/css
        text/xml
        text/javascript
        application/json
        application/javascript
        application/xml+rss
        application/atom+xml
        image/svg+xml;
    
    # Rate limiting
    limit_req_zone `$binary_remote_addr zone=api:10m rate=10r/s;
    limit_req_zone `$binary_remote_addr zone=general:10m rate=30r/s;
    
    # Upstream backend
    upstream backend {
        server 127.0.0.1:8000;
        keepalive 32;
    }
    
    # Upstream frontend
    upstream frontend {
        server 127.0.0.1:3000;
        keepalive 32;
    }
    
    server {
        listen 80;
        server_name ai.thecliffresort.com.vn localhost;
        
        # Security headers
        add_header X-Frame-Options "SAMEORIGIN" always;
        add_header X-XSS-Protection "1; mode=block" always;
        add_header X-Content-Type-Options "nosniff" always;
        add_header Referrer-Policy "no-referrer-when-downgrade" always;
        add_header Content-Security-Policy "default-src 'self' http: https: data: blob: 'unsafe-inline'" always;
        
        # API routes
        location /api/ {
            limit_req zone=api burst=20 nodelay;
            
            proxy_pass http://backend;
            proxy_http_version 1.1;
            proxy_set_header Upgrade `$http_upgrade;
            proxy_set_header Connection 'upgrade';
            proxy_set_header Host `$host;
            proxy_set_header X-Real-IP `$remote_addr;
            proxy_set_header X-Forwarded-For `$proxy_add_x_forwarded_for;
            proxy_set_header X-Forwarded-Proto `$scheme;
            proxy_cache_bypass `$http_upgrade;
            
            # Timeouts
            proxy_connect_timeout 60s;
            proxy_send_timeout 60s;
            proxy_read_timeout 60s;
        }
        
        # Health check
        location /health {
            proxy_pass http://backend/health;
            proxy_http_version 1.1;
            proxy_set_header Host `$host;
            proxy_set_header X-Real-IP `$remote_addr;
            proxy_set_header X-Forwarded-For `$proxy_add_x_forwarded_for;
            proxy_set_header X-Forwarded-Proto `$scheme;
        }
        
        # API Documentation
        location /docs {
            proxy_pass http://backend/docs;
            proxy_http_version 1.1;
            proxy_set_header Host `$host;
            proxy_set_header X-Real-IP `$remote_addr;
            proxy_set_header X-Forwarded-For `$proxy_add_x_forwarded_for;
            proxy_set_header X-Forwarded-Proto `$scheme;
        }
        
        # Static files (if serving from Nginx)
        location /static/ {
            alias C:\youtube-short-creator\frontend\build\static\;
            expires 1y;
            add_header Cache-Control "public, immutable";
        }
        
        # Frontend routes
        location / {
            limit_req zone=general burst=50 nodelay;
            
            proxy_pass http://frontend;
            proxy_http_version 1.1;
            proxy_set_header Upgrade `$http_upgrade;
            proxy_set_header Connection 'upgrade';
            proxy_set_header Host `$host;
            proxy_set_header X-Real-IP `$remote_addr;
            proxy_set_header X-Forwarded-For `$proxy_add_x_forwarded_for;
            proxy_set_header X-Forwarded-Proto `$scheme;
            proxy_cache_bypass `$http_upgrade;
            
            # Timeouts
            proxy_connect_timeout 60s;
            proxy_send_timeout 60s;
            proxy_read_timeout 60s;
        }
        
        # Error pages
        error_page 404 /404.html;
        error_page 500 502 503 504 /50x.html;
        
        location = /50x.html {
            root C:\youtube-short-creator\frontend\build;
        }
    }
    
    # Additional server for direct access (optional)
    server {
        listen 8080;
        server_name localhost;
        
        location / {
            proxy_pass http://frontend;
            proxy_http_version 1.1;
            proxy_set_header Host `$host;
            proxy_set_header X-Real-IP `$remote_addr;
            proxy_set_header X-Forwarded-For `$proxy_add_x_forwarded_for;
            proxy_set_header X-Forwarded-Proto `$scheme;
        }
    }
}
"@

# Ghi cấu hình Nginx
$nginxConfig | Out-File -FilePath $nginxConfPath -Encoding UTF8

Write-Host "✅ Cấu hình Nginx đã được tạo" -ForegroundColor Green

# Tạo thư mục logs cho Nginx
Write-Host "`n📁 Tạo thư mục logs cho Nginx..." -ForegroundColor Yellow

$nginxLogsDir = "$projectPath\logs\nginx"
if (-not (Test-Path $nginxLogsDir)) {
    New-Item -ItemType Directory -Path $nginxLogsDir -Force
    Write-Host "✅ Thư mục logs Nginx đã được tạo: $nginxLogsDir" -ForegroundColor Green
}

# Tạo script quản lý Nginx
Write-Host "`n📋 Tạo script quản lý Nginx..." -ForegroundColor Yellow

$nginxManagementScript = @"
# Script quản lý Nginx

param(
    [Parameter(Mandatory=`$true)]
    [ValidateSet("start", "stop", "restart", "reload", "status", "test", "logs")]
    [string]`$Action
)

`$nginxExe = "C:\tools\nginx\nginx.exe"
`$nginxConf = "C:\tools\nginx\conf\nginx.conf"

switch (`$Action) {
    "start" {
        Write-Host "🚀 Khởi động Nginx..." -ForegroundColor Green
        & `$nginxExe
        Start-Sleep -Seconds 2
        if (Get-Process nginx -ErrorAction SilentlyContinue) {
            Write-Host "✅ Nginx đã khởi động thành công" -ForegroundColor Green
        } else {
            Write-Host "❌ Không thể khởi động Nginx" -ForegroundColor Red
        }
    }
    "stop" {
        Write-Host "🛑 Dừng Nginx..." -ForegroundColor Yellow
        & `$nginxExe -s stop
        Write-Host "✅ Nginx đã dừng" -ForegroundColor Green
    }
    "restart" {
        Write-Host "🔄 Khởi động lại Nginx..." -ForegroundColor Blue
        & `$nginxExe -s stop
        Start-Sleep -Seconds 2
        & `$nginxExe
        Write-Host "✅ Nginx đã khởi động lại" -ForegroundColor Green
    }
    "reload" {
        Write-Host "🔄 Reload cấu hình Nginx..." -ForegroundColor Blue
        & `$nginxExe -s reload
        Write-Host "✅ Cấu hình Nginx đã được reload" -ForegroundColor Green
    }
    "status" {
        Write-Host "📊 Trạng thái Nginx:" -ForegroundColor Cyan
        if (Get-Process nginx -ErrorAction SilentlyContinue) {
            Write-Host "✅ Nginx đang chạy" -ForegroundColor Green
            Get-Process nginx | Format-Table ProcessName, Id, CPU, WorkingSet
        } else {
            Write-Host "❌ Nginx không chạy" -ForegroundColor Red
        }
    }
    "test" {
        Write-Host "🧪 Kiểm tra cấu hình Nginx..." -ForegroundColor Cyan
        & `$nginxExe -t
        if (`$LASTEXITCODE -eq 0) {
            Write-Host "✅ Cấu hình Nginx hợp lệ" -ForegroundColor Green
        } else {
            Write-Host "❌ Cấu hình Nginx có lỗi" -ForegroundColor Red
        }
    }
    "logs" {
        Write-Host "📋 Logs Nginx:" -ForegroundColor Cyan
        Get-Content "C:\youtube-short-creator\logs\nginx_access.log" -Tail 20
    }
}
"@

$nginxManagementFile = "$projectPath\manage-nginx.ps1"
$nginxManagementScript | Out-File -FilePath $nginxManagementFile -Encoding UTF8

Write-Host "✅ Script quản lý Nginx đã được tạo: $nginxManagementFile" -ForegroundColor Green

# Kiểm tra cấu hình Nginx
Write-Host "`n🧪 Kiểm tra cấu hình Nginx..." -ForegroundColor Yellow

$nginxExe = "$nginxPath\nginx.exe"
& $nginxExe -t

if ($LASTEXITCODE -eq 0) {
    Write-Host "✅ Cấu hình Nginx hợp lệ" -ForegroundColor Green
} else {
    Write-Host "❌ Cấu hình Nginx có lỗi" -ForegroundColor Red
    exit 1
}

# Khởi động Nginx
Write-Host "`n🚀 Khởi động Nginx..." -ForegroundColor Yellow

try {
    & $nginxExe
    Start-Sleep -Seconds 3
    
    if (Get-Process nginx -ErrorAction SilentlyContinue) {
        Write-Host "✅ Nginx đã khởi động thành công" -ForegroundColor Green
    } else {
        Write-Host "⚠️ Nginx có thể chưa khởi động hoàn toàn" -ForegroundColor Yellow
    }
} catch {
    Write-Host "❌ Lỗi khi khởi động Nginx: $($_.Exception.Message)" -ForegroundColor Red
}

# Tạo Windows Service cho Nginx
Write-Host "`n🔧 Tạo Windows Service cho Nginx..." -ForegroundColor Yellow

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
$serviceName = "YouTubeShortCreatorNginx"
$serviceDisplayName = "YouTube Short Creator Nginx"
$serviceDescription = "Nginx reverse proxy for YouTube Short Creator"

# Xóa service cũ nếu có
try {
    nssm stop $serviceName
    nssm remove $serviceName confirm
    Write-Host "✅ Service cũ đã được xóa" -ForegroundColor Green
} catch {
    Write-Host "ℹ️ Không có service cũ để xóa" -ForegroundColor Blue
}

# Tạo service mới
nssm install $serviceName $nginxExe
nssm set $serviceName AppDirectory $nginxPath
nssm set $serviceName DisplayName $serviceDisplayName
nssm set $serviceName Description $serviceDescription
nssm set $serviceName Start SERVICE_AUTO_START

Write-Host "✅ Windows Service đã được tạo: $serviceName" -ForegroundColor Green

# Kiểm tra kết nối
Write-Host "`n🔍 Kiểm tra kết nối..." -ForegroundColor Yellow

try {
    $response = Invoke-RestMethod -Uri "http://localhost/health" -Method GET -TimeoutSec 10
    Write-Host "✅ Nginx đang hoạt động và proxy thành công" -ForegroundColor Green
} catch {
    Write-Host "⚠️ Nginx có thể chưa sẵn sàng hoàn toàn" -ForegroundColor Yellow
}

Write-Host "`n🎉 Cấu hình Nginx hoàn tất!" -ForegroundColor Green
Write-Host "`n📋 Thông tin Nginx:" -ForegroundColor Cyan
Write-Host "• URL: http://ai.thecliffresort.com.vn" -ForegroundColor White
Write-Host "• API: http://ai.thecliffresort.com.vn/api/" -ForegroundColor White
Write-Host "• Docs: http://ai.thecliffresort.com.vn/docs" -ForegroundColor White
Write-Host "• Health: http://ai.thecliffresort.com.vn/health" -ForegroundColor White
Write-Host "• Service: $serviceName" -ForegroundColor White
Write-Host "• Config: $nginxConfPath" -ForegroundColor White
Write-Host "• Logs: C:\youtube-short-creator\logs\nginx" -ForegroundColor White
Write-Host "`n🔧 Quản lý Nginx:" -ForegroundColor Yellow
Write-Host "• Khởi động: .\manage-nginx.ps1 start" -ForegroundColor White
Write-Host "• Dừng: .\manage-nginx.ps1 stop" -ForegroundColor White
Write-Host "• Khởi động lại: .\manage-nginx.ps1 restart" -ForegroundColor White
Write-Host "• Reload: .\manage-nginx.ps1 reload" -ForegroundColor White
Write-Host "• Trạng thái: .\manage-nginx.ps1 status" -ForegroundColor White
Write-Host "• Kiểm tra config: .\manage-nginx.ps1 test" -ForegroundColor White
Write-Host "• Logs: .\manage-nginx.ps1 logs" -ForegroundColor White
