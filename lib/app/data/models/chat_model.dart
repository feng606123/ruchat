import 'message_model.dart';
import 'user_model.dart';

enum ChatType {
  individual,
  group,
  channel,
}

class ChatModel {
  final String chatId;
  final ChatType type;
  final String? name;
  final String? avatarUrl;
  final List<String> participantIds;
  final MessageModel? lastMessage;
  final int unreadCount;
  final DateTime updatedAt;
  final UserModel? otherUser;
  final bool isPinned;
  final bool isMuted;

  ChatModel({
    required this.chatId,
    required this.type,
    this.name,
    this.avatarUrl,
    required this.participantIds,
    this.lastMessage,
    this.unreadCount = 0,
    required this.updatedAt,
    this.otherUser,
    this.isPinned = false,
    this.isMuted = false,
  });

  // 从后端 API 格式解析
  factory ChatModel.fromMap(Map<String, dynamic> json) {
    return ChatModel(
      chatId: json['chatId'] ?? '',
      type: ChatType.individual,
      name: json['otherUser']?['nickname'],
      avatarUrl: json['otherUser']?['avatar'],
      participantIds: [],
      lastMessage: json['lastMessage'] != null 
        ? MessageModel.fromJson(json['lastMessage']) 
        : null,
      unreadCount: 0,
      updatedAt: json['updatedAt'] != null 
        ? DateTime.parse(json['updatedAt']) 
        : DateTime.now(),
      otherUser: json['otherUser'] != null
        ? UserModel.fromJson(json['otherUser'])
        : null,
    );
  }

  factory ChatModel.fromJson(Map<String, dynamic> json) {
    return ChatModel(
      chatId: json['chatId'] ?? json['id'] ?? '',
      type: ChatType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => ChatType.individual,
      ),
      name: json['name'],
      avatarUrl: json['avatarUrl'],
      participantIds: List<String>.from(json['participantIds'] ?? []),
      lastMessage: json['lastMessage'] != null 
        ? MessageModel.fromJson(json['lastMessage']) 
        : null,
      unreadCount: json['unreadCount'] ?? 0,
      updatedAt: json['updatedAt'] != null 
        ? DateTime.parse(json['updatedAt']) 
        : DateTime.now(),
      isPinned: json['isPinned'] ?? false,
      isMuted: json['isMuted'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.name,
      'name': name,
      'avatarUrl': avatarUrl,
      'participantIds': participantIds,
      'lastMessage': lastMessage?.toJson(),
      'unreadCount': unreadCount,
      'updatedAt': updatedAt.toIso8601String(),
      'isPinned': isPinned,
      'isMuted': isMuted,
    };
  }

  ChatModel copyWith({
    String? chatId,
    ChatType? type,
    String? name,
    String? avatarUrl,
    List<String>? participantIds,
    MessageModel? lastMessage,
    int? unreadCount,
    DateTime? updatedAt,
    UserModel? otherUser,
    bool? isPinned,
    bool? isMuted,
  }) {
    return ChatModel(
      chatId: chatId ?? this.chatId,
      type: type ?? this.type,
      name: name ?? this.name,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      participantIds: participantIds ?? this.participantIds,
      lastMessage: lastMessage ?? this.lastMessage,
      unreadCount: unreadCount ?? this.unreadCount,
      updatedAt: updatedAt ?? this.updatedAt,
      otherUser: otherUser ?? this.otherUser,
      isPinned: isPinned ?? this.isPinned,
      isMuted: isMuted ?? this.isMuted,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'chatId': chatId,
      'type': type.name,
      'name': name,
      'avatarUrl': avatarUrl,
      'participantIds': participantIds,
      'lastMessage': lastMessage?.toJson(),
      'unreadCount': unreadCount,
      'updatedAt': updatedAt.toIso8601String(),
      'isPinned': isPinned,
      'isMuted': isMuted,
    };
  }
}
