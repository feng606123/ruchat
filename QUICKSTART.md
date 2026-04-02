# 🚀 RuChat 快速启动指南

## 最快方式（Windows）
双击运行 `start_app.bat` 即可！

---

## 手动启动

### 1. 启动后端（终端 1）
```bash
cd C:\Users\Administrator\.openclaw\ruchat\backend
node src/server.js
```

### 2. 启动前端（终端 2）
```bash
cd C:\Users\Administrator\.openclaw\ruchat
flutter run -d chrome
```

---

## 访问应用

打开浏览器访问：http://localhost:8080

---

## 默认登录

- **手机号**: admin
- **密码**: admin123

---

## 主要功能

✅ **用户认证** - 注册/登录
✅ **实时聊天** - WebSocket 双向通讯
✅ **消息存储** - SQLite 数据库
✅ **好友系统** - 添加/删除好友
✅ **群组聊天** - 创建和管理群组
✅ **消息已读** - 已读/未读状态
✅ **空状态处理** - 友好的空状态提示

---

## 技术栈

- **前端**: Flutter 3.38.5
- **后端**: Node.js + Express + Socket.IO
- **数据库**: SQLite

---

## 部署

详细部署步骤请查看 `DEPLOYMENT.md`

---

## 故障排查

### 后端无法启动
- 检查端口 3001 是否被占用
- 确保 Node.js 已安装

### 前端无法连接
- 检查后端是否运行
- 打开浏览器控制台查看错误

### 消息无法发送
- 检查 WebSocket 连接状态
- 查看后端终端日志

---

## 文档

- `PROJECT_STATUS.md` - 完整项目状态
- `DEPLOYMENT.md` - 部署指南
- `README.md` - 项目简介

---

**祝使用愉快！** ✨
