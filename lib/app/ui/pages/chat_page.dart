import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../theme/app_theme.dart';
import '../../data/models/message_model.dart';
import '../../services/api_service.dart';
import '../../services/storage_service.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _focusNode = FocusNode();
  final ApiService _api = ApiService();
  final StorageService _storage = StorageService();
  
  String _chatName = 'Чат';
  String? _chatId;
  String? _receiverId;
  bool _isOnline = false;
  bool _isLoading = false;
  List<MessageModel> _messages = [];
  IO.Socket? _socket;

  @override
  void initState() {
    super.initState();
    final args = Get.arguments;
    if (args != null && args is Map) {
      _chatName = args['name'] ?? 'Чат';
      _chatId = args['chatId'];
      _receiverId = args['userId'];
    }
    _connectSocket();
    _loadMessages();
  }

  // 连接 WebSocket
  void _connectSocket() {
    final userId = _storage.getUserId();
    if (userId == null) return;

    print('正在连接 WebSocket，用户 ID: $userId');

    _socket = IO.io('http://localhost:3001', <String, dynamic>{
      'transports': ['websocket', 'polling'],
      'autoConnect': true,
      'reconnection': true,
      'reconnectionAttempts': 5,
      'reconnectionDelay': 1000,
    });

    _socket?.onConnect((_) {
      print('✅ WebSocket 已连接');
      _socket?.emit('join-chat', userId);
      setState(() => _isOnline = true);
    });

    _socket?.onConnectError((error) {
      print('❌ WebSocket 连接错误: $error');
    });

    _socket?.onError((error) {
      print('❌ WebSocket 错误: $error');
    });

    _socket?.on('receive-message', (data) {
      print('📩 收到新消息：$data');
      if (mounted) {
        setState(() {
          _messages.add(MessageModel.fromJson(data));
        });
        _scrollToBottom();
      }
    });

    _socket?.onDisconnect((_) {
      print('⚠️ WebSocket 断开');
      setState(() => _isOnline = false);
    });
  }

  // 加载聊天记录
  Future<void> _loadMessages() async {
    if (_chatId == null) return;
    
    setState(() => _isLoading = true);
    try {
      final result = await _api.getChatHistory(_chatId!);
      if (result['success'] == true) {
        setState(() {
          _messages = (result['data'] as List)
              .map((item) => MessageModel.fromJson(item))
              .toList();
        });
        _scrollToBottom();
      }
    } catch (e) {
      print('加载消息失败：$e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // 滚动到底部
  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _socket?.disconnect();
    _socket?.dispose();
    _messageController.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _sendMessage() async {
    if (_messageController.text.trim().isEmpty || _receiverId == null) return;
    
    final content = _messageController.text.trim();
    _messageController.clear();
    _focusNode.requestFocus();

    // 乐观更新 UI
    final tempMessage = MessageModel(
      id: 'temp_${DateTime.now().millisecondsSinceEpoch}',
      chatId: _chatId ?? '',
      senderId: _storage.getUserId() ?? 'me',
      content: content,
      type: MessageType.text,
      status: MessageStatus.sending,
      timestamp: DateTime.now(),
    );
    
    setState(() {
      _messages.add(tempMessage);
    });
    _scrollToBottom();

    // 发送到后端
    try {
      final result = await _api.sendMessage(
        receiverId: _receiverId!,
        content: content,
        type: 'text',
      );

      if (result['success'] == true && mounted) {
        setState(() {
          final idx = _messages.indexWhere((m) => m.id == tempMessage.id);
          if (idx != -1) {
            _messages[idx] = MessageModel.fromJson(result['data']);
          }
        });

        // 通过 WebSocket 发送
        _socket?.emit('send-message', {
          'receiverId': _receiverId,
          'message': result['data'],
        });
      }
    } catch (e) {
      print('发送消息失败：$e');
      if (mounted) {
        Get.snackbar(
          'Ошибка',
          'Не удалось отправить сообщение',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    }
  }

  void _showAttachmentMenu() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Отправить',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildQuickAction(Icons.photo, 'Галерея', () {
                  Navigator.pop(context);
                  _showComingSoon('Фото');
                }),
                _buildQuickAction(Icons.camera_alt, 'Камера', () {
                  Navigator.pop(context);
                  _showComingSoon('Камера');
                }),
                _buildQuickAction(Icons.location_on, 'Место', () {
                  Navigator.pop(context);
                  _showComingSoon('Место');
                }),
                _buildQuickAction(Icons.contact_phone, 'Контакт', () {
                  Navigator.pop(context);
                  _showComingSoon('Контакт');
                }),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildQuickAction(Icons.insert_drive_file, 'Файл', () {
                  Navigator.pop(context);
                  _showComingSoon('Файл');
                }),
                _buildQuickAction(Icons.audiotrack, 'Голос', () {
                  Navigator.pop(context);
                  _showComingSoon('Голос');
                }),
                _buildQuickAction(Icons.gif, 'GIF', () {
                  Navigator.pop(context);
                  _showComingSoon('GIF');
                }),
                _buildQuickAction(Icons.sticky_note_2, 'На заметку', () {
                  Navigator.pop(context);
                  _showComingSoon('На заметку');
                }),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickAction(IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.1),
              child: Icon(icon, color: AppTheme.primaryColor),
            ),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }

  void _showComingSoon(String feature) {
    Get.snackbar(
      'Скоро',
      '$feature будет добавлена в ближайшем обновлении',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppTheme.primaryColor,
      colorText: Colors.white,
      duration: const Duration(seconds: 2),
    );
  }

  void _showMoreOptions() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.person_search),
              title: const Text('Информация о пользователе'),
              onTap: () {
                Navigator.pop(context);
                _showUserInfo();
              },
            ),
            ListTile(
              leading: const Icon(Icons.search),
              title: const Text('Поиск в чате'),
              onTap: () {
                Navigator.pop(context);
                _showComingSoon('Поиск');
              },
            ),
            ListTile(
              leading: const Icon(Icons.notifications_off),
              title: const Text('Отключить уведомления'),
              onTap: () {
                Navigator.pop(context);
                Get.snackbar('Уведомления', 'Уведомления отключены для этого чата');
              },
            ),
            ListTile(
              leading: const Icon(Icons.block),
              title: const Text('Заблокировать пользователя'),
              onTap: () {
                Navigator.pop(context);
                _showBlockDialog();
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text('Удалить чат', style: TextStyle(color: Colors.red)),
              onTap: () {
                Navigator.pop(context);
                _showDeleteChatDialog();
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showUserInfo() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            const CircleAvatar(
              radius: 30,
              backgroundColor: AppTheme.primaryColor,
              child: Icon(Icons.person, size: 30, color: Colors.white),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_chatName),
                  Text(
                    _isOnline ? 'в сети' : 'был(а) недавно',
                    style: const TextStyle(fontSize: 14, color: AppTheme.textSecondary),
                  ),
                ],
              ),
            ),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Номер: +7 (999) 123-45-67'),
            SizedBox(height: 8),
            Text('Последний визит: сегодня'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Закрыть'),
          ),
        ],
      ),
    );
  }

  void _showBlockDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Заблокировать?'),
        content: Text('Вы хотите заблокировать $_chatName?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              Navigator.pop(context);
              Get.snackbar('Заблокирован', 'Пользователь $_chatName заблокирован');
            },
            child: const Text('Заблокировать'),
          ),
        ],
      ),
    );
  }

  void _showDeleteChatDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Удалить чат?'),
        content: const Text('Все сообщения будут удалены. Это действие нельзя отменить.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              Navigator.pop(context);
              Get.back();
              Get.snackbar('Удалено', 'Чат удалён');
            },
            child: const Text('Удалить'),
          ),
        ],
      ),
    );
  }

  void _startCall(bool isVideo) {
    Get.snackbar(
      isVideo ? 'Видеозвонок' : 'Звонок',
      'Функция звонков будет добавлена в ближайшем обновлении',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppTheme.primaryColor,
      colorText: Colors.white,
    );
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    if (time.day == now.day) {
      return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
    }
    return '${time.day}.${time.month}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.2),
              child: Text(
                _chatName.substring(0, 1).toUpperCase(),
                style: const TextStyle(fontSize: 16),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _chatName,
                    style: const TextStyle(fontSize: 16),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    _isOnline ? 'в сети' : 'офлайн',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.call),
            onPressed: () => _startCall(false),
          ),
          IconButton(
            icon: const Icon(Icons.videocam),
            onPressed: () => _startCall(true),
          ),
          IconButton(
            icon: const Icon(Icons.more_vert),
            onPressed: _showMoreOptions,
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: _isLoading && _messages.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : _messages.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.chat_bubble_outline, size: 80, color: AppTheme.textSecondary),
                            const SizedBox(height: 16),
                            Text(
                              'Нет сообщений',
                              style: TextStyle(fontSize: 18, color: AppTheme.textSecondary),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Отправьте первое сообщение!',
                              style: TextStyle(color: AppTheme.textSecondary),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        itemCount: _messages.length,
                        itemBuilder: (context, index) {
                          final message = _messages[index];
                          final myUserId = _storage.getUserId();
                          final isMe = message.senderId == myUserId;
                          return _buildMessageBubble(message, isMe);
                        },
                      ),
          ),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: SafeArea(
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.add_circle_outline),
                    color: AppTheme.primaryColor,
                    onPressed: _showAttachmentMenu,
                  ),
                  Expanded(
                    child: Container(
                      constraints: const BoxConstraints(maxHeight: 120),
                      child: TextField(
                        controller: _messageController,
                        focusNode: _focusNode,
                        maxLines: null,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: InputDecoration(
                          hintText: 'Введите сообщение...',
                          filled: true,
                          fillColor: const Color(0xFFF7F8FA),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                        ),
                        onSubmitted: (_) => _sendMessage(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    decoration: const BoxDecoration(
                      color: AppTheme.primaryColor,
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.send, size: 20),
                      color: Colors.white,
                      onPressed: _sendMessage,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(MessageModel message, bool isMe) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        decoration: BoxDecoration(
          color: isMe ? AppTheme.chatBubbleMe : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(isMe ? 18 : 4),
            bottomRight: Radius.circular(isMe ? 4 : 18),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 5,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              message.content,
              style: const TextStyle(fontSize: 15),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _formatTime(message.timestamp),
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppTheme.textSecondary,
                  ),
                ),
                if (isMe) ...[
                  const SizedBox(width: 4),
                  Icon(
                    message.status == MessageStatus.read
                      ? Icons.done_all
                      : message.status == MessageStatus.delivered
                        ? Icons.done_all
                        : Icons.done,
                    size: 14,
                    color: message.status == MessageStatus.read
                      ? AppTheme.primaryColor
                      : AppTheme.textSecondary,
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
