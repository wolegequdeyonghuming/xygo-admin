import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/refresh/refresh_bus.dart';
import '../../app/theme.dart';
import '../../core/api/order_api.dart';
import '../../core/http/api_exception.dart';

/// 话务处理：未成交 / 待跟进 / 二次排单
class HandlePage extends StatefulWidget {
  const HandlePage({super.key, required this.orderId});

  final String orderId;

  @override
  State<HandlePage> createState() => _HandlePageState();
}

class _HandlePageState extends State<HandlePage> {
  String _outcome = 'follow';
  final _remark = TextEditingController();
  bool _submitting = false;

  static const _options = [
    (value: 'follow', label: '待跟进', desc: '客户还在犹豫，后续再联系'),
    (value: 'close', label: '未成交', desc: '放弃该客户，归档结束'),
    (value: 'reschedule', label: '二次排单', desc: '回到待派单，由派单员重新派'),
  ];

  @override
  void dispose() {
    _remark.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('确认处理'),
        content: Text('确定按「${_options.firstWhere((o) => o.value == _outcome).label}」处理？'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('取消')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('确定')),
        ],
      ),
    );
    if (ok != true) return;

    setState(() => _submitting = true);
    try {
      await orderApi.handle({'id': widget.orderId, 'outcome': _outcome, 'archiveRemark': _remark.text.trim()});
      if (!mounted) return;
      refreshBus.notifyDataChanged();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('已处理')));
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
        title: const Text('处理'),
        bottom: PreferredSize(preferredSize: const Size.fromHeight(1), child: Container(height: 1, color: AppTheme.line)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          ..._options.map((o) {
            final active = _outcome == o.value;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Material(
                color: active ? AppTheme.primary.withValues(alpha: 0.06) : Colors.white,
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => setState(() => _outcome = o.value),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: active ? AppTheme.primary : AppTheme.line, width: active ? 1.4 : 1),
                    ),
                    child: Row(
                      children: [
                        Icon(active ? Icons.radio_button_checked : Icons.radio_button_off, size: 20, color: active ? AppTheme.primary : AppTheme.subText),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(o.label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                              const SizedBox(height: 2),
                              Text(o.desc, style: const TextStyle(fontSize: 12, color: AppTheme.subText)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
          const SizedBox(height: 6),
          TextField(controller: _remark, maxLines: 4, maxLength: 255, decoration: const InputDecoration(labelText: '备注', hintText: '选填')),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _submitting ? null : _submit,
            child: _submitting ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('提交'),
          ),
        ],
      ),
    );
  }
}
