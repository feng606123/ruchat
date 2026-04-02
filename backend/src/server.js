const express = require('express');
const http = require('http');
const { Server } = require('socket.io');
const cors = require('cors');
const bodyParser = require('body-parser');
require('dotenv').config();

// 导入路由
const authRoutes = require('./routes/auth');
const chatRoutes = require('./routes/chat');
const friendRoutes = require('./routes/friends');
const uploadRoutes = require('./routes/upload');

const app = express();
const server = http.createServer(app);

// 中间件
app.use(cors({ origin: 'http://localhost:8080', methods: 'GET,POST,PUT,DELETE,OPTIONS', allowedHeaders: 'Content-Type, Authorization' }));
app.use(bodyParser.json());
app.use(bodyParser.urlencoded({ extended: true }));

// API 路由
app.use('/api/auth', authRoutes);
app.use('/api/chat', chatRoutes);
app.use('/api/friends', friendRoutes);
app.use('/api/upload', uploadRoutes);
// 新增 /api/status 路由
const statusRoutes = require('./routes/status');
app.use('/api/status', statusRoutes);

// API 根路径
app.get('/', (req, res) => {
  res.json({
    message: 'RuChat Backend API',
    version: '1.0.0',
    status: 'running'
  });
});

// 启动 Socket.IO
const io = new Server(server, {
  cors: {
    origin: '*',
    methods: ['GET', 'POST']
  }
});

// 连接管理
const onlineUsers = new Map();

io.on('connection', (socket) => {
  console.log('用户连接:', socket.id);

  // 加入聊天房间
  socket.on('join-chat', (userId) => {
    socket.join(userId);
    onlineUsers.set(userId, socket.id);
    console.log(`用户 ${userId} 已上线`);

    // 通知其他用户
    socket.to(userId).emit('user-online', { userId });
  });

  // 接收消息
  socket.on('send-message', (data) => {
    const { receiverId, message } = data;
    console.log('收到消息:', message);

    io.to(receiverId).emit('receive-message', {
      ...message,
      senderId: message.senderId,
      receiverId: receiverId,
      timestamp: new Date()
    });
  });

  // 断开连接
  socket.on('disconnect', () => {
    console.log('用户断开:', socket.id);
    // 移除在线用户
    for (const [userId, socketId] of onlineUsers.entries()) {
      if (socketId === socket.id) {
        onlineUsers.delete(userId);
        break;
      }
    }
  });
});

// 启动服务器
const PORT = process.env.PORT || 3001;
server.listen(PORT, () => {
  console.log(`🚀 RuChat 后端服务器运行在 http://localhost:${PORT}`);
  console.log(`📡 Socket.IO 监听中`);
});

module.exports = { app, io };
