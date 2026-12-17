import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/refresh/refresh_bus.dart';
import '../../app/theme.dart';
import '../../core/api/order_api.dart';
import '../../core/http/api_client.dart';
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
  final _expiry = TextEditingController();
  final _primaryTel = TextEditingController();
  final _remark = TextEditingController();
  List<({int value, String label})> _areas = const [];
  int? _area;
  DateTime? _scheduleDate;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _loadAreas();
  }

  Future<void> _loadAreas() async {
    try {
      final base = apiClient.raw.options.baseUrl.replaceAll(RegExp(r'/admin$'), '');
      final res = await Dio().get('$base/site/dict/data', queryParameters: {'type': 'area'});
      final list = (res.data?['data']?['list'] as List?) ?? const [];
      if (mounted) {
        setState(() {
          _areas = list.map((e) => (
                value: int.tryParse('${e['value']}') ?? 0,
                label: '${e['label']}',
              )).toList();
        });
      }
    } catch (_) {
      // 区县拿不到就用默认空
    }
  }

  Future<void> _pickSchedule() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _scheduleDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (d != null) setState(() => _scheduleDate = d);
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _address.dispose();
    _business.dispose();
    _available.dispose();
    _expiry.dispose();
    _primaryTel.dispose();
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
        'area': _area ?? 0,
        'installAddress': _address.text.trim(),
        'businessType': _business.text.trim(),
        'availableTimeDesc': _available.text.trim(),
        if (_scheduleDate != null) 'scheduleDate': DateFormat('yyyy-MM-dd HH:mm:ss').format(_scheduleDate!),
        'expiryDate': _expiry.text.trim(),
        'primaryTelNo': _primaryTel.text.trim(),
        'remark': _remark.text.trim(),
      });
      if (!mounted) return;
      refreshBus.notifyDataChanged();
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
            DropdownButtonFormField<int?>(
              value: _area,
              items: [
                const DropdownMenuItem<int?>(value: null, child: Text('请选择区县')),
                ..._areas.map((a) => DropdownMenuItem(value: a.value, child: Text(a.label))),
              ],
              onChanged: (v) => setState(() => _area = v),
              decoration: const InputDecoration(labelText: '区县'),
            ),
            const SizedBox(height: 12),
            TextFormField(controller: _address, decoration: const InputDecoration(labelText: '安装地址')),
            const SizedBox(height: 12),
            InkWell(
              onTap: _pickSchedule,
              child: InputDecorator(
                decoration: const InputDecoration(labelText: '排单日期', suffixIcon: Icon(Icons.date_range_outlined)),
                child: Text(_scheduleDate == null ? '请选择' : DateFormat('yyyy-MM-dd').format(_scheduleDate!), style: const TextStyle(fontSize: 14)),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(controller: _expiry, decoration: const InputDecoration(labelText: '到期时间', hintText: '例如 2026-12-31')),
            const SizedBox(height: 12),
            TextFormField(controller: _primaryTel, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: '主卡号码')),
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
              child: _submitting
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Text('保存'),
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