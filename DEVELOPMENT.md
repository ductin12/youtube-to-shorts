# Hướng dẫn Phát triển YouTube Short Creator

## Cấu trúc Dự án

```
youtube-short-creator/
├── backend/                 # Backend API (FastAPI)
│   ├── app/
│   │   ├── api/            # API endpoints
│   │   │   ├── endpoints/  # Individual endpoint modules
│   │   │   └── routes.py   # Main router
│   │   ├── core/           # Core configuration
│   │   │   ├── config.py   # Settings
│   │   │   ├── database.py # Database setup
│   │   │   └── logging_config.py # Logging setup
│   │   ├── models/         # SQLAlchemy models
│   │   ├── schemas/        # Pydantic schemas
│   │   ├── services/       # Business logic
│   │   └── utils/          # Utilities
│   ├── tests/              # Unit tests
│   ├── requirements.txt    # Python dependencies
│   └── Dockerfile         # Docker configuration
├── frontend/               # Frontend (React)
│   ├── src/
│   │   ├── components/     # React components
│   │   ├── pages/          # Page components
│   │   ├── services/       # API services
│   │   └── utils/          # Utilities
│   ├── package.json        # Node dependencies
│   └── Dockerfile         # Docker configuration
├── logs/                   # Application logs
├── temp/                   # Temporary files
├── docker-compose.yml      # Docker services
└── README.md              # Main documentation
```

## Setup Development Environment

### 1. Prerequisites
- Python 3.11+
- Node.js 18+
- PostgreSQL 13+
- FFmpeg
- Git

### 2. Clone Repository
```bash
git clone <repository-url>
cd youtube-short-creator
```

### 3. Backend Setup
```bash
cd backend

# Create virtual environment
python -m venv venv
source venv/bin/activate  # On Windows: venv\Scripts\activate

# Install dependencies
pip install -r requirements.txt

# Install development dependencies
pip install pytest pytest-asyncio black flake8 mypy

# Copy environment file
cp ../env.example .env

# Edit .env with your configuration
nano .env
```

### 4. Frontend Setup
```bash
cd frontend

# Install dependencies
npm install

# Install development dependencies
npm install --save-dev @types/react @types/react-dom eslint prettier

# Copy environment file
cp ../env.example .env.local

# Edit .env.local with your configuration
nano .env.local
```

### 5. Database Setup
```bash
# Start PostgreSQL
sudo systemctl start postgresql

# Create database
sudo -u postgres createdb youtube_short_creator

# Create user
sudo -u postgres createuser -P youtube_user

# Grant permissions
sudo -u postgres psql -c "GRANT ALL PRIVILEGES ON DATABASE youtube_short_creator TO youtube_user;"
```

## Development Workflow

### 1. Running Backend
```bash
cd backend
source venv/bin/activate
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

### 2. Running Frontend
```bash
cd frontend
npm start
```

### 3. Running with Docker
```bash
# Development with hot reload
docker-compose -f docker-compose.dev.yml up

# Production build
docker-compose up --build
```

## Code Standards

### 1. Python Code Style
```bash
# Format code
black app/

# Lint code
flake8 app/

# Type checking
mypy app/
```

### 2. JavaScript/TypeScript Code Style
```bash
# Format code
npm run format

# Lint code
npm run lint

# Type checking
npm run type-check
```

### 3. Git Workflow
```bash
# Create feature branch
git checkout -b feature/new-feature

# Make changes and commit
git add .
git commit -m "feat: add new feature"

# Push and create PR
git push origin feature/new-feature
```

## Testing

### 1. Backend Tests
```bash
cd backend

# Run all tests
pytest

# Run with coverage
pytest --cov=app

# Run specific test
pytest tests/test_api.py::test_create_video
```

### 2. Frontend Tests
```bash
cd frontend

# Run tests
npm test

# Run with coverage
npm run test:coverage
```

### 3. Integration Tests
```bash
# Run with Docker
docker-compose -f docker-compose.test.yml up --abort-on-container-exit
```

## API Development

### 1. Adding New Endpoint
```python
# app/api/endpoints/new_endpoint.py
from fastapi import APIRouter, Depends
from app.schemas.new_schema import NewSchema
from app.services.new_service import NewService

router = APIRouter()

@router.post("/", response_model=NewSchema)
async def create_new(data: NewSchema):
    service = NewService()
    return await service.create(data)
```

### 2. Adding New Service
```python
# app/services/new_service.py
from app.core.logging_config import get_logger

logger = get_logger(__name__)

class NewService:
    async def create(self, data):
        logger.info("Creating new item")
        # Implementation
        return result
```

### 3. Adding New Model
```python
# app/models/new_model.py
from sqlalchemy import Column, Integer, String
from app.core.database import Base

class NewModel(Base):
    __tablename__ = "new_table"
    
    id = Column(Integer, primary_key=True, index=True)
    name = Column(String(100), nullable=False)
```

## Frontend Development

### 1. Adding New Component
```typescript
// src/components/NewComponent.tsx
import React from 'react';
import { Box, Typography } from '@mui/material';

interface NewComponentProps {
  title: string;
}

const NewComponent: React.FC<NewComponentProps> = ({ title }) => {
  return (
    <Box>
      <Typography variant="h5">{title}</Typography>
    </Box>
  );
};

export default NewComponent;
```

### 2. Adding New Page
```typescript
// src/pages/NewPage.tsx
import React from 'react';
import { Container, Typography } from '@mui/material';

const NewPage: React.FC = () => {
  return (
    <Container>
      <Typography variant="h2">New Page</Typography>
    </Container>
  );
};

export default NewPage;
```

### 3. Adding New API Service
```typescript
// src/services/newApi.ts
import api from './api';

export const newAPI = {
  create: (data: any) => api.post('/new/', data),
  get: (id: number) => api.get(`/new/${id}`),
  list: (params?: any) => api.get('/new/', { params }),
  update: (id: number, data: any) => api.put(`/new/${id}`, data),
  delete: (id: number) => api.delete(`/new/${id}`),
};
```

## Debugging

### 1. Backend Debugging
```python
# Add breakpoints
import pdb; pdb.set_trace()

# Use logging
from app.core.logging_config import get_logger
logger = get_logger(__name__)
logger.debug("Debug message")
```

### 2. Frontend Debugging
```typescript
// Use console.log
console.log('Debug info:', data);

// Use React DevTools
// Install browser extension

// Use debugger
debugger;
```

### 3. Database Debugging
```bash
# Connect to database
psql -h localhost -U youtube_user -d youtube_short_creator

# View tables
\dt

# View data
SELECT * FROM videos LIMIT 10;
```

## Performance Optimization

### 1. Backend Optimization
```python
# Use async/await
async def process_video(video_id: int):
    result = await some_async_operation()
    return result

# Use connection pooling
from sqlalchemy.pool import QueuePool

# Cache frequently accessed data
from functools import lru_cache

@lru_cache(maxsize=128)
def get_cached_data(key: str):
    return expensive_operation(key)
```

### 2. Frontend Optimization
```typescript
// Use React.memo for expensive components
const ExpensiveComponent = React.memo(({ data }) => {
  return <div>{data}</div>;
});

// Use useMemo for expensive calculations
const expensiveValue = useMemo(() => {
  return expensiveCalculation(data);
}, [data]);

// Use useCallback for event handlers
const handleClick = useCallback(() => {
  doSomething();
}, [dependency]);
```

## Monitoring and Logging

### 1. Application Logs
```bash
# View logs
tail -f logs/app.log
tail -f logs/error.log

# Search logs
grep "ERROR" logs/*.log
grep "video_id:123" logs/*.log
```

### 2. Performance Monitoring
```python
# Add timing decorator
import time
from functools import wraps

def timing(func):
    @wraps(func)
    async def wrapper(*args, **kwargs):
        start = time.time()
        result = await func(*args, **kwargs)
        end = time.time()
        logger.info(f"{func.__name__} took {end - start:.2f} seconds")
        return result
    return wrapper
```

## Deployment

### 1. Local Testing
```bash
# Test with Docker
docker-compose up --build

# Test API
curl http://localhost:8000/health

# Test frontend
curl http://localhost:3000
```

### 2. Staging Deployment
```bash
# Deploy to staging
git checkout staging
git merge feature/new-feature
docker-compose -f docker-compose.staging.yml up -d
```

### 3. Production Deployment
```bash
# Deploy to production
git checkout main
git merge staging
docker-compose -f docker-compose.prod.yml up -d
```

## Troubleshooting

### 1. Common Issues

#### Database Connection Error
```bash
# Check PostgreSQL status
sudo systemctl status postgresql

# Check connection
psql -h localhost -U youtube_user -d youtube_short_creator
```

#### FFmpeg Not Found
```bash
# Check FFmpeg installation
ffmpeg -version

# Install if missing
sudo apt install ffmpeg
```

#### Port Already in Use
```bash
# Find process using port
lsof -i :8000
lsof -i :3000

# Kill process
kill -9 <PID>
```

### 2. Debug Mode
```bash
# Backend debug mode
export DEBUG=True
uvicorn app.main:app --reload --log-level debug

# Frontend debug mode
export REACT_APP_DEBUG=true
npm start
```

## Contributing

### 1. Code Review Process
1. Create feature branch
2. Make changes with tests
3. Run all tests and linting
4. Create pull request
5. Address review comments
6. Merge after approval

### 2. Commit Message Format
```
type(scope): description

feat(api): add video processing endpoint
fix(ui): resolve button alignment issue
docs(readme): update installation instructions
```

### 3. Pull Request Template
```markdown
## Description
Brief description of changes

## Type of Change
- [ ] Bug fix
- [ ] New feature
- [ ] Breaking change
- [ ] Documentation update

## Testing
- [ ] Unit tests pass
- [ ] Integration tests pass
- [ ] Manual testing completed

## Checklist
- [ ] Code follows style guidelines
- [ ] Self-review completed
- [ ] Documentation updated
```




