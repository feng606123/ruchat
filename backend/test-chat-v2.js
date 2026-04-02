const http = require('http');

// 先登录
console.log('=== 步骤 1: 登录 ===');
const loginData = JSON.stringify({ phone: 'admin', password: 'admin123' });

const loginOptions = {
  hostname: 'localhost',
  port: 3001,
  path: '/api/auth/login',
  method: 'POST',
  headers: {
    'Content-Type': 'application/json',
    'Content-Length': Buffer.byteLength(loginData)
  }
};

http.request(loginOptions, (res) => {
  let body = '';
  res.on('data', (chunk) => body += chunk);
  res.on('end', () => {
    const loginResult = JSON.parse(body);
    console.log('登录响应:', loginResult);

    if (loginResult.success && loginResult.data.token) {
      const token = loginResult.data.token;
      const senderId = loginResult.data.user.id;

      console.log('\n=== 步骤 2: 发送消息 ===');
      const messageData = JSON.stringify({
        senderId: senderId,
        receiverId: 'other_user_123',
        content: '测试消息 - 你好！',
        type: 'text'
      });

      console.log('发送的消息数据:', messageData);

      const messageOptions = {
        hostname: 'localhost',
        port: 3001,
        path: '/api/chat/send',
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          'Content-Length': Buffer.byteLength(messageData),
          'Authorization': `Bearer ${token}`
        }
      };

      http.request(messageOptions, (res) => {
        let body = '';
        res.on('data', (chunk) => {
          body += chunk;
          console.log('接收到的数据片段:', chunk.toString());
        });
        res.on('end', () => {
          console.log('完整响应:', body);
          try {
            const messageResult = JSON.parse(body);
            console.log('解析后的消息响应:', messageResult);
          } catch (e) {
            console.error('JSON 解析失败:', e.message);
          }
        });
      }).on('error', (e) => {
        console.error('发送消息错误:', e.message);
      }).write(messageData).end();
    }
  });
}).on('error', (e) => {
  console.error('登录请求错误:', e.message);
}).write(loginData).end();
