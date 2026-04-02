@echo off
chcp 65001 >nul
echo ========================================
echo    RuChat Web 版启动（最终版）
echo ========================================
echo.

echo [1/3] 检查构建目录...
if not exist "build\web\flutter_bootstrap.js" (
    echo ❌ 错误：build\web 目录不存在
    echo 请先运行：flutter build web --release
    pause
    exit /b 1
)
echo ✓ 构建目录存在

echo.
echo [2/3] 停止旧服务器...
for /f "tokens=5" %%a in ('netstat -ano ^| findstr :8080 ^| findstr LISTENING') do (
    taskkill /F /PID %%a >nul 2>&1
)
timeout /t 1 /nobreak >nul

echo.
echo [3/3] 启动服务器...
echo 目标目录：build\web\
echo 访问地址：http://localhost:8080
echo 按 Ctrl+C 停止服务器
echo.

cd build\web
python -m http.server 8080 --directory .
