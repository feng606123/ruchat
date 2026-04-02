const express = require('express');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const db = require('../database');
const router = express.Router();

const JWT_SECRET = process.env.JWT_SECRET || 'ruchat-secret-key-2024';
const EXPIRES_IN = '7d';

// 用户注册
router.post('/register', (req, res) => {
  const { phone, password, email, nickname } = req.body;

  // 验证输入
  if (!phone || !password) {
    return res.status(400).json({
      success: false,
      message: '手机号和密码不能为空'
    });
  }

  // 检查手机号是否已注册
  db.get('SELECT id FROM users WHERE phone = ?', [phone], (err, existingUser) => {
    if (err) {
      console.error('注册查询错误:', err);
      return res.status(500).json({
        success: false,
        message: '服务器错误'
      });
    }

    if (existingUser) {
      return res.status(400).json({
        success: false,
        message: '该手机号已注册'
      });
    }

    // 哈希密码
    const hashedPassword = bcrypt.hashSync(password, 10);

    // 生成用户 ID
    const userId = 'user_' + Date.now() + '_' + Math.random().toString(36).substr(2, 9);

    // 插入用户
    db.run(`
      INSERT INTO users (id, phone, email, password, nickname)
      VALUES (?, ?, ?, ?, ?)
    `, [userId, phone, email || null, hashedPassword, nickname || null], (err) => {
      if (err) {
        console.error('注册用户错误:', err);
        return res.status(500).json({
          success: false,
          message: '服务器错误'
        });
      }

      // 生成 JWT
      const token = jwt.sign({ userId }, JWT_SECRET, { expiresIn: EXPIRES_IN });

      res.json({
        success: true,
        message: '注册成功',
        data: {
          token,
          user: {
            id: userId,
            phone,
            email: email || null,
            nickname: nickname || null
          }
        }
      });
    });
  });
});

// 用户登录
router.post('/login', (req, res) => {
  const { phone, password } = req.body;

  // 验证输入
  if (!phone || !password) {
    return res.status(400).json({
      success: false,
      message: '手机号和密码不能为空'
    });
  }

  // 查找用户
  db.get('SELECT * FROM users WHERE phone = ?', [phone], (err, user) => {
    if (err) {
      console.error('登录查询错误:', err);
      return res.status(500).json({
        success: false,
        message: '服务器错误'
      });
    }

    if (!user) {
      return res.status(401).json({
        success: false,
        message: '手机号或密码错误'
      });
    }

    // 验证密码
    const isPasswordValid = bcrypt.compareSync(password, user.password);
    if (!isPasswordValid) {
      return res.status(401).json({
        success: false,
        message: '手机号或密码错误'
      });
    }

    // 生成 JWT
    const token = jwt.sign({ userId: user.id }, JWT_SECRET, { expiresIn: EXPIRES_IN });

    res.json({
      success: true,
      message: '登录成功',
      data: {
        token,
        user: {
          id: user.id,
          phone: user.phone,
          email: user.email,
          nickname: user.nickname,
          avatar: user.avatar,
          balance: user.balance
        }
      }
    });
  });
});

// 获取当前用户信息
router.get('/me', (req, res) => {
  const authHeader = req.headers.authorization;
  const token = authHeader && authHeader.split(' ')[1];

  if (!token) {
    return res.status(401).json({
      success: false,
      message: '未提供认证令牌'
    });
  }

  try {
    // 验证 token
    const decoded = jwt.verify(token, JWT_SECRET);
    const userId = decoded.userId;

    // 获取用户信息
    db.get('SELECT id, phone, email, nickname, avatar, balance FROM users WHERE id = ?', [userId], (err, user) => {
      if (err) {
        console.error('获取用户信息错误:', err);
        return res.status(500).json({
          success: false,
          message: '服务器错误'
        });
      }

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
    });
  } catch (error) {
    res.status(401).json({
      success: false,
      message: '无效的认证令牌'
    });
  }
});

module.exports = router;
