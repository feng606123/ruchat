@echo off
echo ====================================
echo   RuChat 签名密钥备份脚本
echo ====================================
echo.

REM 创建备份目录
if not exist "E:\工作区\ruchat 密码" (
    mkdir "E:\工作区\ruchat 密码"
    echo [√] 已创建备份目录：E:\工作区\ruchat 密码
) else (
    echo [√] 备份目录已存在
)

echo.

REM 备份 release-key.p12
if exist "android\app\release-key.p12" (
    copy "android\app\release-key.p12" "E:\工作区\ruchat 密码\release-key.p12" /Y
    echo [√] 已备份：release-key.p12
) else (
    echo [!] 警告：release-key.p12 不存在，请先运行 keytool 生成密钥
)

REM 备份 release-key.properties
if exist "android\app\release-key.properties" (
    copy "android\app\release-key.properties" "E:\工作区\ruchat 密码\release-key.properties" /Y
    echo [√] 已备份：release-key.properties
) else (
    echo [!] 警告：release-key.properties 不存在
)

echo.
echo ====================================
echo   备份完成！
echo ====================================
echo.
echo 备份位置：E:\工作区\ruchat 密码
echo.
echo ⚠️ 重要安全提示：
echo 1. 请将备份目录加密或存放在安全位置
echo 2. 不要将密钥文件分享给他人
echo 3. 密码：leleowdeerzi916
echo.
pause
