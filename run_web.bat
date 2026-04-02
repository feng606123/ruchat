@echo off
chcp 65001 >nul
echo ========================================
echo    RuChat Web 版启动（新构建）
echo ========================================
echo.

echo [1/3] 清理旧文件...
cd web
if exist flutter_bootstrap.js (
    echo 清理完成
) else (
    echo 没有找到旧文件
)

echo.
echo [2/3] 启动本地服务器...
echo 访问地址: http://localhost:8080
echo 按 Ctrl+C 停止服务器
echo.

python -m http.server 8080
