import 'package:shared_preferences/shared_preferences.dart';

// 本地存储服务
class StorageService {
  static final StorageService _instance = StorageService._();
  factory StorageService() => _instance;
  StorageService._();

  late SharedPreferences _prefs;

  // 初始化
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // Token
  static const String _tokenKey = 'auth_token';
  static const String _userIdKey = 'user_id';
  static const String _userPhoneKey = 'user_phone';
  static const String _userNicknameKey = 'user_nickname';

  // 保存登录信息
  Future<void> saveAuth({
    required String token,
    required String userId,
    String? phone,
    String? nickname,
  }) async {
    await _prefs.setString(_tokenKey, token);
    await _prefs.setString(_userIdKey, userId);
    if (phone != null) await _prefs.setString(_userPhoneKey, phone);
    if (nickname != null) await _prefs.setString(_userNicknameKey, nickname);
  }

  // 获取 Token
  String? getToken() => _prefs.getString(_tokenKey);

  // 获取 UserId
  String? getUserId() => _prefs.getString(_userIdKey);

  // 获取手机号
  String? getUserPhone() => _prefs.getString(_userPhoneKey);

  // 获取昵称
  String? getUserNickname() => _prefs.getString(_userNicknameKey);

  // 是否已登录
  bool isLoggedIn() => getToken() != null && getUserId() != null;

  // 清除登录信息
  Future<void> clearAuth() async {
    await _prefs.remove(_tokenKey);
    await _prefs.remove(_userIdKey);
    await _prefs.remove(_userPhoneKey);
    await _prefs.remove(_userNicknameKey);
  }
}