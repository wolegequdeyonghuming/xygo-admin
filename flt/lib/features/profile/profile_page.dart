import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router.dart';
import '../../core/api/order_api.dart';
import '../../core/config/app_config.dart';
import '../../core/perms/permission_controller.dart';
import '../../core/storage/token_store.dart';

/// 我的
class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  String _server = '';

  @override
  void initState() {
    super.initState();
    AppConfig.load().then((cfg) {
      if (mounted) setState(() => _server = cfg.baseUrl);
    });
  }

  Future<void> _logout() async {
    await orderApi.logout();
    ref.read(permissionProvider.notifier).reset();
    if (!mounted) return;
    context.go(Routes.login);
  }

  Future<void> _editServer() async {
    final controller = TextEditingController(text: _server);
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('服务器地址'),
        content: TextField(controller: controller, decoration: const InputDecoration(hintText: 'http://IP:端口/admin')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('取消')),
          FilledButton(onPressed: () => Navigator.pop(context, controller.text.trim()), child: const Text('保存')),
        ],
      ),
    );
    if (result == null || result.isEmpty) return;
    await AppConfig.save(result);
    setState(() => _server = result);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('已保存，下次启动生效')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = TokenStore.user ?? const <String, dynamic>{};
    final name = "${user['nickname'] ?? user['username'] ?? '未登录'}";
    return Scaffold(
      appBar: AppBar(title: const Text('我的')),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(radius: 26, child: Text(name.isEmpty ? '?' : name.characters.first)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 2),
                        Text("${user['username'] ?? ''}", style: const TextStyle(fontSize: 12, color: Color(0xFF9096A0))),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                ListTile(leading: const Icon(Icons.lock_outline), title: const Text('修改密码'), trailing: const Icon(Icons.chevron_right), onTap: () => _changePassword()),
                const Divider(height: 1),
                ListTile(leading: const Icon(Icons.dns_outlined), title: const Text('服务器地址'), subtitle: Text(_server), trailing: const Icon(Icons.chevron_right), onTap: _editServer),
                const Divider(height: 1),
                ListTile(leading: const Icon(Icons.system_update_outlined), title: const Text('检查更新'), subtitle: const Text('当前 1.0.0'), trailing: const Icon(Icons.chevron_right), onTap: _checkUpdate),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(leading: const Icon(Icons.logout, color: Color(0xFFE5484D)), title: const Text('退出登录', style: TextStyle(color: Color(0xFFE5484D))), onTap: _logout),
          ),
        ],
      ),
    );
  }

  Future<void> _checkUpdate() async {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('已是最新版本')));
  }

  Future<void> _changePassword() async {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('修改密码待接入')));
  }
}
