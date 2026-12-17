import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/refresh/refresh_bus.dart';
import '../../core/api/order_api.dart';
import '../../core/http/api_exception.dart';

/// 预约表单：成功必填时间，失败必填情况
class AppointPage extends StatefulWidget {
  const AppointPage({super.key, required this.orderId});

  final String orderId;

  @override
  State<AppointPage> createState() => _AppointPageState();
}

class _AppointPageState extends State<AppointPage> {
  int _result = 1;
  DateTime? _time;
  final _desc = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _desc.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _time ?? DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(context: context, initialTime: const TimeOfDay(hour: 10, minute: 0));
    if (!mounted) return;
    setState(() {
      _time = DateTime(date.year, date.month, date.day, time?.hour ?? 10, time?.minute ?? 0);
    });
  }

  Future<void> _submit() async {
    if (_result == 1 && _time == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('请选择预约上门时间')));
      return;
    }
    if (_result == 2 && _desc.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('请填写预约情况')));
      return;
    }
    setState(() => _submitting = true);
    try {
      await orderApi.appoint({
        'id': widget.orderId,
        'result': _result,
        if (_time != null) 'appointTime': DateFormat('yyyy-MM-dd HH:mm:ss').format(_time!),
        'appointDesc': _desc.text.trim(),
      });
      if (!mounted) return;
      refreshBus.notifyDataChanged();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('已提交')));
      context.pop(true);
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('预约')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('预约结果', style: TextStyle(fontSize: 12, color: Color(0xFF9096A0))),
          const SizedBox(height: 8),
          SegmentedButton<int>(
            segments: const [
              ButtonSegment(value: 1, label: Text('成功')),
              ButtonSegment(value: 2, label: Text('失败')),
            ],
            selected: {_result},
            onSelectionChanged: (v) => setState(() => _result = v.first),
          ),
          if (_result == 1) ...[
            const SizedBox(height: 20),
            InkWell(
              onTap: _pickTime,
              child: InputDecorator(
                decoration: const InputDecoration(labelText: '预约上门时间', suffixIcon: Icon(Icons.calendar_today_outlined), isDense: true),
                child: Text(_time == null ? '请选择' : DateFormat('yyyy-MM-dd HH:mm').format(_time!)),
              ),
            ),
          ],
          const SizedBox(height: 20),
          TextField(
            controller: _desc,
            maxLines: 4,
            maxLength: 255,
            decoration: InputDecoration(labelText: _result == 2 ? '预约情况（必填）' : '预约情况'),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _submitting ? null : _submit,
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
            child: _submitting ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('提交'),
          ),
        ],
      ),
    );
  }
}