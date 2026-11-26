import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../core/api/order_api.dart';
import '../../core/http/api_exception.dart';

/// 录单
class RecordPage extends StatefulWidget {
  const RecordPage({super.key});

  @override
  State<RecordPage> createState() => _RecordPageState();
}

class _RecordPageState extends State<RecordPage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _address = TextEditingController();
  final _business = TextEditingController();
  final _available = TextEditingController();
  final _remark = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _address.dispose();
    _business.dispose();
    _available.dispose();
    _remark.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);
    try {
      await orderApi.saveRecord({
        'customerName': _name.text.trim(),
        'contactPhone': _phone.text.trim(),
        'installAddress': _address.text.trim(),
        'businessType': _business.text.trim(),
        'availableTimeDesc': _available.text.trim(),
        'remark': _remark.text.trim(),
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('已录单')));
      context.pop(true);
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('提交失败，请重试')));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('录单'),
        bottom: PreferredSize(preferredSize: const Size.fromHeight(1), child: Container(height: 1, color: AppTheme.line)),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _label('客户信息'),
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(labelText: '客户姓名'),
              validator: (v) => (v == null || v.trim().isEmpty) ? '请输入客户姓名' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: '联系电话'),
              validator: (v) => (v == null || v.trim().isEmpty) ? '请输入联系电话' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(controller: _address, decoration: const InputDecoration(labelText: '安装地址')),
            const SizedBox(height: 20),
            _label('预约信息'),
            TextFormField(controller: _business, decoration: const InputDecoration(labelText: '预约业务')),
            const SizedBox(height: 12),
            TextFormField(controller: _available, decoration: const InputDecoration(labelText: '可联系时间', hintText: '例如 09:00-18:00')),
            const SizedBox(height: 20),
            _label('备注'),
            TextField(controller: _remark, maxLines: 3, maxLength: 255, decoration: const InputDecoration(hintText: '选填')),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _submitting ? null : _submit,
              child: _submitting ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('保存'),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Container(width: 3, height: 14, decoration: BoxDecoration(color: AppTheme.primary, borderRadius: BorderRadius.circular(2))),
          const SizedBox(width: 8),
          Text(text, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
