Set WshShell = CreateObject("WScript.Shell")
Set oLink = WshShell.CreateShortcut(WshShell.SpecialFolders("Desktop") & "\RuChat.lnk")
oLink.TargetPath = "C:\Users\Administrator\.openclaw\workspace\ruchat\启动.bat"
oLink.WorkingDirectory = "C:\Users\Administrator\.openclaw\workspace\ruchat"
oLink.Description = "RuChat - 俄语社交 APP"
oLink.IconLocation = "C:\Windows\System32\shell32.dll,13"
oLink.Save
MsgBox "快捷方式已创建到桌面！", 64, "RuChat"
