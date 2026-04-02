Set WshShell = CreateObject("WScript.Shell")
Set oLink = WshShell.CreateShortcut(WshShell.SpecialFolders("Desktop") & "\РуЧат.lnk")
oLink.TargetPath = "C:\Users\Administrator\.openclaw\workspace\ruchat\run.bat"
oLink.WorkingDirectory = "C:\Users\Administrator\.openclaw\workspace\ruchat"
oLink.Description = "РуЧат - 俄语社交 APP"
oLink.IconLocation = "C:\Users\Administrator\.openclaw\workspace\ruchat\windows\runner\resources\app_icon.ico"
oLink.Save
