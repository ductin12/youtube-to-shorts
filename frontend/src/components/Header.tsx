import React from 'react';
import {
  AppBar,
  Toolbar,
  Typography,
  Button,
  Box,
  IconButton,
  useTheme,
  useMediaQuery,
} from '@mui/material';
import { PlayArrow, Menu as MenuIcon } from '@mui/icons-material';
import { useNavigate, useLocation } from 'react-router-dom';

const Header: React.FC = () => {
  const theme = useTheme();
  const isMobile = useMediaQuery(theme.breakpoints.down('md'));
  const navigate = useNavigate();
  const location = useLocation();

  const isActive = (path: string) => location.pathname === path;

  return (
    <AppBar 
      position="fixed" 
      sx={{ 
        backgroundColor: 'rgba(10, 10, 10, 0.95)',
        backdropFilter: 'blur(10px)',
        borderBottom: '1px solid rgba(255, 255, 255, 0.1)',
        boxShadow: '0 4px 20px rgba(0, 0, 0, 0.3)',
      }}
    >
      <Toolbar>
        {/* Logo */}
        <Box 
          sx={{ 
            display: 'flex', 
            alignItems: 'center', 
            cursor: 'pointer',
            mr: 4 
          }}
          onClick={() => navigate('/')}
        >
          <PlayArrow 
            sx={{ 
              fontSize: 32, 
              color: 'primary.main',
              mr: 1 
            }} 
          />
          <Typography 
            variant="h5" 
            component="div" 
            sx={{ 
              fontWeight: 700,
              background: 'linear-gradient(45deg, #1976d2, #42a5f5)',
              backgroundClip: 'text',
              WebkitBackgroundClip: 'text',
              WebkitTextFillColor: 'transparent',
            }}
          >
            ShortCreator.AI
          </Typography>
        </Box>

        {/* Navigation */}
        {!isMobile && (
          <Box sx={{ display: 'flex', gap: 2, flexGrow: 1 }}>
            <Button
              color="inherit"
              onClick={() => navigate('/')}
              sx={{
                color: isActive('/') ? 'primary.main' : 'text.primary',
                fontWeight: isActive('/') ? 600 : 400,
                '&:hover': {
                  backgroundColor: 'rgba(255, 255, 255, 0.05)',
                },
              }}
            >
              Trang chủ
            </Button>
            <Button
              color="inherit"
              onClick={() => navigate('/process')}
              sx={{
                color: isActive('/process') ? 'primary.main' : 'text.primary',
                fontWeight: isActive('/process') ? 600 : 400,
                '&:hover': {
                  backgroundColor: 'rgba(255, 255, 255, 0.05)',
                },
              }}
            >
              Xử lý Video
            </Button>
            <Button
              color="inherit"
              onClick={() => navigate('/shorts')}
              sx={{
                color: isActive('/shorts') ? 'primary.main' : 'text.primary',
                fontWeight: isActive('/shorts') ? 600 : 400,
                '&:hover': {
                  backgroundColor: 'rgba(255, 255, 255, 0.05)',
                },
              }}
            >
              Shorts của tôi
            </Button>
          </Box>
        )}

        {/* Mobile menu button */}
        {isMobile && (
          <Box sx={{ flexGrow: 1, display: 'flex', justifyContent: 'flex-end' }}>
            <IconButton
              color="inherit"
              aria-label="menu"
              sx={{
                '&:hover': {
                  backgroundColor: 'rgba(255, 255, 255, 0.05)',
                },
              }}
            >
              <MenuIcon />
            </IconButton>
          </Box>
        )}

        {/* Action buttons */}
        {!isMobile && (
          <Box sx={{ display: 'flex', gap: 2 }}>
            <Button
              variant="outlined"
              color="inherit"
              sx={{
                borderColor: 'rgba(255, 255, 255, 0.3)',
                color: 'text.primary',
                '&:hover': {
                  borderColor: 'primary.main',
                  backgroundColor: 'rgba(25, 118, 210, 0.1)',
                },
              }}
            >
              Đăng nhập
            </Button>
            <Button
              variant="contained"
              sx={{
                background: 'linear-gradient(45deg, #1976d2, #42a5f5)',
                '&:hover': {
                  background: 'linear-gradient(45deg, #1565c0, #1976d2)',
                },
              }}
            >
              Bắt đầu
            </Button>
          </Box>
        )}
      </Toolbar>
    </AppBar>
  );
};

export default Header;




