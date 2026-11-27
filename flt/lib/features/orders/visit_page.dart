import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/api/order_api.dart';
import '../../core/http/api_exception.dart';

/// 上门 / 补充上门信息
class VisitPage extends StatefulWidget {
  const VisitPage({super.key, required this.orderId, this.update = false});

  final String orderId;
  final bool update;

  @override
  State<VisitPage> createState() => _VisitPageState();
}

class _VisitPageState extends State<VisitPage> {
  int _result = 1;
  final _failReason = TextEditingController();
  final _businessType = TextEditingController();
  final _broadband = TextEditingController();
  final _deviceSerial = TextEditingController();
  final _paidAmount = TextEditingController();
  final _subsidy = TextEditingController();
  final _agencyNo = TextEditingController();
  final _newPhone = TextEditingController();
  bool _isCompleted = false;
  bool _isNew = false;
  DateTime? _visitDate;
  bool _submitting = false;

  @override
  void dispose() {
    _failReason.dispose();
    _businessType.dispose();
    _broadband.dispose();
    _deviceSerial.dispose();
    _paidAmount.dispose();
    _subsidy.dispose();
    _agencyNo.dispose();
    _newPhone.dispose();
    super.dispose();
  }

  Future<void> _pickVisitDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _visitDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (d != null) setState(() => _visitDate = d);
  }

  Future<void> _submit() async {
    if (_result == 2 && _failReason.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('请填写未成交原因')));
      return;
    }
    setState(() => _submitting = true);
    try {
      await orderApi.visit({
        'id': widget.orderId,
        'result': _result,
        'update': widget.update,
        if (_result == 2) 'visitFailReason': _failReason.text.trim(),
        if (_result == 1) ...{
          'visitDate': _visitDate == null ? null : DateFormat('yyyy-MM-dd HH:mm:ss').format(_visitDate!),
          'dealtBusinessType': _businessType.text.trim(),
          'broadbandAccount': _broadband.text.trim(),
          'deviceSerial': _deviceSerial.text.trim(),
          'paidAmount': double.tryParse(_paidAmount.text.trim()),
          'subsidyAmount': double.tryParse(_subsidy.text.trim()),
          'agencyNo': _agencyNo.text.trim(),
          'newPhoneNo': _newPhone.text.trim(),
          'isCompleted': _isCompleted ? 1 : 0,
          'isNew': _isNew ? 1 : 0,
        },
      });
      if (!mounted) return;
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
    final title = widget.update ? '补充上门信息' : '上门';
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (!widget.update) ...[
            const Text('上门结果', style: TextStyle(fontSize: 12, color: Color(0xFF9096A0))),
            const SizedBox(height: 8),
            SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 1, label: Text('成交')),
                ButtonSegment(value: 2, label: Text('未成交')),
              ],
              selected: {_result},
              onSelectionChanged: (v) => setState(() => _result = v.first),
            ),
            const SizedBox(height: 20),
          ],
          if (_result == 1) ...[
            const SizedBox(height: 4),
            InkWell(
              onTap: _pickVisitDate,
              child: InputDecorator(
                decoration: const InputDecoration(labelText: '上门日期', suffixIcon: Icon(Icons.date_range_outlined)),
                child: Text(_visitDate == null ? '请选择' : DateFormat('yyyy-MM-dd').format(_visitDate!), style: const TextStyle(fontSize: 14)),
              ),
            ),
            const SizedBox(height: 12),
            TextField(controller: _businessType, decoration: const InputDecoration(labelText: '成交业务')),
            const SizedBox(height: 12),
            TextField(controller: _broadband, decoration: const InputDecoration(labelText: '宽带账号')),
            const SizedBox(height: 12),
            TextField(controller: _deviceSerial, decoration: const InputDecoration(labelText: '设备串码')),
            const SizedBox(height: 12),
            TextField(controller: _paidAmount, keyboardType: TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: '实缴额度')),
            const SizedBox(height: 12),
            TextField(controller: _subsidy, keyboardType: TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: '话补')),
            const SizedBox(height: 12),
            TextField(controller: _agencyNo, decoration: const InputDecoration(labelText: '工号')),
            const SizedBox(height: 12),
            TextField(controller: _newPhone, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: '新开号码')),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: CheckboxListTile(
                    value: _isCompleted,
                    onChanged: (v) => setState(() => _isCompleted = v ?? false),
                    title: const Text('已完工', style: TextStyle(fontSize: 14)),
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                  ),
                ),
                Expanded(
                  child: CheckboxListTile(
                    value: _isNew,
                    onChanged: (v) => setState(() => _isNew = v ?? false),
                    title: const Text('纯新增', style: TextStyle(fontSize: 14)),
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                  ),
                ),
              ],
            ),
          ] else ...[
            TextField(
              controller: _failReason,
              maxLines: 4,
              maxLength: 255,
              decoration: const InputDecoration(labelText: '未成交原因（必填）'),
            ),
          ],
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