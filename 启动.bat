@echo off
chcp 65001 >nul
echo ========================================
echo   РуЧат - 俄语社交 APP
echo ========================================
echo.
echo 正在启动应用...
echo.

cd /d "%~dp0"

REM 检查 Flutter 是否可用
where flutter >nul 2>&1
if %errorlevel% neq 0 (
    echo [错误] 未找到 Flutter，请先安装 Flutter
    echo 下载地址：https://flutter.dev
    pause
    exit /b 1
)

REM 启动应用
flutter run -d edge

echo.
echo 应用已关闭。
pause
