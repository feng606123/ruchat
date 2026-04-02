@echo off
chcp 65001 >nul
echo ====================================
echo   RuChat 签名密钥生成脚本
echo ====================================
echo.

cd /d "%~dp0android\app"

echo [正在生成签名密钥...]
echo.

keytool -genkeypair -v -storepass leleowdeerzi916 -keypass leleowdeerzi916 -alias ruchat -keyalg RSA -keysize 2048 -storetype PKCS12 -dname "CN=Ruchat, OU=Mobile, O=YourCompany, L=Beijing, ST=Beijing, C=CN" -keystore release-key.p12

if %errorlevel% equ 0 (
    echo.
    echo [√] 密钥生成成功！
    echo [√] 密钥文件：release-key.p12
    echo.
    
    REM 运行备份脚本
    echo [正在备份密钥文件...]
    cd /d "%~dp0"
    call backup_keys.bat
) else (
    echo.
    echo [!] 密钥生成失败，请检查错误信息
    echo.
)

echo.
echo ====================================
echo   完成！
echo ====================================
echo.
pause
