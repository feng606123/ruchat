import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../theme/app_theme.dart';
import '../../routes/app_routes.dart';

class ContactsTab extends StatefulWidget {
  const ContactsTab({super.key});

  @override
  State<ContactsTab> createState() => _ContactsTabState();
}

class _ContactsTabState extends State<ContactsTab> {
  // 模拟联系人数据
  final List<Map<String, dynamic>> _contacts = [
    {'name': 'Алексей', 'avatar': 'A', 'isOnline': true, 'phone': '+7 (999) 123-45-67'},
    {'name': 'Мария', 'avatar': 'М', 'isOnline': false, 'phone': '+7 (999) 234-56-78'},
    {'name': 'Иван', 'avatar': 'И', 'isOnline': true, 'phone': '+7 (999) 345-67-89'},
    {'name': 'Елена', 'avatar': 'Е', 'isOnline': false, 'phone': '+7 (999) 456-78-90'},
    {'name': 'Дмитрий', 'avatar': 'Д', 'isOnline': true, 'phone': '+7 (999) 567-89-01'},
    {'name': 'Анна', 'avatar': 'А', 'isOnline': false, 'phone': '+7 (999) 678-90-12'},
    {'name': 'Сергей', 'avatar': 'С', 'isOnline': true, 'phone': '+7 (999) 789-01-23'},
    {'name': 'Ольга', 'avatar': 'О', 'isOnline': false, 'phone': '+7 (999) 890-12-34'},
    {'name': 'Николай', 'avatar': 'Н', 'isOnline': true, 'phone': '+7 (999) 901-23-45'},
    {'name': 'Татьяна', 'avatar': 'Т', 'isOnline': false, 'phone': '+7 (999) 012-34-56'},
  ];

  void _showAddContactDialog() {
    final nameController = TextEditingController();
    final phoneController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Добавить контакт'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Имя',
                hintText: 'Введите имя',
                prefixIcon: Icon(Icons.person_outline),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Номер телефона',
                hintText: '+7 (999) 123-45-67',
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
              if (nameController.text.isEmpty) {
                Get.snackbar('Ошибка', 'Введите имя', snackPosition: SnackPosition.BOTTOM);
                return;
              }
              setState(() {
                _contacts.insert(0, {
                  'name': nameController.text,
                  'avatar': nameController.text[0].toUpperCase(),
                  'isOnline': false,
                  'phone': phoneController.text.isEmpty ? '+7 (000) 000-00-00' : phoneController.text,
                });
              });
              Navigator.pop(context);
              Get.snackbar('Успех', 'Контакт добавлен', snackPosition: SnackPosition.BOTTOM);
            },
            child: const Text('Добавить'),
          ),
        ],
      ),
    );
  }

  void _showContactOptions(Map<String, dynamic> contact) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: AppTheme.primaryColor,
                    child: Text(
                      contact['avatar'],
                      style: const TextStyle(color: Colors.white, fontSize: 24),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          contact['name'],
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          contact['isOnline'] ? 'в сети' : 'не в сети',
                          style: const TextStyle(color: AppTheme.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.chat_bubble_outline),
              title: const Text('Отправить сообщение'),
              onTap: () {
                Navigator.pop(context);
                Get.toNamed(AppRoutes.chat, arguments: contact);
              },
            ),
            ListTile(
              leading: const Icon(Icons.call),
              title: const Text('Позвонить'),
              onTap: () {
                Navigator.pop(context);
                Get.snackbar('Звонок', 'Звонок на ${contact['phone']}...');
              },
            ),
            ListTile(
              leading: const Icon(Icons.videocam),
              title: const Text('Видеозвонок'),
              onTap: () {
                Navigator.pop(context);
                Get.snackbar('Видеозвонок', 'Видеозвонок абоненту ${contact['name']}...');
              },
            ),
            ListTile(
              leading: const Icon(Icons.edit),
              title: const Text('Редактировать'),
              onTap: () {
                Navigator.pop(context);
                _showEditContactDialog(contact);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text('Удалить', style: TextStyle(color: Colors.red)),
              onTap: () {
                Navigator.pop(context);
                _showDeleteContactDialog(contact);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showEditContactDialog(Map<String, dynamic> contact) {
    final nameController = TextEditingController(text: contact['name']);
    final phoneController = TextEditingController(text: contact['phone']);
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Редактировать контакт'),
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
                contact['name'] = nameController.text;
                contact['phone'] = phoneController.text;
                contact['avatar'] = nameController.text[0].toUpperCase();
              });
              Navigator.pop(context);
              Get.snackbar('Успех', 'Контакт обновлён', snackPosition: SnackPosition.BOTTOM);
            },
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );
  }

  void _showDeleteContactDialog(Map<String, dynamic> contact) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Удалить контакт?'),
        content: Text('Вы уверены, что хотите удалить ${contact['name']}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              setState(() {
                _contacts.remove(contact);
              });
              Navigator.pop(context);
              Get.snackbar('Удалено', 'Контакт удалён', snackPosition: SnackPosition.BOTTOM);
            },
            child: const Text('Удалить'),
          ),
        ],
      ),
    );
  }

  void _showNewContacts() {
    // 模拟新的朋友请求
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Новые контакты',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            ListTile(
              leading: const CircleAvatar(
                backgroundColor: Colors.green,
                child: Icon(Icons.person_add, color: Colors.white),
              ),
              title: const Text('Добавить по номеру телефона'),
              onTap: () {
                Navigator.pop(context);
                _showAddContactDialog();
              },
            ),
            ListTile(
              leading: const CircleAvatar(
                backgroundColor: Colors.blue,
                child: Icon(Icons.qr_code_scanner, color: Colors.white),
              ),
              title: const Text('Сканировать QR-код'),
              onTap: () {
                Navigator.pop(context);
                Get.snackbar('QR-код', 'Сканирование QR-кода скоро будет доступно');
              },
            ),
            ListTile(
              leading: const CircleAvatar(
                backgroundColor: Colors.purple,
                child: Icon(Icons.contacts, color: Colors.white),
              ),
              title: const Text('Импорт из контактов'),
              onTap: () {
                Navigator.pop(context);
                Get.snackbar('Импорт', 'Импорт контактов скоро будет доступен');
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _searchContacts() {
    showSearch(
      context: context,
      delegate: ContactSearchDelegate(_contacts),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Контакты',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_add_outlined),
            onPressed: _showAddContactDialog,
          ),
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: _searchContacts,
          ),
        ],
      ),
      body: Column(
        children: [
          ListTile(
            leading: CircleAvatar(
              backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.1),
              child: const Icon(
                Icons.person_add,
                color: AppTheme.primaryColor,
              ),
            ),
            title: const Text('Новые контакты'),
            trailing: const Icon(Icons.chevron_right),
            onTap: _showNewContacts,
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView.builder(
              itemCount: _contacts.length,
              itemBuilder: (context, index) {
                final contact = _contacts[index];
                return ListTile(
                  leading: Stack(
                    children: [
                      CircleAvatar(
                        backgroundColor: AppTheme.primaryColor,
                        child: Text(
                          contact['avatar'],
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                      if (contact['isOnline'])
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: Container(
                            width: 14,
                            height: 14,
                            decoration: BoxDecoration(
                              color: AppTheme.accentColor,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                          ),
                        ),
                    ],
                  ),
                  title: Text(
                    contact['name'],
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                  subtitle: Text(
                    contact['isOnline'] ? 'в сети' : contact['phone'],
                    style: const TextStyle(fontSize: 13),
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.chat_bubble_outline),
                    onPressed: () {
                      Get.toNamed(AppRoutes.chat, arguments: contact);
                    },
                  ),
                  onTap: () => _showContactOptions(contact),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// 联系人搜索代理
class ContactSearchDelegate extends SearchDelegate {
  final List<Map<String, dynamic>> contacts;

  ContactSearchDelegate(this.contacts);

  @override
  List<Widget> buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear),
        onPressed: () => query = '',
      ),
    ];
  }

  @override
  Widget buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () => close(context, null),
    );
  }

  @override
  Widget buildResults(BuildContext context) => buildSuggestions(context);

  @override
  Widget buildSuggestions(BuildContext context) {
    final results = contacts.where((c) =>
      c['name'].toString().toLowerCase().contains(query.toLowerCase()) ||
      c['phone'].toString().contains(query)
    ).toList();

    if (results.isEmpty) {
      return const Center(child: Text('Контакты не найдены'));
    }

    return ListView.builder(
      itemCount: results.length,
      itemBuilder: (context, index) {
        final contact = results[index];
        return ListTile(
          leading: CircleAvatar(
            backgroundColor: AppTheme.primaryColor,
            child: Text(contact['avatar'], style: const TextStyle(color: Colors.white)),
          ),
          title: Text(contact['name']),
          subtitle: Text(contact['phone']),
          onTap: () {
            close(context, null);
            Get.toNamed(AppRoutes.chat, arguments: contact);
          },
        );
      },
    );
  }
}
