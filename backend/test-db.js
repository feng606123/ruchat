const db = require('./src/database');

// 检查管理员账号
db.get('SELECT * FROM users WHERE phone = ?', ['admin'], (err, user) => {
  if (err) {
    console.error('错误:', err);
    return;
  }
  
  if (user) {
    console.log('管理员账号存在:');
    console.log('  ID:', user.id);
    console.log('  手机号:', user.phone);
    console.log('  昵称:', user.nickname);
  } else {
    console.log('管理员账号不存在！');
  }
  
  db.close();
});
