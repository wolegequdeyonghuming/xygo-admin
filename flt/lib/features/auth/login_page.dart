import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router.dart';
import '../../app/theme.dart';
import '../../core/api/order_api.dart';
import '../../core/http/api_client.dart';
import '../../core/http/api_exception.dart';
import '../../core/ws/notice_socket.dart';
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
  bool _loading = false;
  bool _obscure = true;
  String _siteName = '跑单系统';
  String _siteSubtitle = '';

  @override
  void initState() {
    super.initState();
    _loadSite();
  }

  @override
  void dispose() {
    _account.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _loadSite() async {
    try {
      final base = apiClient.raw.options.baseUrl.replaceAll(RegExp('/admin\$'), '');
      final res = await Dio().get('$base/site/index');
      final data = res.data?['data'];
      if (data != null && mounted) {
        setState(() {
          _siteName = data['siteName']?.toString() ?? _siteName;
          _siteSubtitle = data['siteSubtitle']?.toString() ?? '';
        });
      }
    } catch (_) {
      // 站点信息拿不到就用默认
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await orderApi.login(_account.text.trim(), _password.text);
      ref.read(permissionProvider.notifier).reset();
      await ref.read(permissionProvider.notifier).load();
      NoticeSocketController.start();
      if (!mounted) return;
      context.go(Routes.home);
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('登录失败，请检查网络')));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 72, 24, 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: Image.asset('assets/images/logo.webp', width: 72, height: 72, fit: BoxFit.cover),
                  ),
                ),
                const SizedBox(height: 26),
                Center(
                  child: Text(
                    _siteName,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppTheme.text),
                  ),
                ),
                if (_siteSubtitle.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Center(child: Text(_siteSubtitle, style: const TextStyle(fontSize: 14, color: AppTheme.subText))),
                ],
                const SizedBox(height: 36),
                TextFormField(
                  controller: _account,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(labelText: '账号', prefixIcon: Icon(Icons.person_outline, size: 20)),
                  validator: (v) => (v == null || v.trim().isEmpty) ? '请输入账号' : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _password,
                  obscureText: _obscure,
                  textInputAction: TextInputAction.done,
                  decoration: InputDecoration(
                    labelText: '密码',
                    prefixIcon: const Icon(Icons.lock_outline, size: 20),
                    suffixIcon: IconButton(
                      icon: Icon(_obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 20),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                  ),
                  validator: (v) => (v == null || v.isEmpty) ? '请输入密码' : null,
                  onFieldSubmitted: (_) => _submit(),
                ),
                const SizedBox(height: 28),
                FilledButton(
                  onPressed: _loading ? null : _submit,
                  child: _loading
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Text('登录'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}