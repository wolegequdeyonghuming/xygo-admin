import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router.dart';
import '../../core/api/order_api.dart';
import '../../core/config/app_config.dart';
import '../../core/http/api_client.dart';
import '../../core/http/api_exception.dart';
import '../../core/perms/permission_controller.dart';

/// 登录页
class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _account = TextEditingController();
  final _password = TextEditingController();
  late final TextEditingController _server =
      TextEditingController(text: AppConfig.defaultBaseUrl);

  bool _loading = false;
  bool _showServer = false;

  @override
  void initState() {
    super.initState();
    AppConfig.load().then((cfg) {
      if (mounted) setState(() => _server.text = cfg.baseUrl);
    });
  }

  @override
  void dispose() {
    _account.dispose();
    _password.dispose();
    _server.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final baseUrl = _server.text.trim();
      await AppConfig.save(baseUrl);
      if (baseUrl.isNotEmpty) {
        apiClient.setBaseUrl(baseUrl);
      }
      await orderApi.login(_account.text.trim(), _password.text);
      ref.read(permissionProvider.notifier).reset();
      await ref.read(permissionProvider.notifier).load();
      if (!mounted) return;
      context.go(Routes.home);
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('登录失败，请检查网络和服务器地址')));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 64, 24, 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('跑单', style: TextStyle(fontSize: 32, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                const Text('订单跑单系统', style: TextStyle(color: Color(0xFF9096A0))),
                const SizedBox(height: 40),
                TextFormField(
                  controller: _account,
                  decoration: const InputDecoration(labelText: '账号', prefixIcon: Icon(Icons.person_outline)),
                  validator: (v) => (v == null || v.trim().isEmpty) ? '请输入账号' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _password,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: '密码', prefixIcon: Icon(Icons.lock_outline)),
                  validator: (v) => (v == null || v.isEmpty) ? '请输入密码' : null,
                  onFieldSubmitted: (_) => _submit(),
                ),
                const SizedBox(height: 12),
                TextButton.icon(
                  onPressed: () => setState(() => _showServer = !_showServer),
                  icon: const Icon(Icons.settings_outlined, size: 18),
                  label: const Text('服务器设置'),
                ),
                if (_showServer)
                  TextFormField(
                    controller: _server,
                    keyboardType: TextInputType.url,
                    decoration: const InputDecoration(labelText: '服务器地址', helperText: '例如 http://192.168.1.10:4096/admin'),
                  ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _loading ? null : _submit,
                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                  child: _loading
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Text('登录'),
                ),
                const SizedBox(height: 24),
                const Text('企业内部使用，账号由管理员分配', textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: Color(0xFFB0B5BE))),
              ],
            ),
          ),
        ),
      ),
    );
  }
}