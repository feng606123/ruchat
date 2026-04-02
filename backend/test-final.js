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
      // 使用一个存在的用户 ID
      const messageData = JSON.stringify({
        senderId: senderId,
        receiverId: 'admin', // 用自己测试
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
        });
        res.on('end', () => {
          console.log('发送消息响应:', body);
          try {
            const messageResult = JSON.parse(body);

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
                    console.log('\n✅✅✅ 所有功能正常！✅✅✅');
                    console.log('  登录成功:', loginResult.success);
                    console.log('  发送消息成功:', messageResult.success);
                    console.log('  消息保存成功:', historyResult.data.length > 0);
                    console.log('  消息内容:', historyResult.data[0].content);
                    console.log('  发送者:', historyResult.data[0].senderId);
                    console.log('  接收者:', historyResult.data[0].receiverId);
                  } else {
                    console.log('\n❌ 聊天记录为空！');
                  }
                });
              });

              historyReq.on('error', (e) => {
                console.error('获取聊天记录错误:', e.message);
              });
              historyReq.end();
            } else {
              console.log('\n❌ 发送消息失败:', messageResult.message);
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
