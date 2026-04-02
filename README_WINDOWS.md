# РуЧат - 桌面应用使用说明

## 🚀 快速启动

### 方法 1：双击运行（推荐）
直接双击 `run.bat` 文件即可启动应用！

### 方法 2：命令行启动
1. 打开命令提示符 (CMD) 或 PowerShell
2. 进入项目目录：
   ```
   cd C:\Users\Administrator\.openclaw\workspace\ruchat
   ```
3. 运行：
   ```
   flutter run -d edge
   ```

## 📱 应用功能

- ✅ 俄语界面
- ✅ 登录/注册页面
- ✅ 消息列表
- ✅ 联系人管理
- ✅ 发现/朋友圈
- ✅ 个人资料
- ✅ 聊天功能

## ⚠️ Windows 桌面版说明

由于 Windows 权限限制，完整桌面版需要：
1. 启用 Windows 开发者模式
2. 或以管理员身份运行构建命令

**启用开发者模式：**
- 设置 → 更新和安全 → 对于开发人员
- 选择"开发人员模式"

**然后运行：**
```
flutter build windows --release
```

生成的可执行文件位置：
`build\windows\runner\Release\ruchat.exe`

## 📂 项目位置
```
C:\Users\Administrator\.openclaw\workspace\ruchat
```

## 🎨 技术栈
- Flutter 3.38.5
- GetX 状态管理
- Material Design 3
- 俄语本地化
