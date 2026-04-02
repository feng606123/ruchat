@echo off
chcp 65001 >nul
echo ========================================
echo    RuChat Web 版启动
echo ========================================
echo.

echo [1/2] 构建前端...
flutter build web --release

if %errorlevel% neq 0 (
    echo.
    echo 构建失败！
    pause
    exit /b 1
)

echo.
echo [2/2] 启动本地服务器...
echo 应用地址: http://localhost:8080
echo.
echo 按 Ctrl+C 停止服务器
echo.

cd web
python -m http.server 8080
