#!/bin/bash

# Script setup ứng dụng YouTube Short Creator trên macOS
# Chạy với quyền thực thi

echo "🍎 SETUP YOUTUBE SHORT CREATOR TRÊN MACOS"
echo "=========================================="

# Kiểm tra macOS
if [[ "$OSTYPE" != "darwin"* ]]; then
    echo "❌ Script này chỉ chạy trên macOS"
    exit 1
fi

echo ""
echo "🔍 Kiểm tra dependencies..."

# Kiểm tra Homebrew
if command -v brew &> /dev/null; then
    brew_version=$(brew --version | head -n 1)
    echo "✅ Homebrew: $brew_version"
else
    echo "📦 Cài đặt Homebrew..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    echo "✅ Homebrew đã được cài đặt"
fi

# Cài đặt dependencies
echo ""
echo "📦 Cài đặt dependencies..."

# Python
if command -v python3 &> /dev/null; then
    python_version=$(python3 --version)
    echo "✅ Python: $python_version"
else
    echo "Cài đặt Python..."
    brew install python@3.11
    echo "✅ Python đã được cài đặt"
fi

# Node.js
if command -v node &> /dev/null; then
    node_version=$(node --version)
    echo "✅ Node.js: $node_version"
else
    echo "Cài đặt Node.js..."
    brew install node
    echo "✅ Node.js đã được cài đặt"
fi

# PostgreSQL
if command -v psql &> /dev/null; then
    psql_version=$(psql --version)
    echo "✅ PostgreSQL: $psql_version"
else
    echo "Cài đặt PostgreSQL..."
    brew install postgresql@15
    brew services start postgresql@15
    echo "✅ PostgreSQL đã được cài đặt và khởi động"
fi

# FFmpeg
if command -v ffmpeg &> /dev/null; then
    ffmpeg_version=$(ffmpeg -version | head -n 1)
    echo "✅ FFmpeg: $ffmpeg_version"
else
    echo "Cài đặt FFmpeg..."
    brew install ffmpeg
    echo "✅ FFmpeg đã được cài đặt"
fi

# Git
if command -v git &> /dev/null; then
    git_version=$(git --version)
    echo "✅ Git: $git_version"
else
    echo "Cài đặt Git..."
    brew install git
    echo "✅ Git đã được cài đặt"
fi

# GitHub CLI
if command -v gh &> /dev/null; then
    gh_version=$(gh --version | head -n 1)
    echo "✅ GitHub CLI: $gh_version"
else
    echo "Cài đặt GitHub CLI..."
    brew install gh
    echo "✅ GitHub CLI đã được cài đặt"
fi

# Tạo thư mục dự án
echo ""
echo "📁 Tạo thư mục dự án..."
project_dir="$HOME/youtube-short-creator"
if [ ! -d "$project_dir" ]; then
    mkdir -p "$project_dir"
    echo "✅ Thư mục dự án đã được tạo: $project_dir"
else
    echo "ℹ️ Thư mục dự án đã tồn tại: $project_dir"
fi

# Copy code vào thư mục dự án
echo ""
echo "📋 Copy code vào thư mục dự án..."
current_dir=$(pwd)
cp -r "$current_dir"/* "$project_dir/"
echo "✅ Code đã được copy vào $project_dir"

# Setup Backend
echo ""
echo "🐍 Setup Backend..."
cd "$project_dir/backend"

# Tạo virtual environment
python3 -m venv venv
source venv/bin/activate

# Cài đặt dependencies
pip install --upgrade pip
pip install -r requirements.txt

echo "✅ Backend dependencies đã được cài đặt"

# Setup Frontend
echo ""
echo "📦 Setup Frontend..."
cd "$project_dir/frontend"

# Cài đặt dependencies
npm install

echo "✅ Frontend dependencies đã được cài đặt"

# Tạo file .env
echo ""
echo "📝 Tạo file .env..."
cd "$project_dir"

if [ ! -f ".env" ]; then
    cp env.example .env
    echo "✅ File .env đã được tạo từ env.example"
    echo "⚠️ Vui lòng cập nhật API keys trong file .env"
else
    echo "ℹ️ File .env đã tồn tại"
fi

# Setup Database
echo ""
echo "🐘 Setup Database..."
createdb youtube_short_creator 2>/dev/null || echo "Database đã tồn tại"

# Chạy migrations
cd "$project_dir/backend"
source venv/bin/activate
alembic upgrade head

echo "✅ Database đã được setup"

# Tạo script chạy ứng dụng
echo ""
echo "⚡ Tạo script chạy ứng dụng..."

cat > "$project_dir/run-app.sh" << 'EOF'
#!/bin/bash

# Script chạy YouTube Short Creator

echo "🚀 Khởi động YouTube Short Creator..."

# Mở 3 terminal windows
osascript << 'APPLESCRIPT'
tell application "Terminal"
    -- Terminal 1: Backend
    do script "cd ~/youtube-short-creator/backend && source venv/bin/activate && uvicorn app.main:app --reload --host 0.0.0.0 --port 8000"
    
    -- Terminal 2: Frontend
    do script "cd ~/youtube-short-creator/frontend && npm start"
    
    -- Terminal 3: Database (optional)
    do script "cd ~/youtube-short-creator && echo 'Database is running on localhost:5432'"
end tell
APPLESCRIPT

echo "✅ Ứng dụng đang khởi động..."
echo "• Backend: http://localhost:8000"
echo "• Frontend: http://localhost:3000"
echo "• API Docs: http://localhost:8000/docs"
EOF

chmod +x "$project_dir/run-app.sh"

# Tạo script dừng ứng dụng
cat > "$project_dir/stop-app.sh" << 'EOF'
#!/bin/bash

# Script dừng YouTube Short Creator

echo "🛑 Dừng YouTube Short Creator..."

# Dừng backend
pkill -f "uvicorn app.main:app"

# Dừng frontend
pkill -f "npm start"

echo "✅ Ứng dụng đã được dừng"
EOF

chmod +x "$project_dir/stop-app.sh"

# Tạo script test
cat > "$project_dir/test-app.sh" << 'EOF'
#!/bin/bash

# Script test ứng dụng

echo "🧪 Test YouTube Short Creator..."

# Test backend
echo "Testing backend..."
curl -s http://localhost:8000/health || echo "❌ Backend không hoạt động"

# Test frontend
echo "Testing frontend..."
curl -s http://localhost:3000 > /dev/null && echo "✅ Frontend hoạt động" || echo "❌ Frontend không hoạt động"

# Test database
echo "Testing database..."
psql -d youtube_short_creator -c "SELECT 1;" > /dev/null 2>&1 && echo "✅ Database hoạt động" || echo "❌ Database không hoạt động"
EOF

chmod +x "$project_dir/test-app.sh"

# Tạo script upload lên GitHub
cat > "$project_dir/upload-to-github.sh" << 'EOF'
#!/bin/bash

# Script upload lên GitHub

echo "🚀 Upload lên GitHub..."

# Kiểm tra Git
if [ ! -d ".git" ]; then
    git init
fi

# Add và commit
git add .
git commit -m "Initial commit: YouTube Short Creator"

# Tạo repository trên GitHub
read -p "Nhập tên repository: " repo_name
gh repo create "$repo_name" --public --description "AI-powered YouTube Shorts creator from long videos"

# Push code
git branch -M main
git remote add origin "https://github.com/$(gh api user --jq .login)/$repo_name.git"
git push -u origin main

echo "✅ Code đã được upload lên GitHub"
EOF

chmod +x "$project_dir/upload-to-github.sh"

# Tóm tắt
echo ""
echo "🎉 SETUP HOÀN TẤT!"
echo "=================="

echo ""
echo "📁 Thư mục dự án: $project_dir"
echo ""
echo "🔧 Scripts có sẵn:"
echo "• ./run-app.sh - Khởi động ứng dụng"
echo "• ./stop-app.sh - Dừng ứng dụng"
echo "• ./test-app.sh - Test ứng dụng"
echo "• ./upload-to-github.sh - Upload lên GitHub"

echo ""
echo "📝 BƯỚC TIẾP THEO:"
echo "1. Cập nhật API keys trong file .env"
echo "2. Chạy: ./run-app.sh"
echo "3. Truy cập: http://localhost:3000"
echo "4. Test ứng dụng với URL YouTube"

echo ""
echo "⚠️ LƯU Ý:"
echo "• Đảm bảo PostgreSQL đang chạy: brew services start postgresql@15"
echo "• Cập nhật GEMINI_API_KEY trong file .env"
echo "• Có thể cần cài đặt thêm dependencies nếu gặp lỗi"

echo ""
echo "✨ Chúc mừng! Ứng dụng đã sẵn sàng chạy!"
