const http = require('http');

const data = JSON.stringify({
  phone: 'admin',
  password: 'admin123'
});

const options = {
  hostname: 'localhost',
  port: 3001,
  path: '/api/auth/login',
  method: 'POST',
  headers: {
    'Content-Type': 'application/json',
    'Content-Length': data.length
  }
};

const req = http.request(options, (res) => {
  console.log('状态码:', res.statusCode);
  console.log('响应头:', res.headers);
  
  let body = '';
  res.on('data', (chunk) => {
    body += chunk;
    console.log('接收数据:', chunk.toString());
  });
  res.on('end', () => {
    console.log('完整响应:', body);
    try {
      console.log('解析 JSON:', JSON.parse(body));
    } catch (e) {
      console.log('JSON 解析失败:', e.message);
    }
  });
});

req.on('error', (e) => {
  console.error('请求错误:', e.message);
});

req.write(data);
req.end();
