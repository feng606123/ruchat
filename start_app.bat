@echo off
chcp 65001 >nul
echo ========================================
echo    RuChat Messenger 启动脚本
echo ========================================
echo.

echo [1/2] 启动后端服务器...
start "RuChat Backend" cmd /k "cd backend && node src/server.js"

timeout /t 3 /nobreak >nul

echo [2/2] 启动前端 Web 应用...
cd web
start "" http://localhost:8080

echo.
echo ========================================
echo    RuChat 已启动！
echo ========================================
echo.
echo 后端地址: http://localhost:3001
echo 前端地址: http://localhost:8080
echo.
echo 默认登录账号: admin
echo 默认密码: admin123
echo.
echo 按 Ctrl+C 停止后端服务器...
echo.
pause
