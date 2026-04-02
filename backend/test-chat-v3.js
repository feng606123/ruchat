const http = require('http');

// 先登录
console.log('=== 步骤 1: 登录 ===');
const loginData = JSON.stringify({ phone: 'admin', password: 'admin123' });

const loginReq = http.request({
  hostname: 'localhost',
  port: 3001,
  path: '/api/auth/login',
  method: 'POST',
  headers: {
    'Content-Type': 'application/json',
    'Content-Length': Buffer.byteLength(loginData)
  }
}, (res) => {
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

      const messageReq = http.request({
        hostname: 'localhost',
        port: 3001,
        path: '/api/chat/send',
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          'Content-Length': Buffer.byteLength(messageData),
          'Authorization': `Bearer ${token}`
        }
      }, (res) => {
        let body = '';
        res.on('data', (chunk) => {
          body += chunk;
          console.log('接收数据:', chunk.toString());
        });
        res.on('end', () => {
          console.log('完整响应:', body);
          try {
            const messageResult = JSON.parse(body);
            console.log('解析后的消息响应:', messageResult);

            if (messageResult.success) {
              const chatId = messageResult.data.chatId;
              console.log('\n=== 步骤 3: 获取聊天记录 ===');

              const historyReq = http.request({
                hostname: 'localhost',
                port: 3001,
                path: `/api/chat/history/${chatId}`,
                method: 'GET',
                headers: {
                  'Authorization': `Bearer ${token}`
                }
              }, (res) => {
                let body = '';
                res.on('data', (chunk) => body += chunk);
                res.on('end', () => {
                  const historyResult = JSON.parse(body);
                  console.log('聊天记录响应:', historyResult);

                  if (historyResult.success && historyResult.data.length > 0) {
                    console.log('\n✅ 聊天记录保存成功！');
                    console.log('  消息数量:', historyResult.data.length);
                    historyResult.data.forEach((msg, idx) => {
                      console.log(`  消息 ${idx + 1}:`, msg.content, '-', msg.senderId);
                    });
                  } else {
                    console.log('\n❌ 聊天记录为空！');
                  }
                });
              });

              historyReq.on('error', (e) => {
                console.error('获取聊天记录错误:', e.message);
              });
              historyReq.end();
            }
          } catch (e) {
            console.error('JSON 解析失败:', e.message);
          }
        });
      });

      messageReq.on('error', (e) => {
        console.error('发送消息错误:', e.message);
      });
      messageReq.write(messageData);
      messageReq.end();
    }
  });
});

loginReq.on('error', (e) => {
  console.error('登录请求错误:', e.message);
});
loginReq.write(loginData);
loginReq.end();
