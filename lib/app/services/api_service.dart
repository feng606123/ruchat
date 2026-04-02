import 'package:http/http.dart' as http;
import 'dart:convert';

// 后端服务器地址
const String baseUrl = 'http://localhost:3001';

// API 服务类
class ApiService {
  static final ApiService _instance = ApiService._();
  factory ApiService() => _instance;
  ApiService._();

  String? _token;
  String? _userId;

  // 设置 Token
  void setToken(String token) {
    _token = token;
  }

  void setUserId(String userId) {
    _userId = userId;
  }

  String? get token => _token;
  String? get userId => _userId;

  // 获取 headers
  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    if (_token != null) 'Authorization': 'Bearer $_token',
  };

  // ============ 认证接口 ============

  // 用户注册
  Future<Map<String, dynamic>> register({
    required String phone,
    required String password,
    String? email,
    String? nickname,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/auth/register'),
      headers: _headers,
      body: jsonEncode({
        'phone': phone,
        'password': password,
        'email': email,
        'nickname': nickname,
      }),
    );
    final data = jsonDecode(response.body);
    if (data['success'] == true && data['data']?['token'] != null) {
      setToken(data['data']['token']);
      setUserId(data['data']['user']['id']);
    }
    return data;
  }

  // 用户登录
  Future<Map<String, dynamic>> login({
    required String phone,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/auth/login'),
      headers: _headers,
      body: jsonEncode({
        'phone': phone,
        'password': password,
      }),
    );
    final data = jsonDecode(response.body);
    if (data['success'] == true && data['data']?['token'] != null) {
      setToken(data['data']['token']);
      setUserId(data['data']['user']['id']);
    }
    return data;
  }

  // 获取当前用户信息
  Future<Map<String, dynamic>> getMe() async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/auth/me'),
      headers: _headers,
    );
    return jsonDecode(response.body);
  }

  // ============ 聊天接口 ============

  // 发送消息
  Future<Map<String, dynamic>> sendMessage({
    required String receiverId,
    required String content,
    String type = 'text',
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/chat/send'),
      headers: _headers,
      body: jsonEncode({
        'senderId': _userId,
        'receiverId': receiverId,
        'content': content,
        'type': type,
      }),
    );
    return jsonDecode(response.body);
  }

  // 获取聊天记录
  Future<Map<String, dynamic>> getChatHistory(String chatId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/chat/history/$chatId'),
      headers: _headers,
    );
    return jsonDecode(response.body);
  }

  // 获取对话列表
  Future<Map<String, dynamic>> getConversations() async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/chat/conversations/$_userId'),
      headers: _headers,
    );
    return jsonDecode(response.body);
  }

  // ============ 好友接口 ============

  // 添加好友
  Future<Map<String, dynamic>> addFriend(String friendId) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/friends/add'),
      headers: _headers,
      body: jsonEncode({
        'userId': _userId,
        'friendId': friendId,
      }),
    );
    return jsonDecode(response.body);
  }

  // 获取好友列表
  Future<Map<String, dynamic>> getFriends() async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/friends/list/$_userId'),
      headers: _headers,
    );
    return jsonDecode(response.body);
  }

  // 删除好友
  Future<Map<String, dynamic>> deleteFriend(String friendId) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/api/friends/delete'),
      headers: _headers,
      body: jsonEncode({
        'userId': _userId,
        'friendId': friendId,
      }),
    );
    return jsonDecode(response.body);
  }

  // 搜索用户
  Future<Map<String, dynamic>> searchUsers(String query) async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/friends/search/$_userId/$query'),
      headers: _headers,
    );
    return jsonDecode(response.body);
  }

  // 获取用户信息
  Future<Map<String, dynamic>> getUserProfile(String userId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/friends/profile/$userId'),
      headers: _headers,
    );
    return jsonDecode(response.body);
  }
}