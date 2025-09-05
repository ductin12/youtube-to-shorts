#!/bin/bash

# Script upload dự án lên GitHub cho macOS
# Chạy với quyền thực thi

echo "🚀 UPLOAD DỰ ÁN LÊN GITHUB"
echo "========================="

# Kiểm tra Git
echo ""
echo "🔍 Kiểm tra Git..."
if command -v git &> /dev/null; then
    git_version=$(git --version)
    echo "✅ Git: $git_version"
else
    echo "❌ Git chưa được cài đặt"
    echo "Cài đặt Git: brew install git"
    exit 1
fi

# Kiểm tra GitHub CLI
echo ""
echo "🔍 Kiểm tra GitHub CLI..."
if command -v gh &> /dev/null; then
    gh_version=$(gh --version | head -n 1)
    echo "✅ GitHub CLI: $gh_version"
else
    echo "⚠️ GitHub CLI chưa được cài đặt"
    echo "Cài đặt GitHub CLI: brew install gh"
    echo "Hoặc tải từ: https://cli.github.com/"
fi

# Đường dẫn dự án
project_path=$(pwd)
echo ""
echo "📁 Đường dẫn dự án: $project_path"

# Kiểm tra Git repository
echo ""
echo "🔍 Kiểm tra Git repository..."
if [ -d ".git" ]; then
    echo "✅ Đã có Git repository"
else
    echo "📦 Khởi tạo Git repository..."
    git init
    echo "✅ Git repository đã được khởi tạo"
fi

# Cấu hình Git user (nếu chưa có)
echo ""
echo "🔧 Cấu hình Git user..."
git_user=$(git config --global user.name)
git_email=$(git config --global user.email)

if [ -z "$git_user" ] || [ -z "$git_email" ]; then
    echo "⚠️ Chưa cấu hình Git user"
    read -p "Nhập tên của bạn: " user_name
    read -p "Nhập email của bạn: " user_email
    
    git config --global user.name "$user_name"
    git config --global user.email "$user_email"
    echo "✅ Git user đã được cấu hình"
else
    echo "✅ Git user: $git_user <$git_email>"
fi

# Thêm files vào Git
echo ""
echo "📦 Thêm files vào Git..."
git add .
echo "✅ Files đã được thêm vào staging area"

# Commit changes
echo ""
echo "💾 Commit changes..."
commit_message="Initial commit: YouTube Short Creator application

- Backend FastAPI với AI video processing
- Frontend React với Material-UI
- Database PostgreSQL với SQLAlchemy
- Video processing với FFmpeg và yt-dlp
- AI analysis với Google Gemini
- Deployment scripts cho macOS và Windows
- Monitoring và health check system
- Complete documentation và setup guides"

git commit -m "$commit_message"
echo "✅ Changes đã được commit"

# Tạo repository trên GitHub
echo ""
echo "🌐 Tạo repository trên GitHub..."

# Sử dụng GitHub CLI nếu có
if command -v gh &> /dev/null; then
    echo "Sử dụng GitHub CLI..."
    
    # Login GitHub CLI
    gh auth login
    
    # Tạo repository
    read -p "Nhập tên repository (mặc định: youtube-short-creator): " repo_name
    if [ -z "$repo_name" ]; then
        repo_name="youtube-short-creator"
    fi
    
    repo_description="AI-powered YouTube Shorts creator from long videos"
    read -p "Repository visibility (public/private) [public]: " repo_visibility
    if [ -z "$repo_visibility" ]; then
        repo_visibility="public"
    fi
    
    gh repo create "$repo_name" --description "$repo_description" --$repo_visibility
    echo "✅ Repository đã được tạo: https://github.com/$git_user/$repo_name"
    
    # Add remote origin
    git remote add origin "https://github.com/$git_user/$repo_name.git"
    
else
    echo "⚠️ GitHub CLI không có sẵn"
    echo "Vui lòng tạo repository thủ công trên GitHub:"
    echo "1. Truy cập: https://github.com/new"
    echo "2. Tạo repository mới"
    echo "3. Copy URL repository"
    
    read -p "Nhập URL repository GitHub: " repo_url
    if [ -n "$repo_url" ]; then
        git remote add origin "$repo_url"
        echo "✅ Remote origin đã được thêm"
    else
        echo "⚠️ Không có URL repository, bỏ qua bước này"
    fi
fi

# Push lên GitHub
echo ""
echo "🚀 Push lên GitHub..."
git branch -M main
git push -u origin main

if [ $? -eq 0 ]; then
    echo "✅ Code đã được push lên GitHub thành công!"
else
    echo "❌ Lỗi khi push lên GitHub"
    echo "Vui lòng kiểm tra kết nối internet và thử lại"
    exit 1
fi

# Tạo GitHub Pages (tùy chọn)
echo ""
echo "📄 Tạo GitHub Pages..."
read -p "Bạn có muốn tạo GitHub Pages cho documentation? (y/N): " create_pages
if [[ $create_pages =~ ^[Yy]$ ]]; then
    echo "Tạo GitHub Pages..."
    
    # Tạo thư mục docs
    if [ ! -d "docs" ]; then
        mkdir docs
    fi
    
    # Copy README vào docs
    cp README.md docs/index.md
    
    # Tạo _config.yml cho Jekyll
    cat > docs/_config.yml << EOF
title: YouTube Short Creator
description: AI-powered YouTube Shorts creator from long videos
theme: minima
plugins:
  - jekyll-feed
  - jekyll-sitemap
  - jekyll-seo-tag
EOF
    
    # Commit và push docs
    git add docs/
    git commit -m "Add documentation for GitHub Pages"
    git push origin main
    
    echo "✅ GitHub Pages đã được tạo"
    echo "Truy cập: https://$git_user.github.io/$repo_name"
fi

# Tạo release đầu tiên
echo ""
echo "🏷️ Tạo release đầu tiên..."
read -p "Bạn có muốn tạo release đầu tiên? (y/N): " create_release
if [[ $create_release =~ ^[Yy]$ ]]; then
    read -p "Nhập version (mặc định: v1.0.0): " release_version
    if [ -z "$release_version" ]; then
        release_version="v1.0.0"
    fi
    
    release_title="🎬 YouTube Short Creator $release_version"
    release_notes="## 🎉 Initial Release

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
- **Deployment**: macOS + Docker

### 📦 Installation
\`\`\`bash
# Clone repository
git clone https://github.com/$git_user/$repo_name.git
cd $repo_name

# Setup backend
cd backend
python -m venv venv
source venv/bin/activate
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
This project is licensed under the MIT License - see [LICENSE](LICENSE) file for details."
    
    if command -v gh &> /dev/null; then
        gh release create "$release_version" --title "$release_title" --notes "$release_notes"
        echo "✅ Release $release_version đã được tạo"
    else
        echo "⚠️ GitHub CLI không có sẵn"
        echo "Vui lòng tạo release thủ công trên GitHub"
    fi
fi

# Tóm tắt
echo ""
echo "🎉 HOÀN THÀNH UPLOAD LÊN GITHUB!"
echo "================================="

echo ""
echo "📋 THÔNG TIN REPOSITORY:"
echo "• Repository: https://github.com/$git_user/$repo_name"
echo "• Main branch: main"
echo "• Latest commit: $(git log -1 --pretty=format:'%h - %s')"

echo ""
echo "🔗 LINKS HỮU ÍCH:"
echo "• Repository: https://github.com/$git_user/$repo_name"
echo "• Issues: https://github.com/$git_user/$repo_name/issues"
echo "• Discussions: https://github.com/$git_user/$repo_name/discussions"
echo "• Actions: https://github.com/$git_user/$repo_name/actions"

if [[ $create_pages =~ ^[Yy]$ ]]; then
    echo "• Documentation: https://$git_user.github.io/$repo_name"
fi

echo ""
echo "📝 BƯỚC TIẾP THEO:"
echo "1. Cập nhật API keys trong file .env"
echo "2. Test ứng dụng trên máy local"
echo "3. Deploy lên server production"
echo "4. Cấu hình CI/CD pipeline (tùy chọn)"
echo "5. Thêm collaborators (nếu cần)"
echo "6. Tạo issues cho các tính năng mới"

echo ""
echo "✨ Chúc mừng! Dự án đã được upload lên GitHub thành công!"
