# RuChat 后端

## 🚀 快速开始

### 1. 安装依赖
```bash
cd backend
npm install
```

### 2. 配置环境变量
```bash
# 复制示例文件
copy .env.example .env

# 或者直接编辑 .env 文件
```

### 3. 启动服务器
```bash
npm start
```

### 4. 开发模式（自动重启）
```bash
npm run dev
```

## 📡 API 接口

### 认证接口
- `POST /api/auth/register` - 用户注册
- `POST /api/auth/login` - 用户登录
- `GET /api/auth/me` - 获取当前用户信息

### 聊天接口
- `POST /api/chat/send` - 发送消息
- `GET /api/chat/history/:chatId` - 获取聊天记录
- `GET /api/chat/conversations/:userId` - 获取对话列表
- `POST /api/chat/read/:messageId` - 标记消息已读

### 好友接口
- `POST /api/friends/add` - 添加好友
- `GET /api/friends/list/:userId` - 获取好友列表
- `DELETE /api/friends/delete` - 删除好友
- `GET /api/friends/search/:userId/:query` - 搜索用户
- `GET /api/friends/profile/:userId` - 获取用户信息

### 实时通讯
- Socket.IO 连接：`ws://localhost:3000`
- 客户端需通过 Socket.IO 客户端库连接

## 📊 数据库

数据库文件：`database/ruchat.db`

### 数据表结构
- `users` - 用户表
- `messages` - 消息表
- `friendships` - 好友关系表

## 🔧 开发配置

### 管理员账号
- 手机号：`admin`
- 密码：`admin123`

### 默认配置
- 服务器端口：3000
- JWT 过期时间：7天
- 数据库：SQLite

## 🌐 启动后端 + 前端

### 方式 1: 分别启动
```bash
# 终端 1 - 启动后端
cd backend
npm start

# 终端 2 - 启动前端（带代理）
cd ..
flutter run -d chrome
```

### 方式 2: 使用代理
修改前端 `pubspec.yaml`：
```yaml
dev_dependencies:
  http: ^1.2.0
```

添加代理支持到 `lib/main.dart`（需要根据实际架构修改）

## 📝 注意事项

1. 确保防火墙允许端口 3000
2. 生产环境请修改 JWT_SECRET
3. 使用生产数据库（如 MySQL/PostgreSQL）替代 SQLite
4. 添加 HTTPS 支持提高安全性

## 🐛 故障排除

### 端口被占用
修改 `.env` 文件中的 `PORT` 值

### 依赖安装失败
删除 `node_modules` 和 `package-lock.json`，重新安装

### 数据库错误
删除 `database/ruchat.db` 重新初始化
