@echo off
echo ========================================
echo   РуЧат - 俄语社交 APP 启动器
echo ========================================
echo.
echo 正在启动应用...
echo.

cd /d "%~dp0"

REM 尝试以 Web 模式启动（不需要管理员权限）
flutter run -d edge

echo.
echo 应用已关闭。
pause
