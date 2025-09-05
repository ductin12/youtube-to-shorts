# Script thiết lập monitoring và health check
# Chạy với quyền Administrator

Write-Host "📊 Thiết lập monitoring và health check..." -ForegroundColor Green

# Kiểm tra quyền Administrator
if (-NOT ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")) {
    Write-Host "❌ Cần chạy với quyền Administrator!" -ForegroundColor Red
    exit 1
}

# Đường dẫn dự án
$projectPath = "C:\youtube-short-creator"
$monitoringPath = "$projectPath\monitoring"

# Tạo thư mục monitoring
if (-not (Test-Path $monitoringPath)) {
    New-Item -ItemType Directory -Path $monitoringPath -Force
    Write-Host "✅ Tạo thư mục monitoring: $monitoringPath" -ForegroundColor Green
}

# Tạo script health check tổng thể
Write-Host "`n🔍 Tạo script health check tổng thể..." -ForegroundColor Yellow

$healthCheckScript = @"
# Script health check tổng thể cho YouTube Short Creator

Write-Host "🔍 Health Check - YouTube Short Creator" -ForegroundColor Green
Write-Host "=====================================" -ForegroundColor Green

`$timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
Write-Host "`n⏰ Thời gian: `$timestamp" -ForegroundColor Cyan

# Kiểm tra Backend API
Write-Host "`n🔧 Backend API:" -ForegroundColor Yellow
try {
    `$backendResponse = Invoke-RestMethod -Uri "http://localhost:8000/health" -Method GET -TimeoutSec 10
    Write-Host "✅ Backend API: `$(`$backendResponse.status)" -ForegroundColor Green
} catch {
    Write-Host "❌ Backend API: Không phản hồi" -ForegroundColor Red
    `$backendStatus = "DOWN"
}

# Kiểm tra Frontend
Write-Host "`n🎨 Frontend:" -ForegroundColor Yellow
try {
    `$frontendResponse = Invoke-WebRequest -Uri "http://localhost:3000" -Method GET -TimeoutSec 10
    if (`$frontendResponse.StatusCode -eq 200) {
        Write-Host "✅ Frontend: Đang hoạt động" -ForegroundColor Green
    } else {
        Write-Host "⚠️ Frontend: Status `$(`$frontendResponse.StatusCode)" -ForegroundColor Yellow
    }
} catch {
    Write-Host "❌ Frontend: Không phản hồi" -ForegroundColor Red
}

# Kiểm tra Nginx
Write-Host "`n🌐 Nginx:" -ForegroundColor Yellow
try {
    `$nginxResponse = Invoke-WebRequest -Uri "http://localhost" -Method GET -TimeoutSec 10
    if (`$nginxResponse.StatusCode -eq 200) {
        Write-Host "✅ Nginx: Đang hoạt động" -ForegroundColor Green
    } else {
        Write-Host "⚠️ Nginx: Status `$(`$nginxResponse.StatusCode)" -ForegroundColor Yellow
    }
} catch {
    Write-Host "❌ Nginx: Không phản hồi" -ForegroundColor Red
}

# Kiểm tra Database
Write-Host "`n🐘 Database:" -ForegroundColor Yellow
try {
    `$env:PGPASSWORD = "youtube_password_2024"
    `$dbResponse = psql -U youtube_user -d youtube_short_creator -c "SELECT 1;" 2>&1
    if (`$dbResponse -like "*1*") {
        Write-Host "✅ Database: Kết nối thành công" -ForegroundColor Green
    } else {
        Write-Host "❌ Database: Kết nối thất bại" -ForegroundColor Red
    }
} catch {
    Write-Host "❌ Database: Không thể kết nối" -ForegroundColor Red
}

# Kiểm tra PM2
Write-Host "`n⚡ PM2:" -ForegroundColor Yellow
try {
    `$pm2Status = pm2 status 2>&1
    if (`$pm2Status -like "*youtube-short-creator-frontend*") {
        Write-Host "✅ PM2: Frontend đang chạy" -ForegroundColor Green
    } else {
        Write-Host "⚠️ PM2: Frontend không chạy" -ForegroundColor Yellow
    }
} catch {
    Write-Host "❌ PM2: Không thể kiểm tra" -ForegroundColor Red
}

# Kiểm tra Windows Services
Write-Host "`n🪟 Windows Services:" -ForegroundColor Yellow
`$services = @("YouTubeShortCreatorBackend", "YouTubeShortCreatorNginx")
foreach (`$service in `$services) {
    `$serviceStatus = Get-Service -Name `$service -ErrorAction SilentlyContinue
    if (`$serviceStatus) {
        if (`$serviceStatus.Status -eq "Running") {
            Write-Host "✅ `$service : `$(`$serviceStatus.Status)" -ForegroundColor Green
        } else {
            Write-Host "⚠️ `$service : `$(`$serviceStatus.Status)" -ForegroundColor Yellow
        }
    } else {
        Write-Host "❌ `$service : Không tìm thấy" -ForegroundColor Red
    }
}

# Kiểm tra tài nguyên hệ thống
Write-Host "`n💻 Tài nguyên hệ thống:" -ForegroundColor Yellow

# CPU Usage
`$cpu = Get-WmiObject -Class Win32_Processor | Measure-Object -Property LoadPercentage -Average
Write-Host "CPU Usage: `$(`$cpu.Average)%" -ForegroundColor Blue

# Memory Usage
`$memory = Get-WmiObject -Class Win32_OperatingSystem
`$totalMemory = [math]::Round(`$memory.TotalVisibleMemorySize / 1MB, 2)
`$freeMemory = [math]::Round(`$memory.FreePhysicalMemory / 1MB, 2)
`$usedMemory = `$totalMemory - `$freeMemory
`$memoryPercent = [math]::Round((`$usedMemory / `$totalMemory) * 100, 2)
Write-Host "Memory Usage: `$memoryPercent% (`$usedMemory GB / `$totalMemory GB)" -ForegroundColor Blue

# Disk Usage
`$disk = Get-WmiObject -Class Win32_LogicalDisk | Where-Object {`$_.DriveType -eq 3} | Select-Object -First 1
`$diskPercent = [math]::Round(((`$disk.Size - `$disk.FreeSpace) / `$disk.Size) * 100, 2)
Write-Host "Disk Usage: `$diskPercent% (`$([math]::Round((`$disk.Size - `$disk.FreeSpace) / 1GB, 2)) GB / `$([math]::Round(`$disk.Size / 1GB, 2)) GB)" -ForegroundColor Blue

# Kiểm tra logs
Write-Host "`n📋 Logs:" -ForegroundColor Yellow
`$logFiles = @(
    "C:\youtube-short-creator\logs\app.log",
    "C:\youtube-short-creator\logs\error.log",
    "C:\youtube-short-creator\logs\nginx_error.log",
    "C:\youtube-short-creator\logs\nginx_access.log"
)

foreach (`$logFile in `$logFiles) {
    if (Test-Path `$logFile) {
        `$logSize = [math]::Round((Get-Item `$logFile).Length / 1KB, 2)
        Write-Host "✅ `$(`$logFile.Split('\')[-1]): `$logSize KB" -ForegroundColor Green
    } else {
        Write-Host "❌ `$(`$logFile.Split('\')[-1]): Không tồn tại" -ForegroundColor Red
    }
}

Write-Host "`n✨ Health check hoàn tất!" -ForegroundColor Green
"@

$healthCheckFile = "$monitoringPath\health-check.ps1"
$healthCheckScript | Out-File -FilePath $healthCheckFile -Encoding UTF8

Write-Host "✅ Script health check đã được tạo: $healthCheckFile" -ForegroundColor Green

# Tạo script monitoring real-time
Write-Host "`n📊 Tạo script monitoring real-time..." -ForegroundColor Yellow

$monitoringScript = @"
# Script monitoring real-time cho YouTube Short Creator

param(
    [int]`$Interval = 30,
    [switch]`$Continuous
)

Write-Host "📊 Real-time Monitoring - YouTube Short Creator" -ForegroundColor Green
Write-Host "=============================================" -ForegroundColor Green
Write-Host "Interval: `$Interval seconds" -ForegroundColor Cyan
Write-Host "Press Ctrl+C to stop" -ForegroundColor Yellow
Write-Host ""

do {
    Clear-Host
    Write-Host "📊 Real-time Monitoring - YouTube Short Creator" -ForegroundColor Green
    Write-Host "=============================================" -ForegroundColor Green
    Write-Host "Time: `$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')" -ForegroundColor Cyan
    Write-Host ""

    # Backend Status
    try {
        `$backendResponse = Invoke-RestMethod -Uri "http://localhost:8000/health" -Method GET -TimeoutSec 5
        Write-Host "🔧 Backend: ✅ `$(`$backendResponse.status)" -ForegroundColor Green
    } catch {
        Write-Host "🔧 Backend: ❌ DOWN" -ForegroundColor Red
    }

    # Frontend Status
    try {
        `$frontendResponse = Invoke-WebRequest -Uri "http://localhost:3000" -Method GET -TimeoutSec 5
        Write-Host "🎨 Frontend: ✅ Status `$(`$frontendResponse.StatusCode)" -ForegroundColor Green
    } catch {
        Write-Host "🎨 Frontend: ❌ DOWN" -ForegroundColor Red
    }

    # Nginx Status
    try {
        `$nginxResponse = Invoke-WebRequest -Uri "http://localhost" -Method GET -TimeoutSec 5
        Write-Host "🌐 Nginx: ✅ Status `$(`$nginxResponse.StatusCode)" -ForegroundColor Green
    } catch {
        Write-Host "🌐 Nginx: ❌ DOWN" -ForegroundColor Red
    }

    # System Resources
    `$cpu = Get-WmiObject -Class Win32_Processor | Measure-Object -Property LoadPercentage -Average
    `$memory = Get-WmiObject -Class Win32_OperatingSystem
    `$totalMemory = [math]::Round(`$memory.TotalVisibleMemorySize / 1MB, 2)
    `$freeMemory = [math]::Round(`$memory.FreePhysicalMemory / 1MB, 2)
    `$usedMemory = `$totalMemory - `$freeMemory
    `$memoryPercent = [math]::Round((`$usedMemory / `$totalMemory) * 100, 2)

    Write-Host ""
    Write-Host "💻 System Resources:" -ForegroundColor Yellow
    Write-Host "CPU: `$(`$cpu.Average)%" -ForegroundColor Blue
    Write-Host "Memory: `$memoryPercent% (`$usedMemory GB / `$totalMemory GB)" -ForegroundColor Blue

    # Process Information
    Write-Host ""
    Write-Host "🔄 Processes:" -ForegroundColor Yellow
    `$processes = @("python", "node", "nginx")
    foreach (`$proc in `$processes) {
        `$procInfo = Get-Process -Name `$proc -ErrorAction SilentlyContinue
        if (`$procInfo) {
            `$cpuUsage = `$procInfo | Measure-Object -Property CPU -Sum
            `$memoryUsage = `$procInfo | Measure-Object -Property WorkingSet -Sum
            Write-Host "`$proc : `$(`$procInfo.Count) processes, CPU: `$([math]::Round(`$cpuUsage.Sum, 2))s, Memory: `$([math]::Round(`$memoryUsage.Sum / 1MB, 2)) MB" -ForegroundColor Blue
        } else {
            Write-Host "`$proc : Not running" -ForegroundColor Red
        }
    }

    if (`$Continuous) {
        Write-Host ""
        Write-Host "Next update in `$Interval seconds..." -ForegroundColor Gray
        Start-Sleep -Seconds `$Interval
    }

} while (`$Continuous)

Write-Host "`n✨ Monitoring stopped!" -ForegroundColor Green
"@

$monitoringFile = "$monitoringPath\real-time-monitoring.ps1"
$monitoringScript | Out-File -FilePath $monitoringFile -Encoding UTF8

Write-Host "✅ Script monitoring real-time đã được tạo: $monitoringFile" -ForegroundColor Green

# Tạo script log analysis
Write-Host "`n📋 Tạo script log analysis..." -ForegroundColor Yellow

$logAnalysisScript = @"
# Script phân tích logs cho YouTube Short Creator

param(
    [string]`$LogType = "all",
    [int]`$Lines = 50
)

Write-Host "📋 Log Analysis - YouTube Short Creator" -ForegroundColor Green
Write-Host "=====================================" -ForegroundColor Green

`$logFiles = @{
    "app" = "C:\youtube-short-creator\logs\app.log"
    "error" = "C:\youtube-short-creator\logs\error.log"
    "nginx_access" = "C:\youtube-short-creator\logs\nginx_access.log"
    "nginx_error" = "C:\youtube-short-creator\logs\nginx_error.log"
    "frontend" = "C:\youtube-short-creator\logs\frontend-out.log"
}

if (`$LogType -eq "all") {
    foreach (`$log in `$logFiles.GetEnumerator()) {
        Write-Host "`n📄 `$(`$log.Key) Log:" -ForegroundColor Yellow
        if (Test-Path `$log.Value) {
            Get-Content `$log.Value -Tail `$Lines
        } else {
            Write-Host "File không tồn tại: `$(`$log.Value)" -ForegroundColor Red
        }
    }
} else {
    if (`$logFiles.ContainsKey(`$LogType)) {
        Write-Host "`n📄 `$LogType Log:" -ForegroundColor Yellow
        if (Test-Path `$logFiles[`$LogType]) {
            Get-Content `$logFiles[`$LogType] -Tail `$Lines
        } else {
            Write-Host "File không tồn tại: `$(`$logFiles[`$LogType])" -ForegroundColor Red
        }
    } else {
        Write-Host "Log type không hợp lệ: `$LogType" -ForegroundColor Red
        Write-Host "Available types: `$(`$logFiles.Keys -join ', ')" -ForegroundColor Yellow
    }
}

Write-Host "`n✨ Log analysis hoàn tất!" -ForegroundColor Green
"@

$logAnalysisFile = "$monitoringPath\log-analysis.ps1"
$logAnalysisScript | Out-File -FilePath $logAnalysisFile -Encoding UTF8

Write-Host "✅ Script log analysis đã được tạo: $logAnalysisFile" -ForegroundColor Green

# Tạo script alert system
Write-Host "`n🚨 Tạo script alert system..." -ForegroundColor Yellow

$alertScript = @"
# Script alert system cho YouTube Short Creator

param(
    [string]`$Email = "",
    [string]`$Webhook = ""
)

Write-Host "🚨 Alert System - YouTube Short Creator" -ForegroundColor Green
Write-Host "=====================================" -ForegroundColor Green

# Kiểm tra các service quan trọng
`$alerts = @()

# Backend API
try {
    `$backendResponse = Invoke-RestMethod -Uri "http://localhost:8000/health" -Method GET -TimeoutSec 5
    if (`$backendResponse.status -ne "healthy") {
        `$alerts += "Backend API không healthy: `$(`$backendResponse.status)"
    }
} catch {
    `$alerts += "Backend API không phản hồi"
}

# Frontend
try {
    `$frontendResponse = Invoke-WebRequest -Uri "http://localhost:3000" -Method GET -TimeoutSec 5
    if (`$frontendResponse.StatusCode -ne 200) {
        `$alerts += "Frontend trả về status `$(`$frontendResponse.StatusCode)"
    }
} catch {
    `$alerts += "Frontend không phản hồi"
}

# Nginx
try {
    `$nginxResponse = Invoke-WebRequest -Uri "http://localhost" -Method GET -TimeoutSec 5
    if (`$nginxResponse.StatusCode -ne 200) {
        `$alerts += "Nginx trả về status `$(`$nginxResponse.StatusCode)"
    }
} catch {
    `$alerts += "Nginx không phản hồi"
}

# Database
try {
    `$env:PGPASSWORD = "youtube_password_2024"
    `$dbResponse = psql -U youtube_user -d youtube_short_creator -c "SELECT 1;" 2>&1
    if (`$dbResponse -notlike "*1*") {
        `$alerts += "Database không phản hồi"
    }
} catch {
    `$alerts += "Database không thể kết nối"
}

# System Resources
`$memory = Get-WmiObject -Class Win32_OperatingSystem
`$totalMemory = [math]::Round(`$memory.TotalVisibleMemorySize / 1MB, 2)
`$freeMemory = [math]::Round(`$memory.FreePhysicalMemory / 1MB, 2)
`$usedMemory = `$totalMemory - `$freeMemory
`$memoryPercent = [math]::Round((`$usedMemory / `$totalMemory) * 100, 2)

if (`$memoryPercent -gt 90) {
    `$alerts += "Memory usage cao: `$memoryPercent%"
}

# Disk Space
`$disk = Get-WmiObject -Class Win32_LogicalDisk | Where-Object {`$_.DriveType -eq 3} | Select-Object -First 1
`$diskPercent = [math]::Round(((`$disk.Size - `$disk.FreeSpace) / `$disk.Size) * 100, 2)

if (`$diskPercent -gt 90) {
    `$alerts += "Disk usage cao: `$diskPercent%"
}

# Xử lý alerts
if (`$alerts.Count -gt 0) {
    Write-Host "🚨 CÓ `$(`$alerts.Count) ALERTS:" -ForegroundColor Red
    foreach (`$alert in `$alerts) {
        Write-Host "• `$alert" -ForegroundColor Red
    }
    
    # Gửi email nếu có
    if (`$Email) {
        Write-Host "`n📧 Gửi email alert..." -ForegroundColor Yellow
        # Implement email sending logic here
    }
    
    # Gửi webhook nếu có
    if (`$Webhook) {
        Write-Host "`n🔗 Gửi webhook alert..." -ForegroundColor Yellow
        try {
            `$body = @{
                text = "YouTube Short Creator Alert: `$(`$alerts -join '; ')"
                timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
            } | ConvertTo-Json
            
            Invoke-RestMethod -Uri `$Webhook -Method POST -Body `$body -ContentType "application/json"
            Write-Host "✅ Webhook đã được gửi" -ForegroundColor Green
        } catch {
            Write-Host "❌ Lỗi gửi webhook: `$(`$_.Exception.Message)" -ForegroundColor Red
        }
    }
} else {
    Write-Host "✅ Tất cả hệ thống hoạt động bình thường" -ForegroundColor Green
}

Write-Host "`n✨ Alert check hoàn tất!" -ForegroundColor Green
"@

$alertFile = "$monitoringPath\alert-system.ps1"
$alertScript | Out-File -FilePath $alertFile -Encoding UTF8

Write-Host "✅ Script alert system đã được tạo: $alertFile" -ForegroundColor Green

# Tạo scheduled task cho monitoring
Write-Host "`n⏰ Tạo scheduled task cho monitoring..." -ForegroundColor Yellow

# Tạo task health check mỗi 5 phút
$taskName = "YouTubeShortCreatorHealthCheck"
$taskDescription = "Health check cho YouTube Short Creator mỗi 5 phút"

try {
    # Xóa task cũ nếu có
    Unregister-ScheduledTask -TaskName $taskName -Confirm:$false -ErrorAction SilentlyContinue
    
    # Tạo task mới
    $action = New-ScheduledTaskAction -Execute "PowerShell.exe" -Argument "-File `"$healthCheckFile`""
    $trigger = New-ScheduledTaskTrigger -Once -At (Get-Date) -RepetitionInterval (New-TimeSpan -Minutes 5) -RepetitionDuration (New-TimeSpan -Days 365)
    $settings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -StartWhenAvailable
    $principal = New-ScheduledTaskPrincipal -UserId "SYSTEM" -LogonType ServiceAccount -RunLevel Highest
    
    Register-ScheduledTask -TaskName $taskName -Action $action -Trigger $trigger -Settings $settings -Principal $principal -Description $taskDescription
    
    Write-Host "✅ Scheduled task đã được tạo: $taskName" -ForegroundColor Green
} catch {
    Write-Host "❌ Lỗi tạo scheduled task: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "`n🎉 Thiết lập monitoring hoàn tất!" -ForegroundColor Green
Write-Host "`n📋 Các script monitoring:" -ForegroundColor Cyan
Write-Host "• Health Check: .\monitoring\health-check.ps1" -ForegroundColor White
Write-Host "• Real-time Monitoring: .\monitoring\real-time-monitoring.ps1 -Continuous" -ForegroundColor White
Write-Host "• Log Analysis: .\monitoring\log-analysis.ps1 -LogType all" -ForegroundColor White
Write-Host "• Alert System: .\monitoring\alert-system.ps1" -ForegroundColor White
Write-Host "`n⏰ Scheduled Tasks:" -ForegroundColor Yellow
Write-Host "• Health Check: Chạy mỗi 5 phút" -ForegroundColor White
Write-Host "`n🔧 Quản lý monitoring:" -ForegroundColor Yellow
Write-Host "• Xem scheduled tasks: Get-ScheduledTask -TaskName *YouTube*" -ForegroundColor White
Write-Host "• Chạy health check: .\monitoring\health-check.ps1" -ForegroundColor White
Write-Host "• Monitor real-time: .\monitoring\real-time-monitoring.ps1 -Continuous" -ForegroundColor White
