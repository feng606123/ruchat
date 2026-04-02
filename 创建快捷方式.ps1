$WshShell = New-Object -ComObject WScript.Shell
$Shortcut = $WshShell.CreateShortcut("$env:USERPROFILE\Desktop\RuChat.lnk")
$Shortcut.TargetPath = "C:\Users\Administrator\.openclaw\workspace\ruchat\启动.bat"
$Shortcut.WorkingDirectory = "C:\Users\Administrator\.openclaw\workspace\ruchat"
$Shortcut.Description = "RuChat - 俄语社交 APP"
$Shortcut.IconLocation = "C:\Windows\System32\shell32.dll,13"
$Shortcut.Save()
Write-Host "✓ 快捷方式已创建到桌面！" -ForegroundColor Green
