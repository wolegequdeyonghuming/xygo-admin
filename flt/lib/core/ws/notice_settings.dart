import 'package:shared_preferences/shared_preferences.dart';

/// 消息通知开关：关掉后不连 WebSocket，不弹提示
class NoticeSettings {
  static const _key = 'notice_enabled';

  static Future<bool> get enabled async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_key) ?? true;
  }

  static Future<void> setEnabled(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, value);
  }
}
