import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/refresh/refresh_bus.dart';
import '../../app/theme.dart';
import '../../core/api/order_api.dart';
import '../../core/http/api_exception.dart';
import '../../models/order.dart';

/// 上门 / 补充上门信息：字段与顺序对齐 PC 端
class VisitPage extends StatefulWidget {
  const VisitPage({super.key, required this.orderId, this.update = false});

  final String orderId;
  final bool update;

  @override
  State<VisitPage> createState() => _VisitPageState();
}

class _VisitPageState extends State<VisitPage> {
  int _result = 1;
  DateTime? _visitDate;
  final _failReason = TextEditingController();
  final _businessType = TextEditingController();
  final _portingStatus = TextEditingController();
  final _realName = TextEditingController();
  final _idNumber = TextEditingController();
  final _paidAmount = TextEditingController();
  final _newPhone = TextEditingController();
  final _deviceSerial = TextEditingController();
  final _broadband = TextEditingController();
  final _subsidy = TextEditingController();
  final _agencyNo = TextEditingController();
  String? _isRuralOrder;
  String? _isCompleted;
  String? _isNew;
  bool _submitting = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    // 只有「补充上门信息」才回填已有数据，新上门按空白表单
    if (widget.update) {
      _loadExisting();
    } else {
      _loading = false;
    }
  }

  Future<void> _loadExisting() async {
    try {
      final detail = await orderApi.detail(widget.orderId);
      if (!mounted) return;
      final d = detail;
      setState(() {
        _result = d.listItem.visitResult == 2 ? 2 : 1;
        _visitDate = DateTime.tryParse(d.str('visitDate').replaceFirst(' ', 'T'));
        _failReason.text = d.str('visitFailReason');
        _businessType.text = d.str('dealtBusinessType');
        _portingStatus.text = d.str('portingStatus');
        _realName.text = d.str('customerRealName');
        _idNumber.text = d.str('customerIdNumber');
        _paidAmount.text = d.str('paidAmount');
        _newPhone.text = d.str('newPhoneNo');
        _deviceSerial.text = d.str('deviceSerial');
        _broadband.text = d.str('broadbandAccount');
        _subsidy.text = d.str('subsidyAmount');
        _agencyNo.text = d.str('agencyNo');
        final rural = d.str('isRuralOrder');
        final completed = d.str('isCompleted');
        _isRuralOrder = rural.isEmpty ? null : rural;
        _isCompleted = completed.isEmpty ? null : completed;
        final isNew = d.str('isNew');
        _isNew = isNew.isEmpty ? null : isNew;
      });
    } catch (_) {
      // 拉不到详情就按空白表单
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _failReason.dispose();
    _businessType.dispose();
    _portingStatus.dispose();
    _realName.dispose();
    _idNumber.dispose();
    _paidAmount.dispose();
    _newPhone.dispose();
    _deviceSerial.dispose();
    _broadband.dispose();
    _subsidy.dispose();
    _agencyNo.dispose();
    super.dispose();
  }

  Future<void> _pickVisitDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _visitDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_visitDate ?? DateTime.now()),
    );
    if (!mounted) return;
    setState(() {
      _visitDate = DateTime(date.year, date.month, date.day, time?.hour ?? 10, time?.minute ?? 0);
    });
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
        if (_visitDate != null) 'visitDate': DateFormat('yyyy-MM-dd HH:mm:ss').format(_visitDate!),
        if (_result == 2) 'visitFailReason': _failReason.text.trim(),
        if (_result == 1) ...{
          'dealtBusinessType': _businessType.text.trim(),
          'portingStatus': _portingStatus.text.trim(),
          'customerRealName': _realName.text.trim(),
          'customerIdNumber': _idNumber.text.trim(),
          'paidAmount': double.tryParse(_paidAmount.text.trim()),
          'isRuralOrder': _isRuralOrder == null ? null : (_isRuralOrder == '1' ? 1 : 0),
          'newPhoneNo': _newPhone.text.trim(),
          'deviceSerial': _deviceSerial.text.trim(),
          'broadbandAccount': _broadband.text.trim(),
          'isCompleted': _isCompleted == null ? null : (_isCompleted == '1' ? 1 : 0),
          'subsidyAmount': double.tryParse(_subsidy.text.trim()),
          'agencyNo': _agencyNo.text.trim(),
          'isNew': _isNew ?? '',
        },
      });
      if (!mounted) return;
      refreshBus.notifyDataChanged();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(widget.update ? '已保存' : '已提交')));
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
      appBar: AppBar(
        title: Text(title),
        bottom: PreferredSize(preferredSize: const Size.fromHeight(1), child: Container(height: 1, color: AppTheme.line)),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text('上门结果', style: TextStyle(fontSize: 12, color: AppTheme.subText)),
                const SizedBox(height: 8),
                SegmentedButton<int>(
                  segments: const [
                    ButtonSegment(value: 1, label: Text('成交')),
                    ButtonSegment(value: 2, label: Text('未成交')),
                  ],
                  selected: {_result},
                  onSelectionChanged: widget.update ? null : (v) => setState(() => _result = v.first),
                ),
                const SizedBox(height: 16),
                InkWell(
                  onTap: _pickVisitDate,
                  child: InputDecorator(
                    decoration: const InputDecoration(labelText: '上门日期', suffixIcon: Icon(Icons.date_range_outlined)),
                    child: Text(
                      _visitDate == null ? '请选择' : DateFormat('yyyy-MM-dd HH:mm').format(_visitDate!),
                      style: const TextStyle(fontSize: 14),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                if (_result == 2) ...[
                  TextField(
                    controller: _failReason,
                    maxLines: 4,
                    maxLength: 255,
                    decoration: const InputDecoration(labelText: '未成交原因（必填）'),
                  ),
                ] else ...[
                  _text(_businessType, '成交业务'),
                  _text(_portingStatus, '携转情况'),
                  _text(_realName, '客户实际姓名'),
                  _text(_idNumber, '身份证号'),
                  _number(_paidAmount, '实缴额度'),
                  _yesNoDropdown('是否乡下单', _isRuralOrder, (v) => setState(() => _isRuralOrder = v)),
                  _text(_newPhone, '新开号码', keyboard: TextInputType.phone),
                  _text(_deviceSerial, '终端串码'),
                  _text(_broadband, '宽带账号'),
                  _yesNoDropdown('是否完工', _isCompleted, (v) => setState(() => _isCompleted = v)),
                  _number(_subsidy, '话补'),
                  _text(_agencyNo, '工号'),
                  _yesNoDropdown('是否纯新增', _isNew, (v) => setState(() => _isNew = v)),
                ],
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _submitting ? null : _submit,
                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                  child: _submitting
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Text('提交'),
                ),
                const SizedBox(height: 12),
              ],
            ),
    );
  }

  Widget _text(TextEditingController controller, String label, {TextInputType? keyboard}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(controller: controller, keyboardType: keyboard, decoration: InputDecoration(labelText: label)),
    );
  }

  Widget _number(TextEditingController controller, String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(labelText: label),
      ),
    );
  }

  Widget _yesNoDropdown(String label, String? value, ValueChanged<String?> onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DropdownButtonFormField<String?>(
        value: value,
        items: const [
          DropdownMenuItem<String?>(value: null, child: Text('请选择')),
          DropdownMenuItem<String?>(value: '1', child: Text('是')),
          DropdownMenuItem<String?>(value: '0', child: Text('否')),
        ],
        onChanged: onChanged,
        decoration: InputDecoration(labelText: label),
      ),
    );
  }
}
