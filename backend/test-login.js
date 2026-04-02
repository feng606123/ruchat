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
  let body = '';
  res.on('data', (chunk) => body += chunk);
  res.on('end', () => {
    console.log('登录响应:', JSON.parse(body));
  });
});

req.on('error', (e) => {
  console.error('错误:', e.message);
});

req.write(data);
req.end();
