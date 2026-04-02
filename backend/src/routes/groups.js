const express = require('express');
const db = require('../database');
const router = express.Router();

// 创建群组
router.post('/create', (req, res) => {
  try {
    const { name, description, creatorId, avatar, members } = req.body;

    if (!name || !creatorId) {
      return res.status(400).json({
        success: false,
        message: '群组名称和创建者不能为空'
      });
    }

    // 生成群组 ID
    const groupId = 'group_' + Date.now() + '_' + Math.random().toString(36).substr(2, 9);

    // 创建群组
    db.run(`
      INSERT INTO groups (id, name, description, creatorId, avatar, createdAt)
      VALUES (?, ?, ?, ?, ?, datetime('now'))
    `, [groupId, name, description || '', creatorId, avatar || ''], (err) => {
      if (err) {
        return res.status(500).json({
          success: false,
          message: '创建群组失败'
        });
      }

      // 添加创建者为管理员
      db.run(`
        INSERT INTO group_members (groupId, userId, role, joinedAt)
        VALUES (?, ?, 'admin', datetime('now'))
      `, [groupId, creatorId], (err) => {
        if (err) {
          return res.status(500).json({
            success: false,
            message: '添加创建者失败'
          });
        }

        // 添加其他成员
        if (members && members.length > 0) {
          members.forEach(memberId => {
            if (memberId !== creatorId) {
              db.run(`
                INSERT INTO group_members (groupId, userId, role, joinedAt)
                VALUES (?, ?, 'member', datetime('now'))
              `, [groupId, memberId]);
            }
          });
        }

        res.json({
          success: true,
          message: '群组创建成功',
          data: {
            id: groupId,
            name,
            description: description || '',
            creatorId,
            avatar: avatar || ''
          }
        });
      });
    });
  } catch (error) {
    console.error('创建群组错误:', error);
    res.status(500).json({
      success: false,
      message: '服务器错误'
    });
  }
});

// 获取群组列表
router.get('/list/:userId', (req, res) => {
  try {
    const { userId } = req.params;

    db.all(`
      SELECT g.*, gm.role
      FROM groups g
      INNER JOIN group_members gm ON g.id = gm.groupId
      WHERE gm.userId = ?
      ORDER BY g.updatedAt DESC
    `, [userId], (err, groups) => {
      if (err) {
        return res.status(500).json({
          success: false,
          message: '获取群组列表失败'
        });
      }

      res.json({
        success: true,
        data: groups
      });
    });
  } catch (error) {
    console.error('获取群组列表错误:', error);
    res.status(500).json({
      success: false,
      message: '服务器错误'
    });
  }
});

// 获取群组详情
router.get('/detail/:groupId', (req, res) => {
  try {
    const { groupId } = req.params;

    // 获取群组信息
    db.get(`
      SELECT g.*, u.nickname as creatorName, u.avatar as creatorAvatar
      FROM groups g
      LEFT JOIN users u ON g.creatorId = u.id
      WHERE g.id = ?
    `, [groupId], (err, group) => {
      if (err || !group) {
        return res.status(404).json({
          success: false,
          message: '群组不存在'
        });
      }

      // 获取成员列表
      db.all(`
        SELECT gm.*, u.nickname, u.avatar
        FROM group_members gm
        LEFT JOIN users u ON gm.userId = u.id
        WHERE gm.groupId = ?
      `, [groupId], (err, members) => {
        if (err) {
          return res.status(500).json({
            success: false,
            message: '获取成员列表失败'
          });
        }

        res.json({
          success: true,
          data: {
            ...group,
            members
          }
        });
      });
    });
  } catch (error) {
    console.error('获取群组详情错误:', error);
    res.status(500).json({
      success: false,
      message: '服务器错误'
    });
  }
});

// 添加成员到群组
router.post('/add-member', (req, res) => {
  try {
    const { groupId, userId } = req.body;

    if (!groupId || !userId) {
      return res.status(400).json({
        success: false,
        message: '缺少必要参数'
      });
    }

    // 检查是否已在群组中
    db.get(`
      SELECT id FROM group_members WHERE groupId = ? AND userId = ?
    `, [groupId, userId], (err, existing) => {
      if (existing) {
        return res.status(400).json({
          success: false,
          message: '用户已在群组中'
        });
      }

      // 添加成员
      db.run(`
        INSERT INTO group_members (groupId, userId, role, joinedAt)
        VALUES (?, ?, 'member', datetime('now'))
      `, [groupId, userId], (err) => {
        if (err) {
          return res.status(500).json({
            success: false,
            message: '添加成员失败'
          });
        }

        res.json({
          success: true,
          message: '成员添加成功'
        });
      });
    });
  } catch (error) {
    console.error('添加成员错误:', error);
    res.status(500).json({
      success: false,
      message: '服务器错误'
    });
  }
});

// 退出群组
router.post('/leave', (req, res) => {
  try {
    const { groupId, userId } = req.body;

    db.run(`
      DELETE FROM group_members WHERE groupId = ? AND userId = ?
    `, [groupId, userId], (err) => {
      if (err) {
        return res.status(500).json({
          success: false,
          message: '退出群组失败'
        });
      }

      res.json({
        success: true,
        message: '已退出群组'
      });
    });
  } catch (error) {
    console.error('退出群组错误:', error);
    res.status(500).json({
      success: false,
      message: '服务器错误'
    });
  }
});

module.exports = router;
