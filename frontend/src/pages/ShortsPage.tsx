import React, { useState, useEffect } from 'react';
import {
  Box,
  Container,
  Typography,
  Grid,
  Card,
  CardContent,
  CardActions,
  Button,
  Chip,
  IconButton,
  Menu,
  MenuItem,
  Dialog,
  DialogTitle,
  DialogContent,
  DialogActions,
  TextField,
  useTheme,
  useMediaQuery,
} from '@mui/material';
import {
  MoreVert,
  Download,
  Preview,
  Edit,
  Delete,
  Share,
  Refresh,
  FilterList,
  Search,
} from '@mui/icons-material';
import { motion, AnimatePresence } from 'framer-motion';
import toast from 'react-hot-toast';

interface ShortVideo {
  id: string;
  title: string;
  description: string;
  duration: string;
  hashtags: string[];
  thumbnail: string;
  videoPath: string;
  seoScore: number;
  engagementScore: number;
  createdAt: string;
  originalVideoTitle: string;
  isProcessed: boolean;
}

const ShortsPage: React.FC = () => {
  const theme = useTheme();
  const isMobile = useMediaQuery(theme.breakpoints.down('md'));
  
  const [shorts, setShorts] = useState<ShortVideo[]>([]);
  const [filteredShorts, setFilteredShorts] = useState<ShortVideo[]>([]);
  const [searchTerm, setSearchTerm] = useState('');
  const [selectedShort, setSelectedShort] = useState<ShortVideo | null>(null);
  const [anchorEl, setAnchorEl] = useState<null | HTMLElement>(null);
  const [editDialogOpen, setEditDialogOpen] = useState(false);
  const [deleteDialogOpen, setDeleteDialogOpen] = useState(false);
  const [editingShort, setEditingShort] = useState<ShortVideo | null>(null);
  const [editForm, setEditForm] = useState({
    title: '',
    description: '',
    hashtags: '',
  });

  // Mock data
  useEffect(() => {
    const mockShorts: ShortVideo[] = [
      {
        id: '1',
        title: 'Mind-Blowing Space Discoveries of 2024! #Cosmos Shorts',
        description: 'A quick dive into the most fascinating space discoveries. Subscribe for more!',
        duration: '0:45',
        hashtags: ['#FuturisticTech', '#SpaceExploration', '#STEM', '#Innovation', '#Trends'],
        thumbnail: '/api/placeholder/720/1280',
        videoPath: '/api/video/1',
        seoScore: 8.5,
        engagementScore: 7.2,
        createdAt: '2024-01-15T10:30:00Z',
        originalVideoTitle: 'Amazing Space Facts and Discoveries',
        isProcessed: true,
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
        engagementScore: 8.3,
        createdAt: '2024-01-14T15:45:00Z',
        originalVideoTitle: 'Future Technology Trends 2024',
        isProcessed: true,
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
        engagementScore: 6.9,
        createdAt: '2024-01-13T09:20:00Z',
        originalVideoTitle: 'Fascinating Science Facts',
        isProcessed: true,
      },
      {
        id: '4',
        title: 'Revolutionary AI Breakthroughs in 2024',
        description: 'The most exciting AI developments that are changing the world right now.',
        duration: '0:41',
        hashtags: ['#AI', '#MachineLearning', '#Technology', '#Innovation', '#Future'],
        thumbnail: '/api/placeholder/720/1280',
        videoPath: '/api/video/4',
        seoScore: 8.9,
        engagementScore: 7.8,
        createdAt: '2024-01-12T14:15:00Z',
        originalVideoTitle: 'AI Revolution 2024',
        isProcessed: false,
      },
    ];
    
    setShorts(mockShorts);
    setFilteredShorts(mockShorts);
  }, []);

  // Filter shorts based on search term
  useEffect(() => {
    const filtered = shorts.filter(short =>
      short.title.toLowerCase().includes(searchTerm.toLowerCase()) ||
      short.description.toLowerCase().includes(searchTerm.toLowerCase()) ||
      short.hashtags.some(tag => tag.toLowerCase().includes(searchTerm.toLowerCase()))
    );
    setFilteredShorts(filtered);
  }, [searchTerm, shorts]);

  const handleMenuOpen = (event: React.MouseEvent<HTMLElement>, short: ShortVideo) => {
    setAnchorEl(event.currentTarget);
    setSelectedShort(short);
  };

  const handleMenuClose = () => {
    setAnchorEl(null);
    setSelectedShort(null);
  };

  const handleEdit = () => {
    if (selectedShort) {
      setEditingShort(selectedShort);
      setEditForm({
        title: selectedShort.title,
        description: selectedShort.description,
        hashtags: selectedShort.hashtags.join(', '),
      });
      setEditDialogOpen(true);
    }
    handleMenuClose();
  };

  const handleDelete = () => {
    setDeleteDialogOpen(true);
    handleMenuClose();
  };

  const handleDownload = (short: ShortVideo) => {
    toast.success(`Đang tải xuống: ${short.title}`);
  };

  const handlePreview = (short: ShortVideo) => {
    toast.success(`Đang mở video: ${short.title}`);
  };

  const handleShare = (short: ShortVideo) => {
    toast.success(`Chia sẻ: ${short.title}`);
  };

  const handleRegenerate = (short: ShortVideo) => {
    toast.success(`Đang tạo lại metadata cho: ${short.title}`);
  };

  const handleEditSave = () => {
    if (editingShort) {
      const updatedShorts = shorts.map(short =>
        short.id === editingShort.id
          ? {
              ...short,
              title: editForm.title,
              description: editForm.description,
              hashtags: editForm.hashtags.split(',').map(tag => tag.trim()).filter(tag => tag),
            }
          : short
      );
      setShorts(updatedShorts);
      toast.success('Cập nhật thành công!');
    }
    setEditDialogOpen(false);
    setEditingShort(null);
  };

  const handleDeleteConfirm = () => {
    if (selectedShort) {
      const updatedShorts = shorts.filter(short => short.id !== selectedShort.id);
      setShorts(updatedShorts);
      toast.success('Đã xóa video short!');
    }
    setDeleteDialogOpen(false);
    setSelectedShort(null);
  };

  const formatDate = (dateString: string) => {
    return new Date(dateString).toLocaleDateString('vi-VN', {
      year: 'numeric',
      month: 'short',
      day: 'numeric',
      hour: '2-digit',
      minute: '2-digit',
    });
  };

  return (
    <Container maxWidth="lg" sx={{ py: 4 }}>
      {/* Header */}
      <Box sx={{ mb: 4 }}>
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
          Shorts của tôi
        </Typography>
        <Typography variant="h6" color="text.secondary" sx={{ mb: 3 }}>
          Quản lý và tải xuống các YouTube Shorts đã tạo
        </Typography>

        {/* Search and Filter */}
        <Box sx={{ display: 'flex', gap: 2, alignItems: 'center', flexWrap: 'wrap' }}>
          <TextField
            placeholder="Tìm kiếm shorts..."
            value={searchTerm}
            onChange={(e) => setSearchTerm(e.target.value)}
            InputProps={{
              startAdornment: <Search sx={{ mr: 1, color: 'text.secondary' }} />,
            }}
            sx={{
              flex: 1,
              minWidth: 300,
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
            variant="outlined"
            startIcon={<FilterList />}
            sx={{
              borderColor: 'rgba(255, 255, 255, 0.3)',
              color: 'text.primary',
              '&:hover': {
                borderColor: 'primary.main',
                backgroundColor: 'rgba(25, 118, 210, 0.1)',
              },
            }}
          >
            Bộ lọc
          </Button>
          
          <Button
            variant="outlined"
            startIcon={<Refresh />}
            onClick={() => window.location.reload()}
            sx={{
              borderColor: 'rgba(255, 255, 255, 0.3)',
              color: 'text.primary',
              '&:hover': {
                borderColor: 'primary.main',
                backgroundColor: 'rgba(25, 118, 210, 0.1)',
              },
            }}
          >
            Làm mới
          </Button>
        </Box>
      </Box>

      {/* Stats */}
      <Grid container spacing={3} sx={{ mb: 4 }}>
        <Grid item xs={12} sm={6} md={3}>
          <Card
            sx={{
              background: 'rgba(255, 255, 255, 0.02)',
              border: '1px solid rgba(255, 255, 255, 0.1)',
            }}
          >
            <CardContent sx={{ textAlign: 'center' }}>
              <Typography variant="h4" sx={{ fontWeight: 700, color: 'primary.main' }}>
                {shorts.length}
              </Typography>
              <Typography variant="body2" color="text.secondary">
                Tổng số Shorts
              </Typography>
            </CardContent>
          </Card>
        </Grid>
        
        <Grid item xs={12} sm={6} md={3}>
          <Card
            sx={{
              background: 'rgba(255, 255, 255, 0.02)',
              border: '1px solid rgba(255, 255, 255, 0.1)',
            }}
          >
            <CardContent sx={{ textAlign: 'center' }}>
              <Typography variant="h4" sx={{ fontWeight: 700, color: 'success.main' }}>
                {shorts.filter(s => s.isProcessed).length}
              </Typography>
              <Typography variant="body2" color="text.secondary">
                Đã xử lý
              </Typography>
            </CardContent>
          </Card>
        </Grid>
        
        <Grid item xs={12} sm={6} md={3}>
          <Card
            sx={{
              background: 'rgba(255, 255, 255, 0.02)',
              border: '1px solid rgba(255, 255, 255, 0.1)',
            }}
          >
            <CardContent sx={{ textAlign: 'center' }}>
              <Typography variant="h4" sx={{ fontWeight: 700, color: 'warning.main' }}>
                {shorts.filter(s => !s.isProcessed).length}
              </Typography>
              <Typography variant="body2" color="text.secondary">
                Đang xử lý
              </Typography>
            </CardContent>
          </Card>
        </Grid>
        
        <Grid item xs={12} sm={6} md={3}>
          <Card
            sx={{
              background: 'rgba(255, 255, 255, 0.02)',
              border: '1px solid rgba(255, 255, 255, 0.1)',
            }}
          >
            <CardContent sx={{ textAlign: 'center' }}>
              <Typography variant="h4" sx={{ fontWeight: 700, color: 'info.main' }}>
                {(shorts.reduce((acc, short) => acc + short.seoScore, 0) / shorts.length).toFixed(1)}
              </Typography>
              <Typography variant="body2" color="text.secondary">
                Điểm SEO TB
              </Typography>
            </CardContent>
          </Card>
        </Grid>
      </Grid>

      {/* Shorts Grid */}
      <Grid container spacing={3}>
        <AnimatePresence>
          {filteredShorts.map((short, index) => (
            <Grid item xs={12} sm={6} md={4} key={short.id}>
              <motion.div
                initial={{ opacity: 0, y: 20 }}
                animate={{ opacity: 1, y: 0 }}
                exit={{ opacity: 0, y: -20 }}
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
                  {/* Thumbnail */}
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
                    <Box
                      sx={{
                        position: 'absolute',
                        top: 12,
                        left: 12,
                        display: 'flex',
                        gap: 1,
                      }}
                    >
                      <Chip
                        label={short.duration}
                        size="small"
                        sx={{
                          backgroundColor: 'rgba(0, 0, 0, 0.7)',
                          color: 'white',
                        }}
                      />
                      {!short.isProcessed && (
                        <Chip
                          label="Đang xử lý"
                          size="small"
                          sx={{
                            backgroundColor: 'rgba(255, 152, 0, 0.8)',
                            color: 'white',
                          }}
                        />
                      )}
                    </Box>
                    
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
                      <IconButton
                        size="small"
                        onClick={(e) => handleMenuOpen(e, short)}
                        sx={{
                          backgroundColor: 'rgba(0, 0, 0, 0.7)',
                          color: 'white',
                          '&:hover': {
                            backgroundColor: 'rgba(0, 0, 0, 0.8)',
                          },
                        }}
                      >
                        <MoreVert />
                      </IconButton>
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
                    
                    <Typography
                      variant="caption"
                      color="text.secondary"
                      sx={{ display: 'block', mb: 2 }}
                    >
                      Tạo lúc: {formatDate(short.createdAt)}
                    </Typography>
                  </CardContent>
                  
                  <CardActions sx={{ p: 2, pt: 0 }}>
                    <Button
                      variant="outlined"
                      size="small"
                      startIcon={<Preview />}
                      onClick={() => handlePreview(short)}
                      disabled={!short.isProcessed}
                      sx={{
                        flex: 1,
                        borderColor: 'rgba(255, 255, 255, 0.3)',
                        color: 'text.primary',
                        '&:hover': {
                          borderColor: 'primary.main',
                          backgroundColor: 'rgba(25, 118, 210, 0.1)',
                        },
                        '&:disabled': {
                          borderColor: 'rgba(255, 255, 255, 0.1)',
                          color: 'rgba(255, 255, 255, 0.3)',
                        },
                      }}
                    >
                      Xem trước
                    </Button>
                    
                    <Button
                      variant="contained"
                      size="small"
                      startIcon={<Download />}
                      onClick={() => handleDownload(short)}
                      disabled={!short.isProcessed}
                      sx={{
                        flex: 1,
                        background: 'linear-gradient(45deg, #1976d2, #42a5f5)',
                        '&:hover': {
                          background: 'linear-gradient(45deg, #1565c0, #1976d2)',
                        },
                        '&:disabled': {
                          background: 'rgba(255, 255, 255, 0.1)',
                          color: 'rgba(255, 255, 255, 0.3)',
                        },
                      }}
                    >
                      Tải xuống
                    </Button>
                  </CardActions>
                </Card>
              </motion.div>
            </Grid>
          ))}
        </AnimatePresence>
      </Grid>

      {/* Empty State */}
      {filteredShorts.length === 0 && (
        <Box sx={{ textAlign: 'center', py: 8 }}>
          <Typography variant="h5" color="text.secondary" sx={{ mb: 2 }}>
            Không tìm thấy shorts nào
          </Typography>
          <Typography variant="body1" color="text.secondary">
            {searchTerm ? 'Thử thay đổi từ khóa tìm kiếm' : 'Bắt đầu tạo shorts đầu tiên của bạn'}
          </Typography>
        </Box>
      )}

      {/* Context Menu */}
      <Menu
        anchorEl={anchorEl}
        open={Boolean(anchorEl)}
        onClose={handleMenuClose}
        PaperProps={{
          sx: {
            backgroundColor: 'background.paper',
            border: '1px solid rgba(255, 255, 255, 0.1)',
          },
        }}
      >
        <MenuItem onClick={handleEdit}>
          <Edit sx={{ mr: 1 }} />
          Chỉnh sửa
        </MenuItem>
        <MenuItem onClick={() => selectedShort && handleRegenerate(selectedShort)}>
          <Refresh sx={{ mr: 1 }} />
          Tạo lại metadata
        </MenuItem>
        <MenuItem onClick={() => selectedShort && handleShare(selectedShort)}>
          <Share sx={{ mr: 1 }} />
          Chia sẻ
        </MenuItem>
        <MenuItem onClick={handleDelete} sx={{ color: 'error.main' }}>
          <Delete sx={{ mr: 1 }} />
          Xóa
        </MenuItem>
      </Menu>

      {/* Edit Dialog */}
      <Dialog
        open={editDialogOpen}
        onClose={() => setEditDialogOpen(false)}
        maxWidth="md"
        fullWidth
        PaperProps={{
          sx: {
            backgroundColor: 'background.paper',
            border: '1px solid rgba(255, 255, 255, 0.1)',
          },
        }}
      >
        <DialogTitle>Chỉnh sửa Short Video</DialogTitle>
        <DialogContent>
          <TextField
            fullWidth
            label="Tiêu đề"
            value={editForm.title}
            onChange={(e) => setEditForm({ ...editForm, title: e.target.value })}
            sx={{ mb: 2, mt: 1 }}
          />
          <TextField
            fullWidth
            label="Mô tả"
            multiline
            rows={3}
            value={editForm.description}
            onChange={(e) => setEditForm({ ...editForm, description: e.target.value })}
            sx={{ mb: 2 }}
          />
          <TextField
            fullWidth
            label="Hashtags (phân cách bằng dấu phẩy)"
            value={editForm.hashtags}
            onChange={(e) => setEditForm({ ...editForm, hashtags: e.target.value })}
            placeholder="#hashtag1, #hashtag2, #hashtag3"
          />
        </DialogContent>
        <DialogActions>
          <Button onClick={() => setEditDialogOpen(false)}>
            Hủy
          </Button>
          <Button onClick={handleEditSave} variant="contained">
            Lưu
          </Button>
        </DialogActions>
      </Dialog>

      {/* Delete Confirmation Dialog */}
      <Dialog
        open={deleteDialogOpen}
        onClose={() => setDeleteDialogOpen(false)}
        PaperProps={{
          sx: {
            backgroundColor: 'background.paper',
            border: '1px solid rgba(255, 255, 255, 0.1)',
          },
        }}
      >
        <DialogTitle>Xác nhận xóa</DialogTitle>
        <DialogContent>
          <Typography>
            Bạn có chắc chắn muốn xóa short video này không? Hành động này không thể hoàn tác.
          </Typography>
        </DialogContent>
        <DialogActions>
          <Button onClick={() => setDeleteDialogOpen(false)}>
            Hủy
          </Button>
          <Button onClick={handleDeleteConfirm} color="error" variant="contained">
            Xóa
          </Button>
        </DialogActions>
      </Dialog>
    </Container>
  );
};

export default ShortsPage;




