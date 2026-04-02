const http = require('http');

// 1. 先登录获取 token
console.log('=== 步骤 1: 登录 ===');
const loginData = JSON.stringify({ phone: 'admin', password: 'admin123' });

const loginOptions = {
  hostname: 'localhost',
  port: 3001,
  path: '/api/auth/login',
  method: 'POST',
  headers: {
    'Content-Type': 'application/json',
    'Content-Length': loginData.length
  }
};

const loginReq = http.request(loginOptions, (res) => {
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

      const messageOptions = {
        hostname: 'localhost',
        port: 3001,
        path: '/api/chat/send',
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          'Content-Length': messageData.length,
          'Authorization': `Bearer ${token}`
        }
      };

      const messageReq = http.request(messageOptions, (res) => {
        let body = '';
        res.on('data', (chunk) => body += chunk);
        res.on('end', () => {
          const messageResult = JSON.parse(body);
          console.log('发送消息响应:', messageResult);

          if (messageResult.success) {
            console.log('\n=== 步骤 3: 获取聊天记录 ===');
            const chatId = messageResult.data.chatId;
            const historyOptions = {
              hostname: 'localhost',
              port: 3001,
              path: `/api/chat/history/${chatId}`,
              method: 'GET',
              headers: {
                'Authorization': `Bearer ${token}`
              }
            };

            const historyReq = http.request(historyOptions, (res) => {
              let body = '';
              res.on('data', (chunk) => body += chunk);
              res.on('end', () => {
                const historyResult = JSON.parse(body);
                console.log('聊天记录:', historyResult);

                if (historyResult.success && historyResult.data.length > 0) {
                  console.log('\n✅ 聊天记录保存成功！');
                  console.log('  消息数量:', historyResult.data.length);
                  console.log('  最后一条消息:', historyResult.data[historyResult.data.length - 1].content);
                } else {
                  console.log('\n❌ 聊天记录为空！');
                }
              });
            });

            historyReq.on('error', (e) => {
              console.error('获取聊天记录错误:', e.message);
            });

            historyReq.write(messageData);
            historyReq.end();
          }
        });
      });

      messageReq.on('error', (e) => {
        console.error('发送消息错误:', e.message);
      });

      messageReq.write(messageData);
      messageReq.end();
    } else {
      console.error('登录失败');
    }
  });
});

loginReq.on('error', (e) => {
  console.error('登录请求错误:', e.message);
});

loginReq.write(loginData);
loginReq.end();
