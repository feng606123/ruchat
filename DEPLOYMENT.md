# RuChat 部署指南

## 快速启动

### Windows
双击运行 `start_app.bat` 即可启动后端和前端。

### 手动启动
```bash
# 启动后端
cd backend
node src/server.js

# 新开一个终端启动前端
flutter run -d chrome
```

## 默认账号

- **手机号**: admin
- **密码**: admin123

## 生产环境部署

### 1. 后端部署

#### 使用 PM2（推荐）
```bash
# 安装 PM2
npm install -g pm2

# 启动后端
cd backend
pm2 start src/server.js --name ruchat-backend

# 保存进程列表
pm2 save
```

#### 使用 Docker
```dockerfile
# Dockerfile
FROM node:18-alpine
WORKDIR /app
COPY package*.json ./
RUN npm install
COPY . .
EXPOSE 3001
CMD ["node", "src/server.js"]
```

```bash
docker build -t ruchat-backend .
docker run -p 3001:3001 ruchat-backend
```

### 2. 前端部署

#### Web 静态文件部署
```bash
flutter build web --release
```

部署到：
- **Netlify**: 拖入 `build/web` 文件夹
- **Vercel**: `vercel deploy --prod` (需配置到 build/web)
- **Surge**: `surge build/web` (需配置到 build/web)
- **GitHub Pages**: 配置 dist 为 `build/web`

### 3. Nginx 配置

```nginx
server {
    listen 80;
    server_name ruchat.example.com;

    # 前端
    location / {
        root /path/to/ruchat/build/web;
        try_files $uri $uri/ /index.html;
    }

    # 后端 API
    location /api {
        proxy_pass http://localhost:3001;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host $host;
        proxy_cache_bypass $http_upgrade;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    }

    # Socket.IO
    location /socket.io {
        proxy_pass http://localhost:3001;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host $host;
    }
}
```

### 4. HTTPS 配置（Let's Encrypt）

```bash
# 安装 certbot
sudo apt install certbot python3-certbot-nginx

# 获取证书
sudo certbot --nginx -d ruchat.example.com
```

### 5. 数据库备份

```bash
# SQLite 自动保存，无需手动备份
# 建议定期备份 database/ruchat.db
```

## 环境变量

创建 `backend/.env` 文件：

```env
# 服务器端口
PORT=3001

# JWT 密钥（生产环境请修改！）
JWT_SECRET=your-secure-random-string-here

# 数据库路径
DB_PATH=./database/ruchat.db
```

## 性能优化

### 后端优化
1. 使用数据库连接池
2. 启用 Gzip 压缩
3. 添加速率限制
4. 启用 CORS 白名单

### 前端优化
1. 启用 HTTP/2
2. 启用缓存策略
3. 启用 CDN 加速
4. 压缩静态资源

## 安全建议

1. **修改 JWT_SECRET** - 生产环境必须修改
2. **配置 HTTPS** - 强制使用 SSL/TLS
3. **启用 CORS 白名单** - 只允许指定域名访问
4. **添加速率限制** - 防止暴力破解
5. **数据库加密** - 敏感数据加密存储

## 监控与日志

### 后端日志
```bash
# PM2 日志
pm2 logs ruchat-backend

# 查看错误日志
pm2 show ruchat-backend
```

### 前端日志
打开浏览器控制台（F12）查看前端日志

## 故障排查

### 后端无法启动
1. 检查端口 3001 是否被占用
2. 检查 node_modules 是否完整
3. 检查 database/ruchat.db 是否存在

### 前端无法连接后端
1. 检查后端是否运行
2. 检查 CORS 配置
3. 检查网络连接

### 消息无法发送
1. 检查 WebSocket 连接
2. 检查数据库权限
3. 查看后端日志

## 技术栈

- **前端**: Flutter 3.38.5 + GetX
- **后端**: Node.js + Express + Socket.IO
- **数据库**: SQLite
- **实时通信**: WebSocket

## 支持

如有问题，请提交 Issue 到项目仓库。
