# Script triển khai toàn bộ ứng dụng YouTube Short Creator
# Chạy với quyền Administrator

Write-Host "🚀 TRIỂN KHAI TOÀN BỘ YOUTUBE SHORT CREATOR" -ForegroundColor Green
Write-Host "=============================================" -ForegroundColor Green

# Kiểm tra quyền Administrator
if (-NOT ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")) {
    Write-Host "❌ Cần chạy với quyền Administrator!" -ForegroundColor Red
    Write-Host "Vui lòng mở PowerShell với quyền Administrator và chạy lại script này." -ForegroundColor Yellow
    exit 1
}

# Đường dẫn script
$scriptPath = Split-Path -Parent $MyInvocation.MyCommand.Path

Write-Host "`n📋 DANH SÁCH CÁC BƯỚC TRIỂN KHAI:" -ForegroundColor Cyan
Write-Host "1. Kiểm tra server và cài đặt dependencies" -ForegroundColor White
Write-Host "2. Cấu hình database PostgreSQL" -ForegroundColor White
Write-Host "3. Triển khai backend FastAPI" -ForegroundColor White
Write-Host "4. Triển khai frontend React" -ForegroundColor White
Write-Host "5. Cấu hình Nginx reverse proxy" -ForegroundColor White
Write-Host "6. Thiết lập monitoring và health check" -ForegroundColor White

Write-Host "`n⚠️ LƯU Ý QUAN TRỌNG:" -ForegroundColor Yellow
Write-Host "• Script này sẽ cài đặt và cấu hình toàn bộ ứng dụng" -ForegroundColor White
Write-Host "• Quá trình có thể mất 10-15 phút" -ForegroundColor White
Write-Host "• Đảm bảo có kết nối internet ổn định" -ForegroundColor White
Write-Host "• Cập nhật API keys sau khi triển khai xong" -ForegroundColor White

$confirm = Read-Host "`nBạn có muốn tiếp tục? (y/N)"
if ($confirm -ne "y" -and $confirm -ne "Y") {
    Write-Host "❌ Hủy triển khai" -ForegroundColor Red
    exit 0
}

# Bước 1: Kiểm tra server và cài đặt dependencies
Write-Host "`n🔍 BƯỚC 1: Kiểm tra server và cài đặt dependencies" -ForegroundColor Green
Write-Host "=================================================" -ForegroundColor Green

try {
    & "$scriptPath\check-server.ps1"
    if ($LASTEXITCODE -ne 0) {
        Write-Host "❌ Lỗi kiểm tra server" -ForegroundColor Red
        exit 1
    }
} catch {
    Write-Host "❌ Lỗi chạy script kiểm tra server: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

try {
    & "$scriptPath\install-dependencies.ps1"
    if ($LASTEXITCODE -ne 0) {
        Write-Host "❌ Lỗi cài đặt dependencies" -ForegroundColor Red
        exit 1
    }
} catch {
    Write-Host "❌ Lỗi chạy script cài đặt dependencies: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

Write-Host "✅ Bước 1 hoàn thành!" -ForegroundColor Green

# Bước 2: Cấu hình database
Write-Host "`n🐘 BƯỚC 2: Cấu hình database PostgreSQL" -ForegroundColor Green
Write-Host "=========================================" -ForegroundColor Green

try {
    & "$scriptPath\setup-database.ps1"
    if ($LASTEXITCODE -ne 0) {
        Write-Host "❌ Lỗi cấu hình database" -ForegroundColor Red
        exit 1
    }
} catch {
    Write-Host "❌ Lỗi chạy script cấu hình database: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

Write-Host "✅ Bước 2 hoàn thành!" -ForegroundColor Green

# Bước 3: Triển khai backend
Write-Host "`n🔧 BƯỚC 3: Triển khai backend FastAPI" -ForegroundColor Green
Write-Host "=====================================" -ForegroundColor Green

try {
    & "$scriptPath\deploy-backend.ps1"
    if ($LASTEXITCODE -ne 0) {
        Write-Host "❌ Lỗi triển khai backend" -ForegroundColor Red
        exit 1
    }
} catch {
    Write-Host "❌ Lỗi chạy script triển khai backend: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

Write-Host "✅ Bước 3 hoàn thành!" -ForegroundColor Green

# Bước 4: Triển khai frontend
Write-Host "`n🎨 BƯỚC 4: Triển khai frontend React" -ForegroundColor Green
Write-Host "=====================================" -ForegroundColor Green

try {
    & "$scriptPath\deploy-frontend.ps1"
    if ($LASTEXITCODE -ne 0) {
        Write-Host "❌ Lỗi triển khai frontend" -ForegroundColor Red
        exit 1
    }
} catch {
    Write-Host "❌ Lỗi chạy script triển khai frontend: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

Write-Host "✅ Bước 4 hoàn thành!" -ForegroundColor Green

# Bước 5: Cấu hình Nginx
Write-Host "`n🌐 BƯỚC 5: Cấu hình Nginx reverse proxy" -ForegroundColor Green
Write-Host "=========================================" -ForegroundColor Green

try {
    & "$scriptPath\setup-nginx.ps1"
    if ($LASTEXITCODE -ne 0) {
        Write-Host "❌ Lỗi cấu hình Nginx" -ForegroundColor Red
        exit 1
    }
} catch {
    Write-Host "❌ Lỗi chạy script cấu hình Nginx: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

Write-Host "✅ Bước 5 hoàn thành!" -ForegroundColor Green

# Bước 6: Thiết lập monitoring
Write-Host "`n📊 BƯỚC 6: Thiết lập monitoring và health check" -ForegroundColor Green
Write-Host "===============================================" -ForegroundColor Green

try {
    & "$scriptPath\setup-monitoring.ps1"
    if ($LASTEXITCODE -ne 0) {
        Write-Host "❌ Lỗi thiết lập monitoring" -ForegroundColor Red
        exit 1
    }
} catch {
    Write-Host "❌ Lỗi chạy script thiết lập monitoring: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

Write-Host "✅ Bước 6 hoàn thành!" -ForegroundColor Green

# Kiểm tra tổng thể
Write-Host "`n🔍 KIỂM TRA TỔNG THỂ" -ForegroundColor Green
Write-Host "===================" -ForegroundColor Green

Write-Host "`n⏳ Chờ 30 giây để các service khởi động hoàn toàn..." -ForegroundColor Yellow
Start-Sleep -Seconds 30

# Chạy health check
try {
    & "C:\youtube-short-creator\monitoring\health-check.ps1"
} catch {
    Write-Host "⚠️ Không thể chạy health check tự động" -ForegroundColor Yellow
}

# Tóm tắt triển khai
Write-Host "`n🎉 TRIỂN KHAI HOÀN TẤT!" -ForegroundColor Green
Write-Host "=====================" -ForegroundColor Green

Write-Host "`n📋 THÔNG TIN ỨNG DỤNG:" -ForegroundColor Cyan
Write-Host "• URL chính: http://ai.thecliffresort.com.vn" -ForegroundColor White
Write-Host "• API: http://ai.thecliffresort.com.vn/api/" -ForegroundColor White
Write-Host "• API Docs: http://ai.thecliffresort.com.vn/docs" -ForegroundColor White
Write-Host "• Health Check: http://ai.thecliffresort.com.vn/health" -ForegroundColor White

Write-Host "`n🔧 QUẢN LÝ ỨNG DỤNG:" -ForegroundColor Yellow
Write-Host "• Backend Service: .\manage-backend-service.ps1" -ForegroundColor White
Write-Host "• Frontend PM2: .\manage-frontend-pm2.ps1" -ForegroundColor White
Write-Host "• Nginx: .\manage-nginx.ps1" -ForegroundColor White
Write-Host "• Health Check: .\monitoring\health-check.ps1" -ForegroundColor White
Write-Host "• Real-time Monitor: .\monitoring\real-time-monitoring.ps1 -Continuous" -ForegroundColor White

Write-Host "`n📁 THƯ MỤC QUAN TRỌNG:" -ForegroundColor Yellow
Write-Host "• Ứng dụng: C:\youtube-short-creator" -ForegroundColor White
Write-Host "• Logs: C:\youtube-short-creator\logs" -ForegroundColor White
Write-Host "• Monitoring: C:\youtube-short-creator\monitoring" -ForegroundColor White
Write-Host "• Database: PostgreSQL (localhost:5432)" -ForegroundColor White

Write-Host "`n⚠️ CẦN LÀM SAU KHI TRIỂN KHAI:" -ForegroundColor Red
Write-Host "1. Cập nhật API keys trong file .env:" -ForegroundColor White
Write-Host "   - GEMINI_API_KEY=your_actual_gemini_api_key" -ForegroundColor White
Write-Host "   - YOUTUBE_API_KEY=your_actual_youtube_api_key" -ForegroundColor White
Write-Host "2. Restart các service sau khi cập nhật API keys:" -ForegroundColor White
Write-Host "   - .\manage-backend-service.ps1 restart" -ForegroundColor White
Write-Host "3. Kiểm tra firewall và mở port 80, 443" -ForegroundColor White
Write-Host "4. Cấu hình DNS để trỏ ai.thecliffresort.com.vn về server này" -ForegroundColor White

Write-Host "`n🔍 KIỂM TRA NGAY:" -ForegroundColor Cyan
Write-Host "• Mở trình duyệt và truy cập: http://ai.thecliffresort.com.vn" -ForegroundColor White
Write-Host "• Kiểm tra API: http://ai.thecliffresort.com.vn/health" -ForegroundColor White
Write-Host "• Xem logs: .\monitoring\log-analysis.ps1" -ForegroundColor White

Write-Host "`n✨ Chúc mừng! Ứng dụng YouTube Short Creator đã được triển khai thành công!" -ForegroundColor Green
