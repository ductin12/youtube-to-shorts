# API Documentation - YouTube Short Creator

## Base URL
```
http://localhost:8000/api/v1
```

## Authentication
Hiện tại API không yêu cầu authentication. Trong tương lai sẽ implement JWT tokens.

## Response Format
Tất cả responses đều trả về JSON format:

### Success Response
```json
{
  "data": {...},
  "message": "Success message",
  "status": "success"
}
```

### Error Response
```json
{
  "detail": "Error message",
  "status_code": 400
}
```

## Endpoints

### Videos

#### Create Video
Tạo video mới từ YouTube URL.

**POST** `/videos/`

**Request Body:**
```json
{
  "youtube_url": "https://www.youtube.com/watch?v=example"
}
```

**Response:**
```json
{
  "id": 1,
  "youtube_id": "example",
  "title": "Video Title",
  "description": "Video description",
  "duration": 300.5,
  "thumbnail_url": "https://...",
  "channel_name": "Channel Name",
  "channel_id": "UC...",
  "view_count": 1000,
  "like_count": 100,
  "published_at": "2024-01-01T00:00:00Z",
  "has_transcript": true,
  "transcript_path": "/path/to/transcript.vtt",
  "processing_status": "pending",
  "created_at": "2024-01-01T00:00:00Z",
  "updated_at": "2024-01-01T00:00:00Z"
}
```

#### Get Video
Lấy thông tin video theo ID.

**GET** `/videos/{video_id}`

**Response:**
```json
{
  "id": 1,
  "youtube_id": "example",
  "title": "Video Title",
  ...
}
```

#### List Videos
Lấy danh sách video.

**GET** `/videos/`

**Query Parameters:**
- `skip` (int): Số lượng bản ghi bỏ qua (default: 0)
- `limit` (int): Số lượng bản ghi trả về (default: 100)

**Response:**
```json
[
  {
    "id": 1,
    "youtube_id": "example",
    "title": "Video Title",
    ...
  }
]
```

#### Update Video
Cập nhật thông tin video.

**PUT** `/videos/{video_id}`

**Request Body:**
```json
{
  "title": "New Title",
  "description": "New Description",
  "processing_status": "completed"
}
```

#### Delete Video
Xóa video.

**DELETE** `/videos/{video_id}`

**Response:**
```json
{
  "message": "Video deleted successfully"
}
```

### Processing Jobs

#### Create Processing Job
Tạo job xử lý mới.

**POST** `/processing/`

**Request Body:**
```json
{
  "video_id": 1,
  "job_type": "transcript",
  "input_data": {
    "youtube_url": "https://www.youtube.com/watch?v=example"
  }
}
```

**Response:**
```json
{
  "id": 1,
  "video_id": 1,
  "job_type": "transcript",
  "status": "pending",
  "progress": 0,
  "input_data": {...},
  "output_data": null,
  "error_message": null,
  "started_at": null,
  "completed_at": null,
  "processing_time": null,
  "created_at": "2024-01-01T00:00:00Z",
  "updated_at": "2024-01-01T00:00:00Z"
}
```

#### Get Processing Job
Lấy thông tin job xử lý.

**GET** `/processing/{job_id}`

#### List Processing Jobs
Lấy danh sách job xử lý.

**GET** `/processing/`

**Query Parameters:**
- `video_id` (int): Filter theo video ID
- `status` (string): Filter theo status
- `skip` (int): Số lượng bản ghi bỏ qua
- `limit` (int): Số lượng bản ghi trả về

#### Update Job Status
Cập nhật trạng thái job.

**PUT** `/processing/{job_id}/status`

**Request Body:**
```json
{
  "status": "running",
  "progress": 50,
  "error_message": null
}
```

#### Delete Processing Job
Xóa job xử lý.

**DELETE** `/processing/{job_id}`

### Short Videos

#### List Short Videos
Lấy danh sách short videos.

**GET** `/shorts/`

**Query Parameters:**
- `video_id` (int): Filter theo video gốc
- `skip` (int): Số lượng bản ghi bỏ qua
- `limit` (int): Số lượng bản ghi trả về

**Response:**
```json
[
  {
    "id": 1,
    "original_video_id": 1,
    "title": "Short Video Title",
    "description": "Short description",
    "hashtags": ["#hashtag1", "#hashtag2"],
    "duration": 45.5,
    "start_time": 120.0,
    "end_time": 165.5,
    "video_path": "/path/to/video.mp4",
    "thumbnail_path": "/path/to/thumbnail.jpg",
    "seo_score": 8.5,
    "engagement_score": 7.2,
    "keywords": ["keyword1", "keyword2"],
    "is_processed": true,
    "is_downloaded": false,
    "created_at": "2024-01-01T00:00:00Z",
    "updated_at": "2024-01-01T00:00:00Z"
  }
]
```

#### Get Short Video
Lấy thông tin short video.

**GET** `/shorts/{short_id}`

#### Preview Short Video
Xem trước short video.

**GET** `/shorts/{short_id}/preview`

**Response:** Video file (MP4)

#### Download Short Video
Tải xuống short video.

**GET** `/shorts/{short_id}/download`

**Response:** Video file (MP4)

#### Get Short Metadata
Lấy metadata của short video.

**GET** `/shorts/{short_id}/metadata`

**Response:**
```json
{
  "title": "Short Video Title",
  "description": "Short description",
  "hashtags": ["#hashtag1", "#hashtag2"],
  "keywords": ["keyword1", "keyword2"],
  "seo_score": 8.5,
  "engagement_score": 7.2,
  "duration": 45.5,
  "start_time": 120.0,
  "end_time": 165.5
}
```

#### Regenerate Metadata
Tạo lại metadata cho short video.

**POST** `/shorts/{short_id}/regenerate`

**Response:**
```json
{
  "message": "Metadata regeneration started"
}
```

#### Delete Short Video
Xóa short video.

**DELETE** `/shorts/{short_id}`

**Response:**
```json
{
  "message": "Short video deleted successfully"
}
```

## Error Codes

| Code | Description |
|------|-------------|
| 400 | Bad Request - Dữ liệu đầu vào không hợp lệ |
| 404 | Not Found - Không tìm thấy resource |
| 422 | Unprocessable Entity - Dữ liệu không thể xử lý |
| 500 | Internal Server Error - Lỗi server |

## Rate Limiting

API có rate limiting:
- 100 requests/minute per IP
- 10 requests/second per IP

## WebSocket Events (Future)

### Real-time Processing Updates
```javascript
const ws = new WebSocket('ws://localhost:8000/ws/processing/{job_id}');

ws.onmessage = function(event) {
  const data = JSON.parse(event.data);
  console.log('Processing update:', data);
};
```

**Event Types:**
- `progress`: Cập nhật tiến độ
- `status_change`: Thay đổi trạng thái
- `error`: Lỗi xảy ra
- `completed`: Hoàn thành

## SDK Examples

### Python
```python
import requests

# Create video
response = requests.post('http://localhost:8000/api/v1/videos/', json={
    'youtube_url': 'https://www.youtube.com/watch?v=example'
})
video = response.json()

# Get processing status
response = requests.get(f'http://localhost:8000/api/v1/processing/{job_id}')
job = response.json()

# Download short video
response = requests.get(f'http://localhost:8000/api/v1/shorts/{short_id}/download')
with open('short.mp4', 'wb') as f:
    f.write(response.content)
```

### JavaScript
```javascript
// Create video
const response = await fetch('http://localhost:8000/api/v1/videos/', {
  method: 'POST',
  headers: {
    'Content-Type': 'application/json',
  },
  body: JSON.stringify({
    youtube_url: 'https://www.youtube.com/watch?v=example'
  })
});
const video = await response.json();

// Download short video
const downloadResponse = await fetch(`http://localhost:8000/api/v1/shorts/${shortId}/download`);
const blob = await downloadResponse.blob();
const url = window.URL.createObjectURL(blob);
const a = document.createElement('a');
a.href = url;
a.download = 'short.mp4';
a.click();
```

## Testing

### Test với curl
```bash
# Create video
curl -X POST "http://localhost:8000/api/v1/videos/" \
  -H "Content-Type: application/json" \
  -d '{"youtube_url": "https://www.youtube.com/watch?v=example"}'

# List videos
curl "http://localhost:8000/api/v1/videos/"

# Get video
curl "http://localhost:8000/api/v1/videos/1"
```

### Test với Postman
Import collection từ file `postman_collection.json` (sẽ tạo sau).

## Changelog

### v1.0.0
- Initial API release
- Basic CRUD operations for videos, processing jobs, and short videos
- File upload/download functionality
- Real-time processing updates

