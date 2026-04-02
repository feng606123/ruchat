$WshShell = New-Object -ComObject WScript.Shell
$Shortcut = $WshShell.CreateShortcut("C:\Users\Administrator\Desktop\РуЧат.lnk")
$Shortcut.TargetPath = "C:\Users\Administrator\.openclaw\workspace\ruchat\build\web\index.html"
$Shortcut.WorkingDirectory = "C:\Users\Administrator\.openclaw\workspace\ruchat\build\web"
$Shortcut.Description = "РуЧат - Русский мессенджер"
$Shortcut.Save
Write-Host "Shortcut created successfully!"
