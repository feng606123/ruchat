import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../theme/app_theme.dart';
import '../../routes/app_routes.dart';
import '../../services/api_service.dart';
import '../../services/storage_service.dart';

class MessagesTab extends StatefulWidget {
  const MessagesTab({super.key});

  @override
  State<MessagesTab> createState() => _MessagesTabState();
}

class _MessagesTabState extends State<MessagesTab> {
  final ApiService _api = ApiService();
  final StorageService _storage = StorageService();
  
  bool _isLoading = false;
  List<Map<String, dynamic>> _chats = [];

  @override
  void initState() {
    super.initState();
    _loadChats();
  }

  // 加载聊天列表
  Future<void> _loadChats() async {
    setState(() => _isLoading = true);
    try {
      final userId = _storage.getUserId();
      print('当前用户 ID: $userId');

      if (userId == null) {
        Get.snackbar(
          '未登录',
          '请先登录',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        Get.offAllNamed(AppRoutes.login);
        return;
      }

      final result = await _api.getConversations();
      print('获取聊天列表结果: $result');

      if (result['success'] == true) {
        final List<Map<String, dynamic>> loadedChats = [];
        for (var item in result['data'] as List) {
          final otherUser = item['otherUser'] ?? {};
          final lastMessage = item['lastMessage'] ?? {};
          loadedChats.add({
            'chatId': item['chatId'],
            'name': otherUser['nickname'] ?? 'Неизвестный',
            'avatar': (otherUser['nickname'] ?? 'C').substring(0, 1).toUpperCase(),
            'lastMessage': lastMessage['content'] ?? '',
            'userId': otherUser['id'],
            'isOnline': false,
          });
        }
        setState(() {
          _chats = loadedChats;
        });
      } else {
        print('获取聊天列表失败: ${result['message']}');
        Get.snackbar(
          '错误',
          result['message'] ?? '获取聊天列表失败',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      print('❌ 加载聊天列表异常: $e');
      Get.snackbar(
        '错误',
        '加载聊天列表失败: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // 下拉刷新
  Future<void> _onRefresh() async {
    await _loadChats();
  }

  void _showNewChatDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Новый чат'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const CircleAvatar(
                backgroundColor: AppTheme.primaryColor,
                child: Icon(Icons.person_add, color: Colors.white),
              ),
              title: const Text('Создать группу'),
              subtitle: const Text('Общение с несколькими людьми'),
              onTap: () {
                Navigator.pop(context);
                _showCreateGroupDialog();
              },
            ),
            const Divider(),
            ListTile(
              leading: const CircleAvatar(
                backgroundColor: Colors.orange,
                child: Icon(Icons.person, color: Colors.white),
              ),
              title: const Text('Выбрать из контактов'),
              subtitle: const Text('Начать чат с существующим контактом'),
              onTap: () {
                Navigator.pop(context);
                Get.toNamed(AppRoutes.contacts);
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
        ],
      ),
    );
  }

  void _showCreateGroupDialog() {
    final groupNameController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Создать группу'),
        content: TextField(
          controller: groupNameController,
          decoration: const InputDecoration(
            labelText: 'Название группы',
            hintText: 'Введите название',
            prefixIcon: Icon(Icons.group),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () {
              if (groupNameController.text.isEmpty) {
                Get.snackbar(
                  'Ошибка',
                  'Введите название группы',
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: Colors.red,
                  colorText: Colors.white,
                );
                return;
              }
              Navigator.pop(context);
              Get.snackbar(
                'Группа создана',
                'Группа "${groupNameController.text}" успешно создана',
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: AppTheme.accentColor,
                colorText: Colors.white,
              );
            },
            child: const Text('Создать'),
          ),
        ],
      ),
    );
  }

  void _showSearchDialog() {
    showSearch(
      context: context,
      delegate: ChatSearchDelegate(_chats),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Сообщения',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadChats,
          ),
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: _showSearchDialog,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _chats.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.chat_bubble_outline, size: 80, color: AppTheme.textSecondary),
                      const SizedBox(height: 16),
                      Text(
                        'Нет чатов',
                        style: TextStyle(fontSize: 18, color: AppTheme.textSecondary),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Нажмите + чтобы начать новый чат',
                        style: TextStyle(color: AppTheme.textSecondary),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _onRefresh,
                  child: ListView.builder(
                    itemCount: _chats.length,
                    itemBuilder: (context, index) {
                      final chat = _chats[index];
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: AppTheme.primaryColor,
                          child: Text(
                            chat['avatar'],
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                        title: Text(
                          chat['name'],
                          style: const TextStyle(fontWeight: FontWeight.w600),
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(
                          chat['lastMessage'],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: AppTheme.textSecondary),
                        ),
                        onTap: () {
                          Get.toNamed(AppRoutes.chat, arguments: {
                            'chatId': chat['chatId'],
                            'name': chat['name'],
                            'userId': chat['userId'],
                          });
                        },
                      );
                    },
                  ),
                ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppTheme.accentColor,
        onPressed: _showNewChatDialog,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}

// 搜索代理
class ChatSearchDelegate extends SearchDelegate {
  final List<Map<String, dynamic>> chats;

  ChatSearchDelegate(this.chats);

  @override
  List<Widget> buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear),
        onPressed: () {
          query = '';
        },
      ),
    ];
  }

  @override
  Widget buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () {
        close(context, null);
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return buildSuggestions(context);
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    final results = chats.where((chat) {
      return chat['name'].toString().toLowerCase().contains(query.toLowerCase());
    }).toList();

    if (results.isEmpty) {
      return const Center(
        child: Text('Ничего не найдено'),
      );
    }

    return ListView.builder(
      itemCount: results.length,
      itemBuilder: (context, index) {
        final chat = results[index];
        return ListTile(
          leading: CircleAvatar(
            backgroundColor: AppTheme.primaryColor,
            child: Text(chat['avatar'], style: const TextStyle(color: Colors.white)),
          ),
          title: Text(chat['name']),
          subtitle: Text(chat['lastMessage']),
          onTap: () {
            close(context, null);
            Get.toNamed(AppRoutes.chat, arguments: {
              'chatId': chat['chatId'],
              'name': chat['name'],
              'userId': chat['userId'],
            });
          },
        );
      },
    );
  }
}
