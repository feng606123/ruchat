const sqlite3 = require('sqlite3').verbose();
const path = require('path');
const bcrypt = require('bcryptjs');

// 获取数据库文件路径
const dbPath = path.join(__dirname, '../../database/ruchat.db');

// 创建数据库连接
const db = new sqlite3.Database(dbPath, (err) => {
  if (err) {
    console.error('数据库连接错误:', err.message);
  } else {
    console.log('✅ 已连接到数据库');
    initializeDatabase();
  }
});

// 初始化数据库
function initializeDatabase() {
  // 启用外键约束
  db.run('PRAGMA foreign_keys = ON', (err) => {
    if (err) {
      console.error('启用外键约束失败:', err.message);
    } else {
      console.log('✅ 外键约束已启用');
    }
  });

  // 创建表（串行执行）
  db.exec(`
    CREATE TABLE IF NOT EXISTS users (
      id TEXT PRIMARY KEY,
      phone TEXT UNIQUE NOT NULL,
      email TEXT UNIQUE,
      password TEXT NOT NULL,
      nickname TEXT,
      avatar TEXT,
      balance INTEGER DEFAULT 0,
      createdAt DATETIME DEFAULT CURRENT_TIMESTAMP,
      updatedAt DATETIME DEFAULT CURRENT_TIMESTAMP
    )
  `, (err) => {
    if (err) console.error('创建 users 表失败:', err);
  });

  db.exec(`
    CREATE TABLE IF NOT EXISTS messages (
      id TEXT PRIMARY KEY,
      chatId TEXT NOT NULL,
      senderId TEXT NOT NULL,
      receiverId TEXT NOT NULL,
      content TEXT NOT NULL,
      type TEXT DEFAULT 'text',
      status TEXT DEFAULT 'sent',
      readStatus TEXT DEFAULT 'unread',
      createdAt DATETIME DEFAULT CURRENT_TIMESTAMP,
      updatedAt DATETIME DEFAULT CURRENT_TIMESTAMP,
      FOREIGN KEY (senderId) REFERENCES users(id),
      FOREIGN KEY (receiverId) REFERENCES users(id)
    )
  `, (err) => {
    if (err) console.error('创建 messages 表失败:', err);
  });

  db.exec(`
    CREATE TABLE IF NOT EXISTS friendships (
      id TEXT PRIMARY KEY,
      userId TEXT NOT NULL,
      friendId TEXT NOT NULL,
      status TEXT DEFAULT 'pending',
      createdAt DATETIME DEFAULT CURRENT_TIMESTAMP,
      FOREIGN KEY (userId) REFERENCES users(id),
      FOREIGN KEY (friendId) REFERENCES users(id),
      UNIQUE(userId, friendId)
    )
  `, (err) => {
    if (err) console.error('创建 friendships 表失败:', err);
  });

  db.exec(`
    CREATE TABLE IF NOT EXISTS groups (
      id TEXT PRIMARY KEY,
      name TEXT NOT NULL,
      ownerId TEXT NOT NULL,
      avatar TEXT,
      notice TEXT,
      createdAt DATETIME DEFAULT CURRENT_TIMESTAMP,
      FOREIGN KEY (ownerId) REFERENCES users(id)
    )
  `, (err) => {
    if (err) console.error('创建 groups 表失败:', err);
  });

  db.exec(`
    CREATE TABLE IF NOT EXISTS group_members (
      id TEXT PRIMARY KEY,
      groupId TEXT NOT NULL,
      userId TEXT NOT NULL,
      role TEXT DEFAULT 'member',
      joinedAt DATETIME DEFAULT CURRENT_TIMESTAMP,
      FOREIGN KEY (groupId) REFERENCES groups(id),
      FOREIGN KEY (userId) REFERENCES users(id),
      UNIQUE(groupId, userId)
    )
  `, (err) => {
    if (err) console.error('创建 group_members 表失败:', err);
  });

  db.exec(`
    CREATE TABLE IF NOT EXISTS group_messages (
      id TEXT PRIMARY KEY,
      groupId TEXT NOT NULL,
      senderId TEXT NOT NULL,
      content TEXT NOT NULL,
      type TEXT DEFAULT 'text',
      createdAt DATETIME DEFAULT CURRENT_TIMESTAMP,
      FOREIGN KEY (groupId) REFERENCES groups(id),
      FOREIGN KEY (senderId) REFERENCES users(id)
    )
  `, (err) => {
    if (err) console.error('创建 group_messages 表失败:', err);
  });

  // 创建索引
  db.exec(`
    CREATE INDEX IF NOT EXISTS idx_messages_chatId ON messages(chatId);
    CREATE INDEX IF NOT EXISTS idx_messages_senderId ON messages(senderId);
    CREATE INDEX IF NOT EXISTS idx_messages_receiverId ON messages(receiverId);
    CREATE INDEX IF NOT EXISTS idx_friendships_userId ON friendships(userId);
    CREATE INDEX IF NOT EXISTS idx_friendships_friendId ON friendships(friendId);
  `);

  // 初始化管理员账号
  setTimeout(() => {
    initAdminAccount();
  }, 500);
}

// 初始化管理员账号
function initAdminAccount() {
  db.get('SELECT id FROM users WHERE phone = ?', ['admin'], (err, user) => {
    if (err) {
      console.error('查询管理员账号失败:', err);
      return;
    }

    if (!user) {
      const hashedPassword = bcrypt.hashSync('admin123', 10);
      db.run(`
        INSERT INTO users (id, phone, email, password, nickname, avatar)
        VALUES (?, 'admin', 'admin@ruchat.com', ?, '管理员', 'https://ui-avatars.com/api/?name=Admin&background=007bff&color=fff')
      `, ['admin', hashedPassword], (err) => {
        if (err) {
          console.error('创建管理员账号失败:', err);
        } else {
          console.log('✅ 管理员账号已创建');
          console.log('   手机号：admin');
          console.log('   密码：admin123');
        }
      });
    }
  });
}

module.exports = db;
