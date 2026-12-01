import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 服务器地址配置。
/// 内网只有 IP，没有域名，地址存本地，换 IP 不用重新发版。
class AppConfig {
  AppConfig(this.baseUrl);

  final String baseUrl;

  static const _key = 'server_base_url';

  /// 默认地址，首次启动用
  static const defaultBaseUrl = 'http://192.168.14.26:4096/admin';

  static Future<AppConfig> load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_key);
    return AppConfig(saved == null || saved.isEmpty ? defaultBaseUrl : saved);
  }

  static Future<void> save(String baseUrl) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, baseUrl.trim());
  }
}

final appConfigProvider = Provider<AppConfig>((ref) => AppConfig(AppConfig.defaultBaseUrl));

final appConfigInitProvider = FutureProvider<AppConfig>((ref) async {
  return AppConfig.load();
});
