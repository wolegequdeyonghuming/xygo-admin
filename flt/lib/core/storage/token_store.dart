import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// 登录态存储：只存 token 与用户信息，不存业务数据。
class TokenStore {
  static const _tokenKey = 'access_token';
  static const _refreshKey = 'refresh_token';
  static const _userKey = 'user_info';

  static String? _token;
  static String? _refresh;
  static Map<String, dynamic>? _user;

  static String? get token => _token;
  static String? get refreshToken => _refresh;
  static Map<String, dynamic>? get user => _user;

  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString(_tokenKey);
    _refresh = prefs.getString(_refreshKey);
    final raw = prefs.getString(_userKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        _user = jsonDecode(raw) as Map<String, dynamic>;
      } catch (_) {
        _user = null;
      }
    }
  }

  static Future<void> save({
    required String token,
    String? refreshToken,
    Map<String, dynamic>? user,
  }) async {
    _token = token;
    _refresh = refreshToken;
    _user = user;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    if (refreshToken != null) {
      await prefs.setString(_refreshKey, refreshToken);
    }
    if (user != null) {
      await prefs.setString(_userKey, jsonEncode(user));
    }
  }

  static Future<void> clear() async {
    _token = null;
    _refresh = null;
    _user = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_refreshKey);
    await prefs.remove(_userKey);
  }

  /// 解析 JWT 的 exp，判断是否过期；解析不了按未过期处理。
  static bool get isExpired {
    final t = _token;
    if (t == null || t.isEmpty) return true;
    final parts = t.split('.');
    if (parts.length != 3) return false;
    try {
      final payload = jsonDecode(utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))));
      final exp = payload['exp'];
      if (exp is int) {
        return DateTime.now().millisecondsSinceEpoch >= exp * 1000;
      }
    } catch (_) {
      return false;
    }
    return false;
  }
}
