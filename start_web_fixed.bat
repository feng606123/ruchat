@echo off
chcp 65001 >nul
echo ========================================
echo    RuChat Web 版启动（修复版）
echo ========================================
echo.

echo [1/2] 检查 Web 目录...
if not exist "web\flutter_bootstrap.js" (
    echo ❌ 错误：web 目录中没有 flutter_bootstrap.js
    echo 请先运行：flutter build web --release
    pause
    exit /b 1
)
echo ✓ web 目录存在

echo.
echo [2/2] 启动 Python 服务器...
echo 目标目录：web\
echo 访问地址：http://localhost:8080
echo 按 Ctrl+C 停止服务器
echo.

cd web
python -m http.server 8080 --directory .
