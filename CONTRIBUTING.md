# 🤝 Contributing to YouTube Short Creator

Cảm ơn bạn đã quan tâm đến việc đóng góp cho dự án YouTube Short Creator! Chúng tôi hoan nghênh mọi đóng góp từ cộng đồng.

## 📋 Mục lục

- [Code of Conduct](#code-of-conduct)
- [Getting Started](#getting-started)
- [How to Contribute](#how-to-contribute)
- [Development Setup](#development-setup)
- [Pull Request Process](#pull-request-process)
- [Issue Guidelines](#issue-guidelines)
- [Coding Standards](#coding-standards)
- [Testing](#testing)
- [Documentation](#documentation)

## 📜 Code of Conduct

Dự án này tuân theo [Contributor Covenant Code of Conduct](CODE_OF_CONDUCT.md). Bằng cách tham gia, bạn đồng ý tuân thủ các quy tắc này.

## 🚀 Getting Started

### 1. Fork Repository

1. Fork repository này trên GitHub
2. Clone fork của bạn về máy local:

```bash
git clone https://github.com/yourusername/youtube-short-creator.git
cd youtube-short-creator
```

### 2. Add Upstream Remote

```bash
git remote add upstream https://github.com/originalowner/youtube-short-creator.git
```

### 3. Create Development Branch

```bash
git checkout -b feature/your-feature-name
# hoặc
git checkout -b fix/your-bug-fix
```

## 🔧 Development Setup

### Prerequisites

- **Python 3.8+**
- **Node.js 16+**
- **PostgreSQL 12+**
- **FFmpeg**
- **Git**

### Backend Setup

```bash
cd backend

# Tạo virtual environment
python -m venv venv

# Activate virtual environment
# Windows:
venv\Scripts\activate
# Linux/Mac:
source venv/bin/activate

# Cài đặt dependencies
pip install -r requirements.txt
pip install -r requirements-dev.txt

# Cấu hình environment
cp ../env.example .env
# Chỉnh sửa .env với thông tin của bạn

# Chạy database migrations
alembic upgrade head

# Chạy backend
uvicorn app.main:app --reload
```

### Frontend Setup

```bash
cd frontend

# Cài đặt dependencies
npm install

# Cấu hình environment
cp ../env.example .env.local
# Chỉnh sửa .env.local với thông tin của bạn

# Chạy frontend
npm start
```

### Database Setup

```bash
# Tạo database
createdb youtube_short_creator

# Chạy migrations
cd backend
alembic upgrade head
```

## 🎯 How to Contribute

### Types of Contributions

1. **Bug Reports** - Báo cáo lỗi và vấn đề
2. **Feature Requests** - Đề xuất tính năng mới
3. **Code Contributions** - Đóng góp code
4. **Documentation** - Cải thiện tài liệu
5. **Testing** - Viết tests và cải thiện coverage
6. **Translation** - Dịch thuật đa ngôn ngữ

### Bug Reports

Khi báo cáo lỗi, vui lòng bao gồm:

- **Mô tả chi tiết** về lỗi
- **Các bước tái tạo** lỗi
- **Môi trường** (OS, Python version, Node.js version)
- **Logs** liên quan (nếu có)
- **Screenshots** (nếu cần)

### Feature Requests

Khi đề xuất tính năng mới:

- **Mô tả rõ ràng** tính năng mong muốn
- **Lý do** tại sao tính năng này hữu ích
- **Use cases** cụ thể
- **Mockups** hoặc wireframes (nếu có)

## 🔄 Pull Request Process

### 1. Before Submitting

- [ ] Code đã được test kỹ lưỡng
- [ ] Tuân thủ coding standards
- [ ] Có tests cho code mới
- [ ] Documentation đã được cập nhật
- [ ] Không có conflicts với main branch

### 2. Create Pull Request

1. **Sync với upstream:**
```bash
git fetch upstream
git checkout main
git merge upstream/main
git push origin main
```

2. **Rebase feature branch:**
```bash
git checkout feature/your-feature-name
git rebase main
```

3. **Push và tạo PR:**
```bash
git push origin feature/your-feature-name
```

### 3. PR Template

Sử dụng template sau cho PR:

```markdown
## 📝 Description
Mô tả ngắn gọn về thay đổi

## 🔗 Related Issues
Fixes #(issue_number)

## 🧪 Testing
- [ ] Unit tests pass
- [ ] Integration tests pass
- [ ] Manual testing completed

## 📸 Screenshots
(If applicable)

## 📋 Checklist
- [ ] Code follows style guidelines
- [ ] Self-review completed
- [ ] Documentation updated
- [ ] No breaking changes
```

## 🐛 Issue Guidelines

### Bug Report Template

```markdown
**Bug Description:**
Mô tả chi tiết về lỗi

**Steps to Reproduce:**
1. Go to '...'
2. Click on '....'
3. Scroll down to '....'
4. See error

**Expected Behavior:**
Mô tả hành vi mong đợi

**Actual Behavior:**
Mô tả hành vi thực tế

**Environment:**
- OS: [e.g. Windows 10, macOS 12, Ubuntu 20.04]
- Python: [e.g. 3.9.7]
- Node.js: [e.g. 16.14.0]
- Browser: [e.g. Chrome 91, Firefox 89]

**Additional Context:**
Thông tin bổ sung
```

### Feature Request Template

```markdown
**Feature Description:**
Mô tả chi tiết về tính năng

**Use Case:**
Tại sao tính năng này hữu ích?

**Proposed Solution:**
Giải pháp đề xuất

**Alternatives Considered:**
Các giải pháp khác đã xem xét

**Additional Context:**
Thông tin bổ sung
```

## 📏 Coding Standards

### Python (Backend)

- **PEP 8** style guide
- **Type hints** cho tất cả functions
- **Docstrings** cho classes và functions
- **Black** formatter
- **Flake8** linter

```python
def process_video(video_id: int, url: str) -> Dict[str, Any]:
    """
    Process a video to create shorts.
    
    Args:
        video_id: Unique identifier for the video
        url: YouTube video URL
        
    Returns:
        Dictionary containing processing results
        
    Raises:
        ValueError: If URL is invalid
        ProcessingError: If processing fails
    """
    pass
```

### TypeScript/React (Frontend)

- **ESLint** configuration
- **Prettier** formatter
- **TypeScript** strict mode
- **Functional components** với hooks
- **PropTypes** hoặc TypeScript interfaces

```typescript
interface VideoProps {
  videoId: number;
  title: string;
  duration: number;
  onProcess: (id: number) => void;
}

const VideoCard: React.FC<VideoProps> = ({ videoId, title, duration, onProcess }) => {
  return (
    <div className="video-card">
      <h3>{title}</h3>
      <p>Duration: {duration}s</p>
      <button onClick={() => onProcess(videoId)}>
        Process
      </button>
    </div>
  );
};
```

### Git Commit Messages

Sử dụng [Conventional Commits](https://www.conventionalcommits.org/):

```
feat: add video processing feature
fix: resolve memory leak in video service
docs: update API documentation
style: format code with black
refactor: simplify video processing logic
test: add unit tests for video service
chore: update dependencies
```

## 🧪 Testing

### Backend Tests

```bash
cd backend

# Chạy tất cả tests
pytest

# Chạy tests với coverage
pytest --cov=app --cov-report=html

# Chạy tests cụ thể
pytest tests/test_video_service.py

# Chạy tests với verbose output
pytest -v
```

### Frontend Tests

```bash
cd frontend

# Chạy tests
npm test

# Chạy tests với coverage
npm run test:coverage

# Chạy tests trong watch mode
npm run test:watch
```

### Test Coverage

- **Backend**: Tối thiểu 80% coverage
- **Frontend**: Tối thiểu 70% coverage
- **Critical paths**: 100% coverage

## 📚 Documentation

### Code Documentation

- **Docstrings** cho tất cả functions và classes
- **Type hints** cho parameters và return values
- **Comments** cho logic phức tạp
- **README** files cho mỗi module

### API Documentation

- **OpenAPI/Swagger** specs
- **Examples** cho mỗi endpoint
- **Error codes** và responses
- **Authentication** requirements

### User Documentation

- **Setup guides** chi tiết
- **Usage examples**
- **Troubleshooting** guides
- **FAQ** section

## 🌍 Internationalization

### Adding New Languages

1. Tạo file translation mới trong `frontend/src/locales/`
2. Cập nhật `i18n.ts` configuration
3. Test với ngôn ngữ mới
4. Cập nhật documentation

### Translation Guidelines

- Sử dụng **meaningful keys** thay vì text
- **Context** cho translators
- **Pluralization** support
- **Date/time** formatting

## 🔒 Security

### Security Guidelines

- **Input validation** cho tất cả inputs
- **SQL injection** prevention
- **XSS** protection
- **CSRF** protection
- **Rate limiting**
- **Authentication** và authorization

### Reporting Security Issues

Nếu bạn phát hiện lỗ hổng bảo mật, vui lòng:

1. **KHÔNG** tạo public issue
2. Email trực tiếp đến: security@youtubeshortcreator.com
3. Mô tả chi tiết lỗ hổng
4. Cung cấp steps để reproduce

## 📞 Getting Help

### Communication Channels

- **GitHub Issues**: Bug reports và feature requests
- **GitHub Discussions**: Questions và general discussion
- **Discord**: Real-time chat (link in README)
- **Email**: support@youtubeshortcreator.com

### Code Review Process

1. **Automated checks** (CI/CD)
2. **Peer review** (ít nhất 1 reviewer)
3. **Maintainer approval**
4. **Merge** sau khi approved

## 🎉 Recognition

### Contributors

Tất cả contributors sẽ được:

- Liệt kê trong **CONTRIBUTORS.md**
- Mention trong **CHANGELOG.md**
- **Badge** trên GitHub profile
- **Special thanks** trong releases

### Hall of Fame

- **Top Contributors** được highlight
- **Long-term contributors** được ghi nhận
- **Special achievements** được celebrate

## 📋 Checklist for Contributors

### Before Contributing

- [ ] Đọc và hiểu Code of Conduct
- [ ] Setup development environment
- [ ] Chạy tests để đảm bảo mọi thứ hoạt động
- [ ] Tạo issue để thảo luận (nếu cần)

### During Development

- [ ] Follow coding standards
- [ ] Write tests cho code mới
- [ ] Update documentation
- [ ] Test thoroughly
- [ ] Commit messages theo convention

### Before Submitting

- [ ] Code đã được review
- [ ] Tests pass
- [ ] Documentation updated
- [ ] No conflicts với main branch
- [ ] Ready for review

---

**Cảm ơn bạn đã đóng góp cho YouTube Short Creator! 🎬✨**
