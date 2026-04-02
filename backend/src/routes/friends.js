const express = require('express');
const db = require('../database');
const router = express.Router();

// 添加好友
router.post('/add', (req, res) => {
  try {
    const { userId, friendId } = req.body;

    // 验证输入
    if (!userId || !friendId) {
      return res.status(400).json({
        success: false,
        message: '缺少必要参数'
      });
    }

    // 检查是否已经是好友
    const existingFriendship = db.prepare('SELECT id FROM friendships WHERE userId = ? AND friendId = ?').get(userId, friendId);
    if (existingFriendship) {
      return res.status(400).json({
        success: false,
        message: '你们已经是好友了'
      });
    }

    // 检查是否请求自己
    if (userId === friendId) {
      return res.status(400).json({
        success: false,
        message: '不能添加自己为好友'
      });
    }

    // 检查对方是否存在
    const friendExists = db.prepare('SELECT id FROM users WHERE id = ?').get(friendId);
    if (!friendExists) {
      return res.status(404).json({
        success: false,
        message: '好友不存在'
      });
    }

    // 生成好友关系 ID
    const friendshipId = 'friend_' + Date.now() + '_' + Math.random().toString(36).substr(2, 9);

    // 创建好友关系（直接同意，无需等待）
    db.prepare(`
      INSERT INTO friendships (id, userId, friendId, status)
      VALUES (?, ?, ?, 'accepted')
    `).run(friendshipId, userId, friendId);

    res.json({
      success: true,
      message: '已添加好友',
      data: {
        id: friendshipId
      }
    });
  } catch (error) {
    console.error('添加好友错误:', error);
    res.status(500).json({
      success: false,
      message: '服务器错误'
    });
  }
});

// 获取好友列表
router.get('/list/:userId', (req, res) => {
  try {
    const { userId } = req.params;

    // 获取好友列表
    const friendships = db.prepare(`
      SELECT f.id, u.id as friendId, u.nickname, u.avatar, u.phone
      FROM friendships f
      INNER JOIN users u ON f.friendId = u.id
      WHERE f.userId = ? AND f.status = 'accepted'
    `).all(userId);

    res.json({
      success: true,
      data: friendships
    });
  } catch (error) {
    console.error('获取好友列表错误:', error);
    res.status(500).json({
      success: false,
      message: '服务器错误'
    });
  }
});

// 删除好友
router.delete('/delete', (req, res) => {
  try {
    const { userId, friendId } = req.body;

    // 验证输入
    if (!userId || !friendId) {
      return res.status(400).json({
        success: false,
        message: '缺少必要参数'
      });
    }

    // 删除好友关系
    db.prepare(`
      DELETE FROM friendships
      WHERE userId = ? AND friendId = ?
    `).run(userId, friendId);

    res.json({
      success: true,
      message: '已删除好友'
    });
  } catch (error) {
    console.error('删除好友错误:', error);
    res.status(500).json({
      success: false,
      message: '服务器错误'
    });
  }
});

// 搜索用户
router.get('/search/:userId/:query', (req, res) => {
  try {
    const { userId, query } = req.params;

    // 搜索用户（手机号、昵称）
    const users = db.prepare(`
      SELECT id, phone, nickname, avatar
      FROM users
      WHERE id != ? AND (phone LIKE ? OR nickname LIKE ?)
      LIMIT 20
    `).all(userId, `%${query}%`, `%${query}%`);

    res.json({
      success: true,
      data: users
    });
  } catch (error) {
    console.error('搜索用户错误:', error);
    res.status(500).json({
      success: false,
      message: '服务器错误'
    });
  }
});

// 获取用户信息
router.get('/profile/:userId', (req, res) => {
  try {
    const { userId } = req.params;

    const user = db.prepare(`
      SELECT id, phone, email, nickname, avatar, balance, createdAt
      FROM users
      WHERE id = ?
    `).get(userId);

    if (!user) {
      return res.status(404).json({
        success: false,
        message: '用户不存在'
      });
    }

    res.json({
      success: true,
      data: user
    });
  } catch (error) {
    console.error('获取用户信息错误:', error);
    res.status(500).json({
      success: false,
      message: '服务器错误'
    });
  }
});

module.exports = router;
