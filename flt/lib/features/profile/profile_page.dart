import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router.dart';
import '../../app/theme.dart';
import '../../core/api/order_api.dart';
import '../../core/perms/permission_controller.dart';
import '../../core/storage/token_store.dart';

/// 我的
class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  Future<void> _logout() async {
    await orderApi.logout();
    ref.read(permissionProvider.notifier).reset();
    if (!mounted) return;
    context.go(Routes.login);
  }

  @override
  Widget build(BuildContext context) {
    final user = TokenStore.user ?? const <String, dynamic>{};
    final name = '${user['nickname'] ?? user['username'] ?? '未登录'}';
    return Scaffold(
      appBar: AppBar(
        title: const Text('我的'),
        bottom: PreferredSize(preferredSize: const Size.fromHeight(1), child: Container(height: 1, color: AppTheme.line)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppTheme.line)),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: AppTheme.primary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(18)),
                  child: Text(
                    name.isEmpty ? '?' : name.characters.first,
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppTheme.primary),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 4),
                      Text('${user['username'] ?? ''}', style: const TextStyle(fontSize: 12, color: AppTheme.subText)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _group([
            _item(Icons.lock_outline, '修改密码', onTap: () => context.push('/profile/password')),
            _item(Icons.system_update_outlined, '检查更新', subtitle: '当前 1.0.0', onTap: () => _toast('已是最新版本')),
            _item(Icons.delete_outline, '已删除订单', subtitle: '仅管理员可见', onTap: () => context.push('/order/deleted/list')),
          ]),
          const SizedBox(height: 12),
          _group([
            _item(Icons.info_outline, '关于', subtitle: '跑单 v1.0.0', onTap: () => _toast('企业内部使用')),
          ]),
          const SizedBox(height: 20),
          Container(
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppTheme.line)),
            child: ListTile(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              leading: const Icon(Icons.logout, color: Color(0xFFE5484D)),
              title: const Text('退出登录', style: TextStyle(color: Color(0xFFE5484D), fontWeight: FontWeight.w600)),
              onTap: _logout,
            ),
          ),
        ],
      ),
    );
  }

  void _toast(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Widget _group(List<Widget> items) {
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppTheme.line)),
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            items[i],
            if (i != items.length - 1) const Divider(height: 1, indent: 52),
          ],
        ],
      ),
    );
  }

  Widget _item(IconData icon, String title, {String? subtitle, VoidCallback? onTap}) {
    return ListTile(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      leading: Icon(icon, size: 21, color: AppTheme.text),
      title: Text(title, style: const TextStyle(fontSize: 14)),
      subtitle: subtitle == null ? null : Text(subtitle, style: const TextStyle(fontSize: 12, color: AppTheme.subText)),
      trailing: const Icon(Icons.chevron_right, size: 20, color: Color(0xFFC4CAD4)),
      onTap: onTap,
    );
  }
}