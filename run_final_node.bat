@echo off
chcp 65001 >nul
echo ========================================
echo    RuChat Web 版启动（Node.js版）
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
echo [2/3] 检查 http-server...
where http-server >nul 2>&1
if %errorlevel% neq 0 (
    echo http-server 未安装，正在安装...
    npm install -g http-server
    if %errorlevel% neq 0 (
        echo ❌ 安装失败，请手动安装：npm install -g http-server
        pause
        exit /b 1
    )
    echo ✓ http-server 已安装
) else (
    echo ✓ http-server 已安装
)

echo.
echo [3/3] 启动服务器...
echo 目标目录：build\web\
echo 访问地址：http://localhost:8080
echo 按 Ctrl+C 停止服务器
echo.

cd build\web
http-server . -p 8080
