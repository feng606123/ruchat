import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../theme/app_theme.dart';

class DiscoverTab extends StatefulWidget {
  const DiscoverTab({super.key});

  @override
  State<DiscoverTab> createState() => _DiscoverTabState();
}

class _DiscoverTabState extends State<DiscoverTab> {
  bool _hasStories = true;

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

  void _showAddStory() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Моя история',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildStoryAction(Icons.camera_alt, 'Камера', () {
                  Navigator.pop(context);
                  _showFeatureComingSoon('Камера');
                }),
                _buildStoryAction(Icons.photo_library, 'Галерея', () {
                  Navigator.pop(context);
                  _showFeatureComingSoon('Галерея');
                }),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildStoryAction(IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 32,
              backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.1),
              child: Icon(icon, color: AppTheme.primaryColor, size: 28),
            ),
            const SizedBox(height: 8),
            Text(label, style: const TextStyle(fontSize: 13)),
          ],
        ),
      ),
    );
  }

  void _showStory(String name) {
    Get.snackbar(
      'История',
      'Просмотр истории: $name',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppTheme.primaryColor,
      colorText: Colors.white,
    );
  }

  void _showGroups() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Группы',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            ListTile(
              leading: const CircleAvatar(
                backgroundColor: AppTheme.primaryColor,
                child: Icon(Icons.add, color: Colors.white),
              ),
              title: const Text('Создать группу'),
              onTap: () {
                Navigator.pop(context);
                _showFeatureComingSoon('Создание группы');
              },
            ),
            const Divider(),
            ListTile(
              leading: const CircleAvatar(
                backgroundColor: Colors.blue,
                child: Icon(Icons.group, color: Colors.white),
              ),
              title: const Text('Мои группы'),
              subtitle: const Text('3 группы'),
              onTap: () {
                Navigator.pop(context);
                _showFeatureComingSoon('Мои группы');
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _showPeopleNearby() {
    Get.snackbar(
      'Люди поблизости',
      'Поиск людей рядом...',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppTheme.primaryColor,
      colorText: Colors.white,
    );
  }

  void _showQRCode() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'QR-код',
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
            const Text('Мой QR-код для добавления в друзья'),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    _showFeatureComingSoon('Сохранить QR');
                  },
                  icon: const Icon(Icons.download),
                  label: const Text('Сохранить'),
                ),
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    _showFeatureComingSoon('Сканировать');
                  },
                  icon: const Icon(Icons.qr_code_scanner),
                  label: const Text('Сканировать'),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _showShop() {
    _showFeatureComingSoon('Магазин');
  }

  void _showGames() {
    _showFeatureComingSoon('Игры');
  }

  void _showMiniPrograms() {
    _showFeatureComingSoon('Мини-программы');
  }

  void _likePost(int index) {
    setState(() {
      _hasStories = !_hasStories; // Just to trigger rebuild
    });
    Get.snackbar(
      'Нравится',
      'Вам понравилась публикация #$index',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppTheme.accentColor,
      colorText: Colors.white,
    );
  }

  void _commentPost(int index) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Комментарий'),
        content: TextField(
          decoration: const InputDecoration(
            hintText: 'Введите комментарий...',
            border: OutlineInputBorder(),
          ),
          maxLines: 3,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Get.snackbar('Комментарий', 'Комментарий отправлен');
            },
            child: const Text('Отправить'),
          ),
        ],
      ),
    );
  }

  void _sharePost(int index) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Поделиться',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.person),
              title: const Text('Друзьям'),
              onTap: () {
                Navigator.pop(context);
                Get.snackbar('Поделиться', 'Отправлено друзьям');
              },
            ),
            ListTile(
              leading: const Icon(Icons.history),
              title: const Text('В историю'),
              onTap: () {
                Navigator.pop(context);
                Get.snackbar('Поделиться', 'Добавлено в историю');
              },
            ),
            ListTile(
              leading: const Icon(Icons.link),
              title: const Text('Копировать ссылку'),
              onTap: () {
                Navigator.pop(context);
                Get.snackbar('Скопировано', 'Ссылка скопирована в буфер');
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Обзор',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() {});
              Get.snackbar('Обновлено', 'Лента обновлена');
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 16),
            // Stories
            SizedBox(
              height: 100,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  _buildAddStory(),
                  _buildStory('Моя история', 'https://i.pravatar.cc/150?img=0', false),
                  _buildStory('Алексей', 'https://i.pravatar.cc/150?img=1', true),
                  _buildStory('Мария', 'https://i.pravatar.cc/150?img=2', true),
                  _buildStory('Иван', 'https://i.pravatar.cc/150?img=3', true),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Divider(height: 1),
            // Menu grid
            _buildMenuGrid(),
            const Divider(height: 1),
            // Posts feed
            _buildPostsFeed(),
          ],
        ),
      ),
    );
  }

  Widget _buildAddStory() {
    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: Column(
        children: [
          InkWell(
            onTap: _showAddStory,
            child: Stack(
              children: [
                CircleAvatar(
                  radius: 32,
                  backgroundColor: Colors.grey.shade200,
                  child: const Icon(Icons.add, color: AppTheme.primaryColor),
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: const BoxDecoration(
                      color: AppTheme.primaryColor,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.add,
                      size: 14,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Моя история',
            style: TextStyle(fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildStory(String name, String avatar, bool hasStory) {
    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: Column(
        children: [
          InkWell(
            onTap: () => _showStory(name),
            child: CircleAvatar(
              radius: 32,
              backgroundColor: hasStory ? AppTheme.accentColor : Colors.transparent,
              child: Padding(
                padding: const EdgeInsets.all(2),
                child: CircleAvatar(
                  radius: 30,
                  backgroundImage: avatar.startsWith('http')
                    ? NetworkImage(avatar)
                    : null,
                  child: avatar.startsWith('http')
                    ? null
                    : Text(avatar[0]),
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          SizedBox(
            width: 64,
            child: Text(
              name,
              style: const TextStyle(fontSize: 12),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuGrid() {
    final List<Map<String, dynamic>> menuItems = [
      {'icon': Icons.people_outline, 'title': 'Группы', 'action': _showGroups},
      {'icon': Icons.location_on_outlined, 'title': 'Люди поблизости', 'action': _showPeopleNearby},
      {'icon': Icons.qr_code, 'title': 'QR-код', 'action': _showQRCode},
      {'icon': Icons.shopping_bag_outlined, 'title': 'Магазин', 'action': _showShop},
      {'icon': Icons.gamepad_outlined, 'title': 'Игры', 'action': _showGames},
      {'icon': Icons.apps, 'title': 'Мини-программы', 'action': _showMiniPrograms},
    ];

    return Padding(
      padding: const EdgeInsets.all(16),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          childAspectRatio: 0.8,
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
        ),
        itemCount: menuItems.length,
        itemBuilder: (context, index) {
          final item = menuItems[index];
          return InkWell(
            onTap: item['action'] as VoidCallback,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  item['icon'],
                  size: 28,
                  color: AppTheme.primaryColor,
                ),
                const SizedBox(height: 4),
                Text(
                  item['title'],
                  style: const TextStyle(fontSize: 12),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildPostsFeed() {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 3,
      itemBuilder: (context, index) {
        return Card(
          margin: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ListTile(
                leading: CircleAvatar(
                  backgroundImage: NetworkImage(
                    'https://i.pravatar.cc/150?img=${index + 1}',
                  ),
                ),
                title: Text('Пользователь ${index + 1}'),
                subtitle: const Text('2 часа назад'),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Это пример публикации #${index + 1}. Здесь может быть любой текст.',
                  style: const TextStyle(fontSize: 14),
                ),
              ),
              const SizedBox(height: 12),
              // Images
              SizedBox(
                height: 200,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: 3,
                  itemBuilder: (context, i) {
                    return Container(
                      width: 150,
                      margin: EdgeInsets.only(
                        left: i == 0 ? 16 : 8,
                        right: i == 2 ? 16 : 0,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.image,
                          size: 40,
                          color: Colors.grey,
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              // Actions
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.favorite_border),
                      onPressed: () => _likePost(index + 1),
                    ),
                    IconButton(
                      icon: const Icon(Icons.chat_bubble_outline),
                      onPressed: () => _commentPost(index + 1),
                    ),
                    IconButton(
                      icon: const Icon(Icons.share_outlined),
                      onPressed: () => _sharePost(index + 1),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.more_vert),
                      onPressed: () {
                        Get.snackbar('Меню', 'Дополнительные опции');
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
