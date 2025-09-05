import axios from 'axios';

// Create axios instance
const api = axios.create({
  baseURL: process.env.REACT_APP_API_URL || 'http://localhost:8000/api/v1',
  timeout: 30000,
  headers: {
    'Content-Type': 'application/json',
  },
});

// Request interceptor
api.interceptors.request.use(
  (config) => {
    // Add auth token if available
    const token = localStorage.getItem('auth_token');
    if (token) {
      config.headers.Authorization = `Bearer ${token}`;
    }
    
    // Log request
    console.log(`API Request: ${config.method?.toUpperCase()} ${config.url}`);
    
    return config;
  },
  (error) => {
    console.error('API Request Error:', error);
    return Promise.reject(error);
  }
);

// Response interceptor
api.interceptors.response.use(
  (response) => {
    // Log response
    console.log(`API Response: ${response.status} ${response.config.url}`);
    return response;
  },
  (error) => {
    console.error('API Response Error:', error);
    
    // Handle common errors
    if (error.response?.status === 401) {
      // Unauthorized - redirect to login
      localStorage.removeItem('auth_token');
      window.location.href = '/login';
    } else if (error.response?.status === 403) {
      // Forbidden
      console.error('Access forbidden');
    } else if (error.response?.status >= 500) {
      // Server error
      console.error('Server error');
    }
    
    return Promise.reject(error);
  }
);

// API endpoints
export const videoAPI = {
  // Create new video
  createVideo: (youtubeUrl: string) =>
    api.post('/videos/', { youtube_url: youtubeUrl }),
  
  // Get video by ID
  getVideo: (videoId: number) =>
    api.get(`/videos/${videoId}`),
  
  // List videos
  listVideos: (params?: { skip?: number; limit?: number }) =>
    api.get('/videos/', { params }),
  
  // Update video
  updateVideo: (videoId: number, data: any) =>
    api.put(`/videos/${videoId}`, data),
  
  // Delete video
  deleteVideo: (videoId: number) =>
    api.delete(`/videos/${videoId}`),
};

export const processingAPI = {
  // Create processing job
  createJob: (videoId: number, jobType: string, inputData?: any) =>
    api.post('/processing/', {
      video_id: videoId,
      job_type: jobType,
      input_data: inputData,
    }),
  
  // Get job status
  getJob: (jobId: number) =>
    api.get(`/processing/${jobId}`),
  
  // List jobs
  listJobs: (params?: { video_id?: number; status?: string; skip?: number; limit?: number }) =>
    api.get('/processing/', { params }),
  
  // Update job status
  updateJobStatus: (jobId: number, status: string, progress?: number, errorMessage?: string) =>
    api.put(`/processing/${jobId}/status`, {
      status,
      progress,
      error_message: errorMessage,
    }),
  
  // Delete job
  deleteJob: (jobId: number) =>
    api.delete(`/processing/${jobId}`),
};

export const shortsAPI = {
  // List short videos
  listShorts: (params?: { video_id?: number; skip?: number; limit?: number }) =>
    api.get('/shorts/', { params }),
  
  // Get short video
  getShort: (shortId: number) =>
    api.get(`/shorts/${shortId}`),
  
  // Preview short video
  previewShort: (shortId: number) =>
    api.get(`/shorts/${shortId}/preview`, { responseType: 'blob' }),
  
  // Download short video
  downloadShort: (shortId: number) =>
    api.get(`/shorts/${shortId}/download`, { responseType: 'blob' }),
  
  // Get short metadata
  getShortMetadata: (shortId: number) =>
    api.get(`/shorts/${shortId}/metadata`),
  
  // Regenerate metadata
  regenerateMetadata: (shortId: number) =>
    api.post(`/shorts/${shortId}/regenerate`),
  
  // Delete short video
  deleteShort: (shortId: number) =>
    api.delete(`/shorts/${shortId}`),
};

// Utility functions
export const downloadFile = (blob: Blob, filename: string) => {
  const url = window.URL.createObjectURL(blob);
  const link = document.createElement('a');
  link.href = url;
  link.download = filename;
  document.body.appendChild(link);
  link.click();
  document.body.removeChild(link);
  window.URL.revokeObjectURL(url);
};

export const formatFileSize = (bytes: number): string => {
  if (bytes === 0) return '0 Bytes';
  
  const k = 1024;
  const sizes = ['Bytes', 'KB', 'MB', 'GB'];
  const i = Math.floor(Math.log(bytes) / Math.log(k));
  
  return parseFloat((bytes / Math.pow(k, i)).toFixed(2)) + ' ' + sizes[i];
};

export const formatDuration = (seconds: number): string => {
  const hours = Math.floor(seconds / 3600);
  const minutes = Math.floor((seconds % 3600) / 60);
  const secs = Math.floor(seconds % 60);
  
  if (hours > 0) {
    return `${hours}:${minutes.toString().padStart(2, '0')}:${secs.toString().padStart(2, '0')}`;
  } else {
    return `${minutes}:${secs.toString().padStart(2, '0')}`;
  }
};

export default api;




