import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router.dart';
import '../../app/theme.dart';
import '../../core/api/order_api.dart';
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
  bool _loading = false;
  bool _obscure = true;

  @override
  void dispose() {
    _account.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await orderApi.login(_account.text.trim(), _password.text);
      ref.read(permissionProvider.notifier).reset();
      await ref.read(permissionProvider.notifier).load();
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
                const Center(child: Text('欢迎回来', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: AppTheme.text))),
                const SizedBox(height: 6),
                const SizedBox(height: 6),
                const Center(child: Text('登录后开始今天的跑单', style: TextStyle(fontSize: 14, color: AppTheme.subText))),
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
                const SizedBox(height: 28),
                const Text('企业内部使用，账号由管理员分配', textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: Color(0xFFAEB4BF))),
              ],
            ),
          ),
        ),
      ),
    );
  }
}