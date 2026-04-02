// backend/src/routes/status.js
const express = require('express');
const router = express.Router();

// 定义 /api/status 路由
router.get('/', (req, res) => {
  res.json({
    message: 'RuChat Backend API',
    version: '1.0.0',
    status: 'running'
  });
});

module.exports = router;