const db = require('./src/database');
const bcrypt = require('bcryptjs');

// 检查管理员密码
db.get('SELECT * FROM users WHERE phone = ?', ['admin'], (err, user) => {
  if (err) {
    console.error('错误:', err);
    return;
  }
  
  if (user) {
    console.log('测试密码验证:');
    console.log('  存储的密码哈希:', user.password.substring(0, 30) + '...');
    
    const isValid = bcrypt.compareSync('admin123', user.password);
    console.log('  密码 "admin123" 验证:', isValid ? '✅ 正确' : '❌ 错误');
    
    if (!isValid) {
      // 重新设置密码
      const newHash = bcrypt.hashSync('admin123', 10);
      db.run('UPDATE users SET password = ? WHERE phone = ?', [newHash, 'admin'], (err) => {
        if (err) {
          console.error('更新密码失败:', err);
        } else {
          console.log('  ✅ 密码已重置为 admin123');
          
          // 再次验证
          db.get('SELECT password FROM users WHERE phone = ?', ['admin'], (err, row) => {
            if (row) {
              const isValid2 = bcrypt.compareSync('admin123', row.password);
              console.log('  重新验证:', isValid2 ? '✅ 正确' : '❌ 错误');
            }
            db.close();
          });
        }
      });
    } else {
      db.close();
    }
  } else {
    console.log('管理员账号不存在！');
    db.close();
  }
});
