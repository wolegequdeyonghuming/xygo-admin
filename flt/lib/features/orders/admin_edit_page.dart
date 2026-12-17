import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/refresh/refresh_bus.dart';
import '../../app/theme.dart';
import '../../core/api/order_api.dart';
import '../../core/http/api_exception.dart';
import '../../models/order.dart';

/// 管理员强改：只改关键字段，提交后留痕
class AdminEditPage extends StatefulWidget {
  const AdminEditPage({super.key, required this.order});

  final OrderDetail order;

  @override
  State<AdminEditPage> createState() => _AdminEditPageState();
}

class _AdminEditPageState extends State<AdminEditPage> {
  final _formKey = GlobalKey<FormState>();
  late int _status;
  late int _appointResult;
  late int _visitResult;
  late final TextEditingController _appointDesc;
  late final TextEditingController _visitFail;
  late final TextEditingController _remark;
  DateTime? _appointTime;
  DateTime? _visitDate;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    final o = widget.order;
    _status = o.listItem.orderStatus;
    _appointResult = o.listItem.appointResult;
    _visitResult = o.listItem.visitResult;
    _appointDesc = TextEditingController(text: o.str('appointDesc'));
    _visitFail = TextEditingController(text: o.str('visitFailReason'));
    _remark = TextEditingController(text: o.str('remark'));
    _appointTime = DateTime.tryParse(o.str('appointTime').replaceFirst(' ', 'T'));
    _visitDate = DateTime.tryParse(o.str('visitDate').replaceFirst(' ', 'T'));
  }

  static const _statuses = [
    (10, '待派单'),
    (20, '待预约'),
    (30, '待上门'),
    (40, '待话务处理'),
    (50, '待跟进'),
    (60, '未成交'),
    (90, '已完成'),
  ];

  @override
  void dispose() {
    _appointDesc.dispose();
    _visitFail.dispose();
    _remark.dispose();
    super.dispose();
  }

  Future<void> _pickAppoint() async {
    final date = await showDatePicker(context: context, initialDate: _appointTime ?? DateTime.now(), firstDate: DateTime(2020), lastDate: DateTime(2035));
    if (date == null || !mounted) return;
    final time = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(_appointTime ?? DateTime.now()));
    if (!mounted) return;
    setState(() => _appointTime = DateTime(date.year, date.month, date.day, time?.hour ?? 10, time?.minute ?? 0));
  }

  Future<void> _pickVisit() async {
    final date = await showDatePicker(context: context, initialDate: _visitDate ?? DateTime.now(), firstDate: DateTime(2020), lastDate: DateTime(2035));
    if (date != null) setState(() => _visitDate = date);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);
    try {
      await orderApi.adminSave({
        'id': widget.order.listItem.id,
        'orderStatus': _status,
        'appointResult': _appointResult,
        if (_appointTime != null) 'appointTime': DateFormat('yyyy-MM-dd HH:mm:ss').format(_appointTime!),
        'appointDesc': _appointDesc.text.trim(),
        'visitResult': _visitResult,
        if (_visitDate != null) 'visitDate': DateFormat('yyyy-MM-dd HH:mm:ss').format(_visitDate!),
        'visitFailReason': _visitFail.text.trim(),
        'remark': _remark.text.trim(),
      });
      if (!mounted) return;
      refreshBus.notifyDataChanged();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('已修改')));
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
      appBar: AppBar(
        title: const Text('修改'),
        bottom: PreferredSize(preferredSize: const Size.fromHeight(1), child: Container(height: 1, color: AppTheme.line)),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(12),
          children: [
            _card('订单状态', [
              DropdownButtonFormField<int>(
                value: _status,
                items: _statuses.map((s) => DropdownMenuItem(value: s.$1, child: Text(s.$2))).toList(),
                onChanged: (v) => setState(() => _status = v ?? _status),
                decoration: const InputDecoration(labelText: '目标状态'),
              ),
            ]),
            const SizedBox(height: 12),
            _card('预约', [
              DropdownButtonFormField<int>(
                value: _appointResult,
                items: const [
                  DropdownMenuItem(value: 0, child: Text('未预约')),
                  DropdownMenuItem(value: 1, child: Text('成功')),
                  DropdownMenuItem(value: 2, child: Text('失败')),
                ],
                onChanged: (v) => setState(() => _appointResult = v ?? 0),
                decoration: const InputDecoration(labelText: '预约结果'),
              ),
              const SizedBox(height: 10),
              InkWell(
                onTap: _pickAppoint,
                child: InputDecorator(
                  decoration: const InputDecoration(labelText: '预约上门时间', suffixIcon: Icon(Icons.calendar_today_outlined)),
                  child: Text(_appointTime == null ? '-' : DateFormat('yyyy-MM-dd HH:mm').format(_appointTime!), style: const TextStyle(fontSize: 14)),
                ),
              ),
              const SizedBox(height: 10),
              TextField(controller: _appointDesc, maxLines: 2, decoration: const InputDecoration(labelText: '预约情况')),
            ]),
            const SizedBox(height: 12),
            _card('上门', [
              DropdownButtonFormField<int>(
                value: _visitResult,
                items: const [
                  DropdownMenuItem(value: 0, child: Text('未上门')),
                  DropdownMenuItem(value: 1, child: Text('成交')),
                  DropdownMenuItem(value: 2, child: Text('未成交')),
                ],
                onChanged: (v) => setState(() => _visitResult = v ?? 0),
                decoration: const InputDecoration(labelText: '上门结果'),
              ),
              const SizedBox(height: 10),
              InkWell(
                onTap: _pickVisit,
                child: InputDecorator(
                  decoration: const InputDecoration(labelText: '上门日期', suffixIcon: Icon(Icons.date_range_outlined)),
                  child: Text(_visitDate == null ? '-' : DateFormat('yyyy-MM-dd').format(_visitDate!), style: const TextStyle(fontSize: 14)),
                ),
              ),
              const SizedBox(height: 10),
              TextField(controller: _visitFail, maxLines: 2, decoration: const InputDecoration(labelText: '未成交原因')),
            ]),
            const SizedBox(height: 12),
            _card('备注', [TextField(controller: _remark, maxLines: 3, decoration: const InputDecoration(labelText: '订单备注'))]),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _submitting ? null : _submit,
              child: _submitting ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('保存修改'),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Widget _card(String title, List<Widget> children) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppTheme.line)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          ...children,
        ],
      ),
    );
  }
}