import React from 'react';
import { Routes, Route } from 'react-router-dom';
import { Box } from '@mui/material';
import Header from './components/Header';
import HomePage from './pages/HomePage';
import VideoProcessingPage from './pages/VideoProcessingPage';
import ShortsPage from './pages/ShortsPage';
import './App.css';

function App() {
  return (
    <Box sx={{ minHeight: '100vh', backgroundColor: 'background.default' }}>
      <Header />
      <Routes>
        <Route path="/" element={<HomePage />} />
        <Route path="/process" element={<VideoProcessingPage />} />
        <Route path="/shorts" element={<ShortsPage />} />
      </Routes>
    </Box>
  );
}

export default App;




