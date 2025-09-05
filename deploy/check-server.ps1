# Script kiểm tra server Windows và cài đặt dependencies
# Chạy với quyền Administrator

Write-Host "🔍 Kiểm tra server Windows..." -ForegroundColor Green

# Kiểm tra quyền Administrator
if (-NOT ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")) {
    Write-Host "❌ Cần chạy với quyền Administrator!" -ForegroundColor Red
    exit 1
}

# Thông tin server
Write-Host "`n📊 Thông tin server:" -ForegroundColor Yellow
Write-Host "Computer Name: $env:COMPUTERNAME"
Write-Host "OS Version: $([System.Environment]::OSVersion.VersionString)"
Write-Host "Architecture: $([System.Environment]::GetEnvironmentVariable('PROCESSOR_ARCHITECTURE'))"

# Kiểm tra RAM
$ram = Get-WmiObject -Class Win32_ComputerSystem | Select-Object -ExpandProperty TotalPhysicalMemory
$ramGB = [math]::Round($ram / 1GB, 2)
Write-Host "RAM: $ramGB GB"

# Kiểm tra CPU
$cpu = Get-WmiObject -Class Win32_Processor | Select-Object -ExpandProperty Name
Write-Host "CPU: $cpu"

# Kiểm tra dung lượng ổ cứng
$drives = Get-WmiObject -Class Win32_LogicalDisk | Where-Object {$_.DriveType -eq 3}
Write-Host "`n💾 Dung lượng ổ cứng:"
foreach ($drive in $drives) {
    $freeGB = [math]::Round($drive.FreeSpace / 1GB, 2)
    $totalGB = [math]::Round($drive.Size / 1GB, 2)
    Write-Host "  $($drive.DeviceID) - Free: $freeGB GB / Total: $totalGB GB"
}

# Kiểm tra Python
Write-Host "`n🐍 Kiểm tra Python:" -ForegroundColor Yellow
try {
    $pythonVersion = python --version 2>&1
    Write-Host "✅ Python: $pythonVersion" -ForegroundColor Green
} catch {
    Write-Host "❌ Python chưa được cài đặt" -ForegroundColor Red
    $installPython = $true
}

# Kiểm tra Node.js
Write-Host "`n📦 Kiểm tra Node.js:" -ForegroundColor Yellow
try {
    $nodeVersion = node --version 2>&1
    Write-Host "✅ Node.js: $nodeVersion" -ForegroundColor Green
} catch {
    Write-Host "❌ Node.js chưa được cài đặt" -ForegroundColor Red
    $installNode = $true
}

# Kiểm tra FFmpeg
Write-Host "`n🎬 Kiểm tra FFmpeg:" -ForegroundColor Yellow
try {
    $ffmpegVersion = ffmpeg -version 2>&1 | Select-Object -First 1
    Write-Host "✅ FFmpeg: $ffmpegVersion" -ForegroundColor Green
} catch {
    Write-Host "❌ FFmpeg chưa được cài đặt" -ForegroundColor Red
    $installFFmpeg = $true
}

# Kiểm tra PostgreSQL
Write-Host "`n🐘 Kiểm tra PostgreSQL:" -ForegroundColor Yellow
try {
    $psqlVersion = psql --version 2>&1
    Write-Host "✅ PostgreSQL: $psqlVersion" -ForegroundColor Green
} catch {
    Write-Host "❌ PostgreSQL chưa được cài đặt" -ForegroundColor Red
    $installPostgreSQL = $true
}

# Kiểm tra Chocolatey
Write-Host "`n🍫 Kiểm tra Chocolatey:" -ForegroundColor Yellow
try {
    $chocoVersion = choco --version 2>&1
    Write-Host "✅ Chocolatey: $chocoVersion" -ForegroundColor Green
} catch {
    Write-Host "❌ Chocolatey chưa được cài đặt" -ForegroundColor Red
    $installChocolatey = $true
}

# Tóm tắt
Write-Host "`n📋 Tóm tắt:" -ForegroundColor Cyan
if ($installPython) { Write-Host "• Cần cài đặt Python" -ForegroundColor Red }
if ($installNode) { Write-Host "• Cần cài đặt Node.js" -ForegroundColor Red }
if ($installFFmpeg) { Write-Host "• Cần cài đặt FFmpeg" -ForegroundColor Red }
if ($installPostgreSQL) { Write-Host "• Cần cài đặt PostgreSQL" -ForegroundColor Red }
if ($installChocolatey) { Write-Host "• Cần cài đặt Chocolatey" -ForegroundColor Red }

if (-not ($installPython -or $installNode -or $installFFmpeg -or $installPostgreSQL -or $installChocolatey)) {
    Write-Host "✅ Tất cả dependencies đã sẵn sàng!" -ForegroundColor Green
} else {
    Write-Host "`n🔧 Chạy script cài đặt dependencies..." -ForegroundColor Yellow
    if ($installChocolatey) {
        Write-Host "Cài đặt Chocolatey..."
        Set-ExecutionPolicy Bypass -Scope Process -Force
        [System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor 3072
        iex ((New-Object System.Net.WebClient).DownloadString('https://community.chocolatey.org/install.ps1'))
    }
}

Write-Host "`n✨ Hoàn thành kiểm tra server!" -ForegroundColor Green
