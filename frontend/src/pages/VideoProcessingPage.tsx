import React, { useState } from 'react';
import {
  Box,
  Container,
  Typography,
  TextField,
  Button,
  Card,
  CardContent,
  LinearProgress,
  Alert,
  Grid,
  Chip,
  useTheme,
  useMediaQuery,
} from '@mui/material';
import {
  PlayArrow,
  CheckCircle,
  Error,
  Download,
  Preview,
  Share,
  AutoAwesome,
} from '@mui/icons-material';
import { motion, AnimatePresence } from 'framer-motion';
import toast from 'react-hot-toast';

interface ProcessingStep {
  id: string;
  title: string;
  status: 'pending' | 'processing' | 'completed' | 'error';
  description: string;
}

interface GeneratedShort {
  id: string;
  title: string;
  description: string;
  duration: string;
  hashtags: string[];
  thumbnail: string;
  videoPath: string;
  seoScore: number;
  engagementScore: number;
}

const VideoProcessingPage: React.FC = () => {
  const theme = useTheme();
  const isMobile = useMediaQuery(theme.breakpoints.down('md'));
  
  const [youtubeUrl, setYoutubeUrl] = useState('');
  const [isProcessing, setIsProcessing] = useState(false);
  const [currentStep, setCurrentStep] = useState(0);
  const [generatedShorts, setGeneratedShorts] = useState<GeneratedShort[]>([]);
  const [error, setError] = useState<string | null>(null);

  const processingSteps: ProcessingStep[] = [
    {
      id: 'transcript',
      title: 'Kiểm tra transcript...',
      status: 'pending',
      description: 'Đang tải và kiểm tra phụ đề tự động của video'
    },
    {
      id: 'download',
      title: 'Tải xuống SRT...',
      status: 'pending',
      description: 'Đang tải xuống file phụ đề từ YouTube'
    },
    {
      id: 'analysis',
      title: 'Phân tích nội dung với AI...',
      status: 'pending',
      description: 'AI đang phân tích và tìm ra những đoạn hấp dẫn nhất'
    },
    {
      id: 'cutting',
      title: 'Cắt video segments...',
      status: 'pending',
      description: 'Đang cắt video thành các đoạn ngắn tối ưu'
    }
  ];

  const handleProcessVideo = async () => {
    if (!youtubeUrl.trim()) {
      toast.error('Vui lòng nhập liên kết YouTube');
      return;
    }

    if (!isValidYouTubeUrl(youtubeUrl)) {
      toast.error('Vui lòng nhập liên kết YouTube hợp lệ');
      return;
    }

    setIsProcessing(true);
    setError(null);
    setCurrentStep(0);
    setGeneratedShorts([]);

    try {
      // Simulate processing steps
      for (let i = 0; i < processingSteps.length; i++) {
        setCurrentStep(i);
        await new Promise(resolve => setTimeout(resolve, 2000));
      }

      // Simulate generated shorts
      const mockShorts: GeneratedShort[] = [
        {
          id: '1',
          title: 'Mind-Blowing Space Discoveries of 2024! #Cosmos Shorts',
          description: 'A quick dive into the most fascinating space discoveries. Subscribe for more!',
          duration: '0:45',
          hashtags: ['#FuturisticTech', '#SpaceExploration', '#STEM', '#Innovation', '#Trends'],
          thumbnail: '/api/placeholder/720/1280',
          videoPath: '/api/video/1',
          seoScore: 8.5,
          engagementScore: 7.2
        },
        {
          id: '2',
          title: 'Amazing Tech Innovations That Will Change Everything!',
          description: 'Discover the latest technological breakthroughs that are reshaping our world.',
          duration: '0:52',
          hashtags: ['#TechInnovation', '#FutureTech', '#AI', '#Innovation', '#Technology'],
          thumbnail: '/api/placeholder/720/1280',
          videoPath: '/api/video/2',
          seoScore: 9.1,
          engagementScore: 8.3
        },
        {
          id: '3',
          title: 'Incredible Science Facts You Never Knew!',
          description: 'Mind-blowing scientific discoveries that will amaze you. Like and share!',
          duration: '0:38',
          hashtags: ['#Science', '#Facts', '#Education', '#STEM', '#Amazing'],
          thumbnail: '/api/placeholder/720/1280',
          videoPath: '/api/video/3',
          seoScore: 7.8,
          engagementScore: 6.9
        }
      ];

      setGeneratedShorts(mockShorts);
      toast.success('Tạo YouTube Shorts thành công!');
      
    } catch (err) {
      setError('Có lỗi xảy ra trong quá trình xử lý. Vui lòng thử lại.');
      toast.error('Có lỗi xảy ra trong quá trình xử lý');
    } finally {
      setIsProcessing(false);
    }
  };

  const isValidYouTubeUrl = (url: string): boolean => {
    const youtubeRegex = /^(https?:\/\/)?(www\.)?(youtube\.com\/(watch\?v=|embed\/)|youtu\.be\/)[\w-]+/;
    return youtubeRegex.test(url);
  };

  const handleDownload = (shortId: string) => {
    toast.success(`Đang tải xuống video ${shortId}`);
  };

  const handlePreview = (shortId: string) => {
    toast.success(`Đang mở video ${shortId}`);
  };

  return (
    <Container maxWidth="lg" sx={{ py: 4 }}>
      {/* Header */}
      <Box sx={{ textAlign: 'center', mb: 6 }}>
        <Typography
          variant="h2"
          sx={{
            fontWeight: 700,
            mb: 2,
            background: 'linear-gradient(45deg, #1976d2, #42a5f5)',
            backgroundClip: 'text',
            WebkitBackgroundClip: 'text',
            WebkitTextFillColor: 'transparent',
          }}
        >
          Tạo YouTube Shorts
        </Typography>
        <Typography
          variant="h6"
          color="text.secondary"
          sx={{ maxWidth: 600, mx: 'auto', lineHeight: 1.6 }}
        >
          Chuyển đổi video dài thành những đoạn ngắn hấp dẫn với sự hỗ trợ của AI
        </Typography>
      </Box>

      {/* Step 1: Input */}
      <motion.div
        initial={{ opacity: 0, y: 30 }}
        animate={{ opacity: 1, y: 0 }}
        transition={{ duration: 0.6 }}
      >
        <Card
          sx={{
            mb: 4,
            background: 'rgba(255, 255, 255, 0.02)',
            border: '1px solid rgba(255, 255, 255, 0.1)',
          }}
        >
          <CardContent sx={{ p: 4 }}>
            <Typography variant="h5" sx={{ mb: 3, fontWeight: 600 }}>
              Bước 1: Dán liên kết YouTube
            </Typography>
            
            <Box sx={{ display: 'flex', gap: 2, alignItems: 'flex-start' }}>
              <TextField
                fullWidth
                placeholder="https://www.youtube.com/watch?v=example-video-id"
                value={youtubeUrl}
                onChange={(e) => setYoutubeUrl(e.target.value)}
                disabled={isProcessing}
                sx={{
                  '& .MuiOutlinedInput-root': {
                    backgroundColor: 'rgba(255, 255, 255, 0.05)',
                    '& fieldset': {
                      borderColor: 'rgba(255, 255, 255, 0.2)',
                    },
                    '&:hover fieldset': {
                      borderColor: 'rgba(255, 255, 255, 0.3)',
                    },
                    '&.Mui-focused fieldset': {
                      borderColor: 'primary.main',
                    },
                  },
                }}
              />
              
              <Button
                variant="contained"
                size="large"
                startIcon={<AutoAwesome />}
                onClick={handleProcessVideo}
                disabled={isProcessing || !youtubeUrl.trim()}
                sx={{
                  background: 'linear-gradient(45deg, #1976d2, #42a5f5)',
                  px: 4,
                  py: 1.5,
                  minWidth: 160,
                  '&:hover': {
                    background: 'linear-gradient(45deg, #1565c0, #1976d2)',
                  },
                  '&:disabled': {
                    background: 'rgba(255, 255, 255, 0.1)',
                    color: 'rgba(255, 255, 255, 0.3)',
                  },
                }}
              >
                {isProcessing ? 'Đang xử lý...' : 'Phân tích Video'}
              </Button>
            </Box>
          </CardContent>
        </Card>
      </motion.div>

      {/* Step 2: Processing */}
      <AnimatePresence>
        {isProcessing && (
          <motion.div
            initial={{ opacity: 0, height: 0 }}
            animate={{ opacity: 1, height: 'auto' }}
            exit={{ opacity: 0, height: 0 }}
            transition={{ duration: 0.3 }}
          >
            <Card
              sx={{
                mb: 4,
                background: 'rgba(255, 255, 255, 0.02)',
                border: '1px solid rgba(255, 255, 255, 0.1)',
              }}
            >
              <CardContent sx={{ p: 4 }}>
                <Typography variant="h5" sx={{ mb: 3, fontWeight: 600 }}>
                  Bước 2: Đang phân tích và tạo...
                </Typography>
                
                <Box sx={{ mb: 3 }}>
                  <LinearProgress
                    variant="determinate"
                    value={(currentStep + 1) / processingSteps.length * 100}
                    sx={{
                      height: 8,
                      borderRadius: 4,
                      backgroundColor: 'rgba(255, 255, 255, 0.1)',
                      '& .MuiLinearProgress-bar': {
                        background: 'linear-gradient(45deg, #1976d2, #42a5f5)',
                      },
                    }}
                  />
                </Box>

                <Grid container spacing={2}>
                  {processingSteps.map((step, index) => (
                    <Grid item xs={12} sm={6} key={step.id}>
                      <Box
                        sx={{
                          display: 'flex',
                          alignItems: 'center',
                          p: 2,
                          borderRadius: 2,
                          backgroundColor: index <= currentStep ? 'rgba(25, 118, 210, 0.1)' : 'rgba(255, 255, 255, 0.02)',
                          border: index <= currentStep ? '1px solid rgba(25, 118, 210, 0.3)' : '1px solid rgba(255, 255, 255, 0.1)',
                        }}
                      >
                        <Box sx={{ mr: 2 }}>
                          {index < currentStep ? (
                            <CheckCircle sx={{ color: 'success.main' }} />
                          ) : index === currentStep ? (
                            <motion.div
                              animate={{ rotate: 360 }}
                              transition={{ duration: 1, repeat: Infinity, ease: 'linear' }}
                            >
                              <AutoAwesome sx={{ color: 'primary.main' }} />
                            </motion.div>
                          ) : (
                            <Box
                              sx={{
                                width: 24,
                                height: 24,
                                borderRadius: '50%',
                                border: '2px solid rgba(255, 255, 255, 0.3)',
                              }}
                            />
                          )}
                        </Box>
                        
                        <Box>
                          <Typography
                            variant="subtitle1"
                            sx={{
                              fontWeight: index <= currentStep ? 600 : 400,
                              color: index <= currentStep ? 'primary.main' : 'text.secondary',
                            }}
                          >
                            {step.title}
                          </Typography>
                          <Typography
                            variant="body2"
                            color="text.secondary"
                            sx={{ fontSize: '0.875rem' }}
                          >
                            {step.description}
                          </Typography>
                        </Box>
                      </Box>
                    </Grid>
                  ))}
                </Grid>
              </CardContent>
            </Card>
          </motion.div>
        )}
      </AnimatePresence>

      {/* Error Alert */}
      <AnimatePresence>
        {error && (
          <motion.div
            initial={{ opacity: 0, y: -20 }}
            animate={{ opacity: 1, y: 0 }}
            exit={{ opacity: 0, y: -20 }}
            transition={{ duration: 0.3 }}
          >
            <Alert
              severity="error"
              sx={{ mb: 4 }}
              onClose={() => setError(null)}
            >
              {error}
            </Alert>
          </motion.div>
        )}
      </AnimatePresence>

      {/* Step 3: Results */}
      <AnimatePresence>
        {generatedShorts.length > 0 && (
          <motion.div
            initial={{ opacity: 0, y: 30 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ duration: 0.6 }}
          >
            <Card
              sx={{
                background: 'rgba(255, 255, 255, 0.02)',
                border: '1px solid rgba(255, 255, 255, 0.1)',
              }}
            >
              <CardContent sx={{ p: 4 }}>
                <Typography variant="h5" sx={{ mb: 3, fontWeight: 600 }}>
                  Bước 3: Xem trước và tải xuống Shorts của bạn
                </Typography>
                
                <Grid container spacing={3}>
                  {generatedShorts.map((short, index) => (
                    <Grid item xs={12} md={6} key={short.id}>
                      <motion.div
                        initial={{ opacity: 0, y: 20 }}
                        animate={{ opacity: 1, y: 0 }}
                        transition={{ duration: 0.4, delay: index * 0.1 }}
                      >
                        <Card
                          sx={{
                            height: '100%',
                            background: 'rgba(255, 255, 255, 0.02)',
                            border: '1px solid rgba(255, 255, 255, 0.1)',
                            '&:hover': {
                              transform: 'translateY(-4px)',
                              boxShadow: '0 12px 40px rgba(0, 0, 0, 0.3)',
                            },
                            transition: 'all 0.3s ease-in-out',
                          }}
                        >
                          <Box
                            sx={{
                              position: 'relative',
                              aspectRatio: '9/16',
                              background: 'linear-gradient(45deg, #1a1a1a, #2a2a2a)',
                              display: 'flex',
                              alignItems: 'center',
                              justifyContent: 'center',
                            }}
                          >
                            <PlayArrow sx={{ fontSize: 60, color: 'primary.main' }} />
                            
                            <Chip
                              label={short.duration}
                              size="small"
                              sx={{
                                position: 'absolute',
                                top: 12,
                                left: 12,
                                backgroundColor: 'rgba(0, 0, 0, 0.7)',
                                color: 'white',
                              }}
                            />
                            
                            <Box
                              sx={{
                                position: 'absolute',
                                top: 12,
                                right: 12,
                                display: 'flex',
                                gap: 1,
                              }}
                            >
                              <Chip
                                label={`SEO: ${short.seoScore}`}
                                size="small"
                                sx={{
                                  backgroundColor: 'rgba(25, 118, 210, 0.8)',
                                  color: 'white',
                                  fontSize: '0.75rem',
                                }}
                              />
                            </Box>
                          </Box>
                          
                          <CardContent>
                            <Typography
                              variant="h6"
                              sx={{
                                mb: 1,
                                fontWeight: 600,
                                lineHeight: 1.3,
                                display: '-webkit-box',
                                WebkitLineClamp: 2,
                                WebkitBoxOrient: 'vertical',
                                overflow: 'hidden',
                              }}
                            >
                              {short.title}
                            </Typography>
                            
                            <Typography
                              variant="body2"
                              color="text.secondary"
                              sx={{
                                mb: 2,
                                display: '-webkit-box',
                                WebkitLineClamp: 2,
                                WebkitBoxOrient: 'vertical',
                                overflow: 'hidden',
                              }}
                            >
                              {short.description}
                            </Typography>
                            
                            <Box sx={{ mb: 2, display: 'flex', flexWrap: 'wrap', gap: 0.5 }}>
                              {short.hashtags.slice(0, 3).map((hashtag, idx) => (
                                <Chip
                                  key={idx}
                                  label={hashtag}
                                  size="small"
                                  sx={{
                                    backgroundColor: 'rgba(25, 118, 210, 0.1)',
                                    color: 'primary.main',
                                    fontSize: '0.75rem',
                                  }}
                                />
                              ))}
                              {short.hashtags.length > 3 && (
                                <Chip
                                  label={`+${short.hashtags.length - 3}`}
                                  size="small"
                                  sx={{
                                    backgroundColor: 'rgba(255, 255, 255, 0.1)',
                                    color: 'text.secondary',
                                    fontSize: '0.75rem',
                                  }}
                                />
                              )}
                            </Box>
                            
                            <Box sx={{ display: 'flex', gap: 1 }}>
                              <Button
                                variant="outlined"
                                size="small"
                                startIcon={<Preview />}
                                onClick={() => handlePreview(short.id)}
                                sx={{
                                  flex: 1,
                                  borderColor: 'rgba(255, 255, 255, 0.3)',
                                  color: 'text.primary',
                                  '&:hover': {
                                    borderColor: 'primary.main',
                                    backgroundColor: 'rgba(25, 118, 210, 0.1)',
                                  },
                                }}
                              >
                                Xem trước
                              </Button>
                              
                              <Button
                                variant="contained"
                                size="small"
                                startIcon={<Download />}
                                onClick={() => handleDownload(short.id)}
                                sx={{
                                  flex: 1,
                                  background: 'linear-gradient(45deg, #1976d2, #42a5f5)',
                                  '&:hover': {
                                    background: 'linear-gradient(45deg, #1565c0, #1976d2)',
                                  },
                                }}
                              >
                                Tải xuống
                              </Button>
                            </Box>
                          </CardContent>
                        </Card>
                      </motion.div>
                    </Grid>
                  ))}
                </Grid>
              </CardContent>
            </Card>
          </motion.div>
        )}
      </AnimatePresence>
    </Container>
  );
};

export default VideoProcessingPage;




