# Script cài đặt dependencies cho YouTube Short Creator
# Chạy với quyền Administrator

Write-Host "🔧 Cài đặt dependencies..." -ForegroundColor Green

# Kiểm tra quyền Administrator
if (-NOT ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")) {
    Write-Host "❌ Cần chạy với quyền Administrator!" -ForegroundColor Red
    exit 1
}

# Cài đặt Chocolatey nếu chưa có
Write-Host "`n🍫 Cài đặt Chocolatey..." -ForegroundColor Yellow
try {
    $chocoVersion = choco --version 2>&1
    Write-Host "✅ Chocolatey đã có: $chocoVersion" -ForegroundColor Green
} catch {
    Write-Host "Cài đặt Chocolatey..."
    Set-ExecutionPolicy Bypass -Scope Process -Force
    [System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor 3072
    iex ((New-Object System.Net.WebClient).DownloadString('https://community.chocolatey.org/install.ps1'))
    Write-Host "✅ Chocolatey đã được cài đặt" -ForegroundColor Green
}

# Cài đặt Python
Write-Host "`n🐍 Cài đặt Python..." -ForegroundColor Yellow
try {
    $pythonVersion = python --version 2>&1
    Write-Host "✅ Python đã có: $pythonVersion" -ForegroundColor Green
} catch {
    Write-Host "Cài đặt Python..."
    choco install python -y
    # Refresh PATH
    $env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")
    Write-Host "✅ Python đã được cài đặt" -ForegroundColor Green
}

# Cài đặt Node.js
Write-Host "`n📦 Cài đặt Node.js..." -ForegroundColor Yellow
try {
    $nodeVersion = node --version 2>&1
    Write-Host "✅ Node.js đã có: $nodeVersion" -ForegroundColor Green
} catch {
    Write-Host "Cài đặt Node.js..."
    choco install nodejs -y
    # Refresh PATH
    $env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")
    Write-Host "✅ Node.js đã được cài đặt" -ForegroundColor Green
}

# Cài đặt FFmpeg
Write-Host "`n🎬 Cài đặt FFmpeg..." -ForegroundColor Yellow
try {
    $ffmpegVersion = ffmpeg -version 2>&1 | Select-Object -First 1
    Write-Host "✅ FFmpeg đã có: $ffmpegVersion" -ForegroundColor Green
} catch {
    Write-Host "Cài đặt FFmpeg..."
    choco install ffmpeg -y
    # Refresh PATH
    $env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")
    Write-Host "✅ FFmpeg đã được cài đặt" -ForegroundColor Green
}

# Cài đặt PostgreSQL
Write-Host "`n🐘 Cài đặt PostgreSQL..." -ForegroundColor Yellow
try {
    $psqlVersion = psql --version 2>&1
    Write-Host "✅ PostgreSQL đã có: $psqlVersion" -ForegroundColor Green
} catch {
    Write-Host "Cài đặt PostgreSQL..."
    choco install postgresql -y
    # Refresh PATH
    $env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")
    Write-Host "✅ PostgreSQL đã được cài đặt" -ForegroundColor Green
}

# Cài đặt Git
Write-Host "`n📁 Cài đặt Git..." -ForegroundColor Yellow
try {
    $gitVersion = git --version 2>&1
    Write-Host "✅ Git đã có: $gitVersion" -ForegroundColor Green
} catch {
    Write-Host "Cài đặt Git..."
    choco install git -y
    Write-Host "✅ Git đã được cài đặt" -ForegroundColor Green
}

# Cài đặt Nginx
Write-Host "`n🌐 Cài đặt Nginx..." -ForegroundColor Yellow
try {
    $nginxVersion = nginx -v 2>&1
    Write-Host "✅ Nginx đã có: $nginxVersion" -ForegroundColor Green
} catch {
    Write-Host "Cài đặt Nginx..."
    choco install nginx -y
    Write-Host "✅ Nginx đã được cài đặt" -ForegroundColor Green
}

# Cài đặt PM2
Write-Host "`n⚡ Cài đặt PM2..." -ForegroundColor Yellow
try {
    $pm2Version = pm2 --version 2>&1
    Write-Host "✅ PM2 đã có: $pm2Version" -ForegroundColor Green
} catch {
    Write-Host "Cài đặt PM2..."
    npm install -g pm2
    Write-Host "✅ PM2 đã được cài đặt" -ForegroundColor Green
}

# Kiểm tra lại tất cả
Write-Host "`n🔍 Kiểm tra lại tất cả dependencies..." -ForegroundColor Cyan

$dependencies = @(
    @{Name="Python"; Command="python --version"},
    @{Name="Node.js"; Command="node --version"},
    @{Name="FFmpeg"; Command="ffmpeg -version"},
    @{Name="PostgreSQL"; Command="psql --version"},
    @{Name="Git"; Command="git --version"},
    @{Name="Nginx"; Command="nginx -v"},
    @{Name="PM2"; Command="pm2 --version"}
)

$allInstalled = $true
foreach ($dep in $dependencies) {
    try {
        $version = Invoke-Expression $dep.Command 2>&1
        Write-Host "✅ $($dep.Name): $version" -ForegroundColor Green
    } catch {
        Write-Host "❌ $($dep.Name): Chưa cài đặt" -ForegroundColor Red
        $allInstalled = $false
    }
}

if ($allInstalled) {
    Write-Host "`n🎉 Tất cả dependencies đã được cài đặt thành công!" -ForegroundColor Green
} else {
    Write-Host "`n⚠️ Một số dependencies chưa được cài đặt. Vui lòng kiểm tra lại." -ForegroundColor Yellow
}

Write-Host "`n✨ Hoàn thành cài đặt dependencies!" -ForegroundColor Green
