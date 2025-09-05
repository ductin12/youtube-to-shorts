# Script upload dự án lên GitHub
# Chạy với quyền Administrator

Write-Host "🚀 UPLOAD DỰ ÁN LÊN GITHUB" -ForegroundColor Green
Write-Host "=========================" -ForegroundColor Green

# Kiểm tra Git
Write-Host "`n🔍 Kiểm tra Git..." -ForegroundColor Yellow
try {
    $gitVersion = git --version 2>&1
    Write-Host "✅ Git: $gitVersion" -ForegroundColor Green
} catch {
    Write-Host "❌ Git chưa được cài đặt" -ForegroundColor Red
    Write-Host "Vui lòng cài đặt Git từ: https://git-scm.com/" -ForegroundColor Yellow
    exit 1
}

# Kiểm tra GitHub CLI
Write-Host "`n🔍 Kiểm tra GitHub CLI..." -ForegroundColor Yellow
try {
    $ghVersion = gh --version 2>&1
    Write-Host "✅ GitHub CLI: $ghVersion" -ForegroundColor Green
} catch {
    Write-Host "⚠️ GitHub CLI chưa được cài đặt" -ForegroundColor Yellow
    Write-Host "Cài đặt GitHub CLI từ: https://cli.github.com/" -ForegroundColor Yellow
    Write-Host "Hoặc sử dụng phương pháp thủ công" -ForegroundColor Yellow
}

# Đường dẫn dự án
$projectPath = Get-Location
Write-Host "`n📁 Đường dẫn dự án: $projectPath" -ForegroundColor Cyan

# Kiểm tra Git repository
Write-Host "`n🔍 Kiểm tra Git repository..." -ForegroundColor Yellow
if (Test-Path ".git") {
    Write-Host "✅ Đã có Git repository" -ForegroundColor Green
} else {
    Write-Host "📦 Khởi tạo Git repository..." -ForegroundColor Yellow
    git init
    Write-Host "✅ Git repository đã được khởi tạo" -ForegroundColor Green
}

# Cấu hình Git user (nếu chưa có)
Write-Host "`n🔧 Cấu hình Git user..." -ForegroundColor Yellow
$gitUser = git config --global user.name
$gitEmail = git config --global user.email

if (-not $gitUser -or -not $gitEmail) {
    Write-Host "⚠️ Chưa cấu hình Git user" -ForegroundColor Yellow
    $userName = Read-Host "Nhập tên của bạn"
    $userEmail = Read-Host "Nhập email của bạn"
    
    git config --global user.name $userName
    git config --global user.email $userEmail
    Write-Host "✅ Git user đã được cấu hình" -ForegroundColor Green
} else {
    Write-Host "✅ Git user: $gitUser <$gitEmail>" -ForegroundColor Green
}

# Thêm files vào Git
Write-Host "`n📦 Thêm files vào Git..." -ForegroundColor Yellow
git add .
Write-Host "✅ Files đã được thêm vào staging area" -ForegroundColor Green

# Commit changes
Write-Host "`n💾 Commit changes..." -ForegroundColor Yellow
$commitMessage = "Initial commit: YouTube Short Creator application

- Backend FastAPI với AI video processing
- Frontend React với Material-UI
- Database PostgreSQL với SQLAlchemy
- Video processing với FFmpeg và yt-dlp
- AI analysis với Google Gemini
- Deployment scripts cho Windows Server
- Monitoring và health check system
- Complete documentation và setup guides"

git commit -m $commitMessage
Write-Host "✅ Changes đã được commit" -ForegroundColor Green

# Tạo repository trên GitHub
Write-Host "`n🌐 Tạo repository trên GitHub..." -ForegroundColor Yellow

# Sử dụng GitHub CLI nếu có
if (Get-Command gh -ErrorAction SilentlyContinue) {
    Write-Host "Sử dụng GitHub CLI..." -ForegroundColor Blue
    
    # Login GitHub CLI
    gh auth login
    
    # Tạo repository
    $repoName = Read-Host "Nhập tên repository (mặc định: youtube-short-creator)"
    if (-not $repoName) {
        $repoName = "youtube-short-creator"
    }
    
    $repoDescription = "AI-powered YouTube Shorts creator from long videos"
    $repoVisibility = Read-Host "Repository visibility (public/private) [public]"
    if (-not $repoVisibility) {
        $repoVisibility = "public"
    }
    
    gh repo create $repoName --description $repoDescription --$repoVisibility
    Write-Host "✅ Repository đã được tạo: https://github.com/$gitUser/$repoName" -ForegroundColor Green
    
    # Add remote origin
    git remote add origin "https://github.com/$gitUser/$repoName.git"
    
} else {
    Write-Host "⚠️ GitHub CLI không có sẵn" -ForegroundColor Yellow
    Write-Host "Vui lòng tạo repository thủ công trên GitHub:" -ForegroundColor Yellow
    Write-Host "1. Truy cập: https://github.com/new" -ForegroundColor White
    Write-Host "2. Tạo repository mới" -ForegroundColor White
    Write-Host "3. Copy URL repository" -ForegroundColor White
    
    $repoUrl = Read-Host "Nhập URL repository GitHub"
    if ($repoUrl) {
        git remote add origin $repoUrl
        Write-Host "✅ Remote origin đã được thêm" -ForegroundColor Green
    } else {
        Write-Host "⚠️ Không có URL repository, bỏ qua bước này" -ForegroundColor Yellow
    }
}

# Push lên GitHub
Write-Host "`n🚀 Push lên GitHub..." -ForegroundColor Yellow
try {
    git branch -M main
    git push -u origin main
    Write-Host "✅ Code đã được push lên GitHub thành công!" -ForegroundColor Green
} catch {
    Write-Host "❌ Lỗi khi push lên GitHub: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host "Vui lòng kiểm tra kết nối internet và thử lại" -ForegroundColor Yellow
}

# Tạo GitHub Pages (tùy chọn)
Write-Host "`n📄 Tạo GitHub Pages..." -ForegroundColor Yellow
$createPages = Read-Host "Bạn có muốn tạo GitHub Pages cho documentation? (y/N)"
if ($createPages -eq "y" -or $createPages -eq "Y") {
    Write-Host "Tạo GitHub Pages..." -ForegroundColor Blue
    
    # Tạo thư mục docs
    if (-not (Test-Path "docs")) {
        New-Item -ItemType Directory -Path "docs" -Force
    }
    
    # Copy README vào docs
    Copy-Item "README.md" "docs/index.md"
    
    # Tạo _config.yml cho Jekyll
    $jekyllConfig = @"
title: YouTube Short Creator
description: AI-powered YouTube Shorts creator from long videos
theme: minima
plugins:
  - jekyll-feed
  - jekyll-sitemap
  - jekyll-seo-tag
"@
    $jekyllConfig | Out-File -FilePath "docs/_config.yml" -Encoding UTF8
    
    # Commit và push docs
    git add docs/
    git commit -m "Add documentation for GitHub Pages"
    git push origin main
    
    Write-Host "✅ GitHub Pages đã được tạo" -ForegroundColor Green
    Write-Host "Truy cập: https://$gitUser.github.io/$repoName" -ForegroundColor Cyan
}

# Tạo release đầu tiên
Write-Host "`n🏷️ Tạo release đầu tiên..." -ForegroundColor Yellow
$createRelease = Read-Host "Bạn có muốn tạo release đầu tiên? (y/N)"
if ($createRelease -eq "y" -or $createRelease -eq "Y") {
    $releaseVersion = Read-Host "Nhập version (mặc định: v1.0.0)"
    if (-not $releaseVersion) {
        $releaseVersion = "v1.0.0"
    }
    
    $releaseTitle = "🎬 YouTube Short Creator $releaseVersion"
    $releaseNotes = @"
## 🎉 Initial Release

### ✨ Features
- 🔗 YouTube video URL input
- 📝 Automatic transcript extraction
- 🤖 AI content analysis with Google Gemini
- ✂️ Smart video cutting (under 59s)
- 🏷️ SEO metadata generation
- 👀 Preview and download
- 📊 Management dashboard
- 🔄 Batch processing

### 🛠️ Technology Stack
- **Backend**: FastAPI + Python 3.8+
- **Frontend**: React 18 + TypeScript
- **Database**: PostgreSQL + SQLAlchemy
- **AI**: Google Gemini API
- **Video**: FFmpeg + yt-dlp
- **Deployment**: Windows Server + Nginx

### 📦 Installation
\`\`\`bash
# Clone repository
git clone https://github.com/$gitUser/$repoName.git
cd $repoName

# Setup backend
cd backend
python -m venv venv
source venv/bin/activate  # Windows: venv\Scripts\activate
pip install -r requirements.txt

# Setup frontend
cd ../frontend
npm install

# Run application
# Backend: uvicorn app.main:app --reload
# Frontend: npm start
\`\`\`

### 📚 Documentation
- [Setup Guide](README.md)
- [API Documentation](http://localhost:8000/docs)
- [Deployment Guide](deploy/README-DEPLOYMENT.md)

### 🤝 Contributing
We welcome contributions! Please see [CONTRIBUTING.md](CONTRIBUTING.md) for details.

### 📄 License
This project is licensed under the MIT License - see [LICENSE](LICENSE) file for details.
"@
    
    if (Get-Command gh -ErrorAction SilentlyContinue) {
        gh release create $releaseVersion --title $releaseTitle --notes $releaseNotes
        Write-Host "✅ Release $releaseVersion đã được tạo" -ForegroundColor Green
    } else {
        Write-Host "⚠️ GitHub CLI không có sẵn" -ForegroundColor Yellow
        Write-Host "Vui lòng tạo release thủ công trên GitHub" -ForegroundColor Yellow
    }
}

# Tóm tắt
Write-Host "`n🎉 HOÀN THÀNH UPLOAD LÊN GITHUB!" -ForegroundColor Green
Write-Host "=================================" -ForegroundColor Green

Write-Host "`n📋 THÔNG TIN REPOSITORY:" -ForegroundColor Cyan
Write-Host "• Repository: https://github.com/$gitUser/$repoName" -ForegroundColor White
Write-Host "• Main branch: main" -ForegroundColor White
Write-Host "• Latest commit: $(git log -1 --pretty=format:'%h - %s')" -ForegroundColor White

Write-Host "`n🔗 LINKS HỮU ÍCH:" -ForegroundColor Yellow
Write-Host "• Repository: https://github.com/$gitUser/$repoName" -ForegroundColor White
Write-Host "• Issues: https://github.com/$gitUser/$repoName/issues" -ForegroundColor White
Write-Host "• Discussions: https://github.com/$gitUser/$repoName/discussions" -ForegroundColor White
Write-Host "• Actions: https://github.com/$gitUser/$repoName/actions" -ForegroundColor White

if ($createPages -eq "y" -or $createPages -eq "Y") {
    Write-Host "• Documentation: https://$gitUser.github.io/$repoName" -ForegroundColor White
}

Write-Host "`n📝 BƯỚC TIẾP THEO:" -ForegroundColor Yellow
Write-Host "1. Cập nhật API keys trong file .env" -ForegroundColor White
Write-Host "2. Test ứng dụng trên server" -ForegroundColor White
Write-Host "3. Cấu hình CI/CD pipeline (tùy chọn)" -ForegroundColor White
Write-Host "4. Thêm collaborators (nếu cần)" -ForegroundColor White
Write-Host "5. Tạo issues cho các tính năng mới" -ForegroundColor White

Write-Host "`n✨ Chúc mừng! Dự án đã được upload lên GitHub thành công!" -ForegroundColor Green
