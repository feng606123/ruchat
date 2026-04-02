import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../theme/app_theme.dart';
import '../../routes/app_routes.dart';

class ProfileTab extends StatefulWidget {
  const ProfileTab({super.key});

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  String _userName = 'Пользователь';
  String _phone = '+7 (999) 123-45-67';

  void _showFeatureComingSoon(String feature) {
    Get.snackbar(
      'Скоро',
      '$feature будет добавлена в ближайшем обновлении',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppTheme.primaryColor,
      colorText: Colors.white,
      duration: const Duration(seconds: 2),
    );
  }

  void _showEditProfile() {
    final nameController = TextEditingController(text: _userName);
    final phoneController = TextEditingController(text: _phone);
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Редактировать профиль'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Имя',
                prefixIcon: Icon(Icons.person_outline),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Номер телефона',
                prefixIcon: Icon(Icons.phone_outlined),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _userName = nameController.text.isNotEmpty 
                  ? nameController.text 
                  : _userName;
                _phone = phoneController.text.isNotEmpty 
                  ? phoneController.text 
                  : _phone;
              });
              Navigator.pop(context);
              Get.snackbar('Успех', 'Профиль обновлён', snackPosition: SnackPosition.BOTTOM);
            },
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );
  }

  void _showMyQRCode() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Мой QR-код',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 24),
            Container(
              width: 200,
              height: 200,
              color: Colors.white,
              child: const Center(
                child: Icon(Icons.qr_code, size: 150),
              ),
            ),
            const SizedBox(height: 24),
            Text('$_userName\n$_phone'),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    Get.snackbar('Сохранено', 'QR-код сохранён');
                  },
                  icon: const Icon(Icons.download),
                  label: const Text('Сохранить'),
                ),
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    _showFeatureComingSoon('Поделиться');
                  },
                  icon: const Icon(Icons.share),
                  label: const Text('Поделиться'),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _showMediaFiles() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Медиафайлы',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.photo_library, color: AppTheme.primaryColor),
              title: const Text('Фотографии'),
              subtitle: const Text('24 фото'),
              onTap: () {
                Navigator.pop(context);
                _showFeatureComingSoon('Фотографии');
              },
            ),
            ListTile(
              leading: const Icon(Icons.video_library, color: AppTheme.primaryColor),
              title: const Text('Видео'),
              subtitle: const Text('5 видео'),
              onTap: () {
                Navigator.pop(context);
                _showFeatureComingSoon('Видео');
              },
            ),
            ListTile(
              leading: const Icon(Icons.audiotrack, color: AppTheme.primaryColor),
              title: const Text('Аудио'),
              subtitle: const Text('12 файлов'),
              onTap: () {
                Navigator.pop(context);
                _showFeatureComingSoon('Аудио');
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _showPrivacy() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Конфиденциальность',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            SwitchListTile(
              title: const Text('Показывать статус "В сети"'),
              subtitle: const Text('Другие увидят, когда вы онлайн'),
              value: true,
              onChanged: (value) {
                Get.snackbar('Настройки', 'Настройка обновлена');
              },
            ),
            SwitchListTile(
              title: const Text('Показывать мою историю'),
              subtitle: const Text('Кто может видеть ваши истории'),
              value: true,
              onChanged: (value) {
                Get.snackbar('Настройки', 'Настройка обновлена');
              },
            ),
            ListTile(
              title: const Text('Заблокированные контакты'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.pop(context);
                _showFeatureComingSoon('Заблокированные');
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _showSecurity() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Безопасность',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.lock),
              title: const Text('Сменить пароль'),
              onTap: () {
                Navigator.pop(context);
                _showChangePasswordDialog();
              },
            ),
            ListTile(
              leading: const Icon(Icons.phone_android),
              title: const Text('Активные сеансы'),
              subtitle: const Text('2 устройства'),
              onTap: () {
                Navigator.pop(context);
                _showFeatureComingSoon('Сеансы');
              },
            ),
            ListTile(
              leading: const Icon(Icons.fingerprint),
              title: const Text('Отпечаток пальца'),
              trailing: const Switch(
                value: false,
                onChanged: null,
              ),
              onTap: () {
                _showFeatureComingSoon('Отпечаток');
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _showChangePasswordDialog() {
    final currentController = TextEditingController();
    final newController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Сменить пароль'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: currentController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Текущий пароль',
                prefixIcon: Icon(Icons.lock_outline),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: newController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Новый пароль',
                prefixIcon: Icon(Icons.lock),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () {
              if (currentController.text.isEmpty || newController.text.isEmpty) {
                Get.snackbar('Ошибка', 'Заполните все поля');
                return;
              }
              Navigator.pop(context);
              Get.snackbar('Успех', 'Пароль изменён');
            },
            child: const Text('Изменить'),
          ),
        ],
      ),
    );
  }

  void _showNotifications() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Уведомления',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            SwitchListTile(
              title: const Text('Звук'),
              value: true,
              onChanged: (value) {},
            ),
            SwitchListTile(
              title: const Text('Вибрация'),
              value: true,
              onChanged: (value) {},
            ),
            SwitchListTile(
              title: const Text('Всплывающие уведомления'),
              value: false,
              onChanged: (value) {},
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _showStorage() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Хранилище',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 16),
            LinearProgressIndicator(
              value: 0.45,
              backgroundColor: Colors.grey[200],
            ),
            const SizedBox(height: 8),
            const Text('4.5 ГБ из 10 ГБ использовано'),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.cleaning_services),
              title: const Text('Очистить кэш'),
              subtitle: const Text('1.2 ГБ'),
              onTap: () {
                Get.snackbar('Очистка', 'Кэш очищен');
              },
            ),
            ListTile(
              leading: const Icon(Icons.folder),
              title: const Text('Управление файлами'),
              onTap: () {
                Navigator.pop(context);
                _showFeatureComingSoon('Файлы');
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _showHelp() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Помощь',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.question_answer),
              title: const Text('Частые вопросы'),
              onTap: () {
                Navigator.pop(context);
                _showFeatureComingSoon('FAQ');
              },
            ),
            ListTile(
              leading: const Icon(Icons.chat),
              title: const Text('Служба поддержки'),
              onTap: () {
                Navigator.pop(context);
                Get.snackbar('Поддержка', 'support@ruchat.ru');
              },
            ),
            ListTile(
              leading: const Icon(Icons.description),
              title: const Text('Условия использования'),
              onTap: () {
                Navigator.pop(context);
                _showFeatureComingSoon('Условия');
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _showAbout() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.chat_bubble, color: AppTheme.primaryColor),
            SizedBox(width: 8),
            Text('РуЧат'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Версия 1.0.0'),
            const SizedBox(height: 16),
            const Text('Мессенджер для России'),
            const SizedBox(height: 16),
            const Text('© 2024 РуЧат. Все права защищены.'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Закрыть'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _showFeatureComingSoon('Проверить обновления');
            },
            child: const Text('Проверить обновления'),
          ),
        ],
      ),
    );
  }

  void _showSettings() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Настройки',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.palette),
              title: const Text('Тема'),
              subtitle: const Text('Светлая'),
              onTap: () {
                Navigator.pop(context);
                _showFeatureComingSoon('Тема');
              },
            ),
            ListTile(
              leading: const Icon(Icons.language),
              title: const Text('Язык'),
              subtitle: const Text('Русский'),
              onTap: () {
                Navigator.pop(context);
                _showFeatureComingSoon('Язык');
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Выйти?'),
        content: const Text('Вы уверены, что хотите выйти из аккаунта?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              Navigator.pop(context);
              Get.offAllNamed(AppRoutes.login);
              Get.snackbar('Выход', 'Вы вышли из аккаунта');
            },
            child: const Text('Выйти'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Профиль',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: _showSettings,
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 24),
            InkWell(
              onTap: _showEditProfile,
              child: Center(
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 50,
                      backgroundColor: AppTheme.primaryColor,
                      child: Text(
                        _userName[0].toUpperCase(),
                        style: const TextStyle(
                          fontSize: 40,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: AppTheme.accentColor,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: const Icon(
                          Icons.camera_alt,
                          size: 16,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              _userName,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _phone,
              style: const TextStyle(
                fontSize: 14,
                color: AppTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 24),
            _buildMenuItem(
              icon: Icons.person_outline,
              title: 'Редактировать профиль',
              onTap: _showEditProfile,
            ),
            _buildMenuItem(
              icon: Icons.qr_code,
              title: 'Мой QR-код',
              onTap: _showMyQRCode,
            ),
            _buildMenuItem(
              icon: Icons.folder_outlined,
              title: 'Медиафайлы',
              onTap: _showMediaFiles,
            ),
            const Divider(height: 32),
            _buildMenuItem(
              icon: Icons.lock_outline,
              title: 'Конфиденциальность',
              onTap: _showPrivacy,
            ),
            _buildMenuItem(
              icon: Icons.security_outlined,
              title: 'Безопасность',
              onTap: _showSecurity,
            ),
            _buildMenuItem(
              icon: Icons.notifications_outlined,
              title: 'Уведомления',
              onTap: _showNotifications,
            ),
            _buildMenuItem(
              icon: Icons.storage_outlined,
              title: 'Хранилище',
              onTap: _showStorage,
            ),
            const Divider(height: 32),
            _buildMenuItem(
              icon: Icons.help_outline,
              title: 'Помощь',
              onTap: _showHelp,
            ),
            _buildMenuItem(
              icon: Icons.info_outline,
              title: 'О приложении',
              onTap: _showAbout,
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: _showLogoutDialog,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    side: const BorderSide(color: Colors.red),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Выйти'),
                ),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: AppTheme.primaryColor),
      title: Text(title),
      trailing: const Icon(
        Icons.chevron_right,
        color: AppTheme.textSecondary,
      ),
      onTap: onTap,
    );
  }
}
