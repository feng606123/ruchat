const express = require('express');
const db = require('../database');
const router = express.Router();

// 发送消息
router.post('/send', (req, res) => {
  const { senderId, receiverId, content, type = 'text' } = req.body;

  // 验证输入
  if (!senderId || !receiverId || !content) {
    return res.status(400).json({
      success: false,
      message: '缺少必要参数'
    });
  }

  // 生成消息 ID
  const messageId = 'msg_' + Date.now() + '_' + Math.random().toString(36).substr(2, 9);

  // 创建聊天 ID（按字母顺序排序）
  const chatId = [senderId, receiverId].sort().join('_');

  // 保存消息到数据库
  db.run(`
    INSERT INTO messages (id, chatId, senderId, receiverId, content, type, status, readStatus)
    VALUES (?, ?, ?, ?, ?, ?, 'sent', 'unread')
  `, [messageId, chatId, senderId, receiverId, content, type], function(err) {
    if (err) {
      console.error('发送消息错误:', err);
      return res.status(500).json({
        success: false,
        message: err.message || '服务器错误'
      });
    }

    console.log('消息已保存:', messageId, chatId, senderId, receiverId, content);

    res.json({
      success: true,
      message: '消息已发送',
      data: {
        id: messageId,
        chatId,
        senderId,
        receiverId,
        content,
        type,
        status: 'sent',
        readStatus: 'unread',
        createdAt: new Date()
      }
    });
  });
});

// 获取聊天记录
router.get('/history/:chatId', (req, res) => {
  const { chatId } = req.params;
  
  db.all(`
    SELECT id, chatId, senderId, receiverId, content, type, status, readStatus, createdAt
    FROM messages
    WHERE chatId = ?
    ORDER BY createdAt ASC
  `, [chatId], (err, messages) => {
    if (err) {
      console.error('获取聊天记录错误:', err);
      return res.status(500).json({
        success: false,
        message: '服务器错误'
      });
    }

    res.json({
      success: true,
      data: messages || []
    });
  });
});

// 获取对话列表
router.get('/conversations/:userId', (req, res) => {
  const { userId } = req.params;

  // 获取与该用户的所有对话
  db.all(`
    SELECT DISTINCT chatId
    FROM messages
    WHERE senderId = ? OR receiverId = ?
  `, [userId, userId], (err, conversations) => {
    if (err) {
      console.error('获取对话列表错误:', err);
      return res.status(500).json({
        success: false,
        message: '服务器错误'
      });
    }

    const chatIds = (conversations || []).map(c => c.chatId);

    if (chatIds.length === 0) {
      return res.json({
        success: true,
        data: []
      });
    }

    // 获取每个对话的最后一条消息
    const conversationsData = [];

    for (const chatId of chatIds) {
      db.get(`
        SELECT m.*, u.nickname as senderNickname, u.avatar as senderAvatar
        FROM messages m
        LEFT JOIN users u ON m.senderId = u.id
        WHERE m.chatId = ?
        ORDER BY m.createdAt DESC
        LIMIT 1
      `, [chatId], (err, lastMessage) => {
        if (err) {
          console.error('获取最后消息错误:', err);
          return;
        }

        // 获取对话的另一个用户信息
        db.all(`
          SELECT id, nickname, avatar
          FROM users
          WHERE id IN (?, ?)
        `, [userId, lastMessage?.senderId || ''], (err, participants) => {
          if (err) {
            console.error('获取用户信息错误:', err);
            return;
          }

          const otherUser = participants.find(p => p.id !== userId);

          conversationsData.push({
            chatId,
            lastMessage,
            otherUser,
            updatedAt: lastMessage?.createdAt
          });

          // 如果是最后一个，发送响应
          if (conversationsData.length === chatIds.length) {
            // 按更新时间排序
            conversationsData.sort((a, b) => {
              return new Date(b.updatedAt || 0) - new Date(a.updatedAt || 0);
            });

            res.json({
              success: true,
              data: conversationsData
            });
          }
        });
      });
    }
  });
});

// 标记消息为已读
router.post('/read/:messageId', (req, res) => {
  const { messageId } = req.params;

  db.run(`
    UPDATE messages
    SET readStatus = 'read'
    WHERE id = ?
  `, [messageId], (err) => {
    if (err) {
      console.error('标记已读错误:', err);
      return res.status(500).json({
        success: false,
        message: '服务器错误'
      });
    }

    res.json({
      success: true,
      message: '已标记为已读'
    });
  });
});

module.exports = router;
