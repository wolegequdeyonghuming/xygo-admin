import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../app/router.dart';
import '../../app/theme.dart';
import '../../core/api/order_api.dart';
import '../../core/perms/permission_controller.dart';
import '../../core/http/api_exception.dart';
import '../../core/update/app_updater.dart';
import '../../core/ws/notice_settings.dart';
import '../../core/ws/notice_socket.dart';
import '../../core/storage/token_store.dart';

/// 我的
class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  bool _noticeOn = true;
  String _versionName = '';
  int _versionCode = 0;

  @override
  void initState() {
    super.initState();
    NoticeSettings.enabled.then((v) {
      if (mounted) setState(() => _noticeOn = v);
    }).catchError((_) {});
    PackageInfo.fromPlatform().then((info) {
      if (mounted) {
        setState(() {
          _versionName = info.version;
          _versionCode = int.tryParse(info.buildNumber) ?? 0;
        });
      }
    }).catchError((_) {});
  }

  Future<void> _checkUpdate() async {
    try {
      final info = await orderApi.checkUpdate(_versionCode);
      if (info == null) {
        _toast('已是最新版本');
        return;
      }
      if (!mounted) return;
      final ok = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('发现新版本'),
          content: Text('版本 ${info.versionName}\n${info.changelog.isEmpty ? '' : '更新说明：${info.changelog}'}'),
          actions: [
            if (!info.forceUpdate) TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('稍后')),
            FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('立即更新')),
          ],
        ),
      );
      if (ok == true) {
        _toast('正在下载安装包');
        await AppUpdater.install(info);
      }
    } on ApiException catch (e) {
      _toast(e.message);
    } catch (_) {
      _toast('检查更新失败');
    }
  }

  Future<void> _logout() async {
    await orderApi.logout();
    ref.read(permissionProvider.notifier).reset();
    if (!mounted) return;
    context.go(Routes.login);
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = ref.watch(permissionProvider).maybeWhen(data: (p) => p.isAdmin, orElse: () => false);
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
            _item(Icons.system_update_outlined, '检查更新', subtitle: '当前 ${_versionName.isEmpty ? '1.0.1' : _versionName}', onTap: _checkUpdate),
            if (isAdmin)
              _item(Icons.delete_outline, '已删除订单', subtitle: '仅管理员可见', onTap: () => context.push('/order/deleted/list')),
            SwitchListTile(
              secondary: const Icon(Icons.notifications_none, size: 21, color: AppTheme.text),
              title: const Text('消息通知', style: TextStyle(fontSize: 14.5)),
              subtitle: const Text('关闭后不再实时接收新消息', style: TextStyle(fontSize: 12, color: AppTheme.subText)),
              value: _noticeOn,
              onChanged: (v) async {
                await NoticeSettings.setEnabled(v);
                setState(() => _noticeOn = v);
                if (v) {
                  await NoticeSocketController.start();
                } else {
                  NoticeSocketController.stop();
                }
              },
            ),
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