import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/refresh/refresh_bus.dart';
import '../../app/theme.dart';
import '../../core/api/order_api.dart';
import '../../core/http/api_exception.dart';
import '../../models/agent.dart';

/// 派单 / 改派：展示收单员负荷
class DispatchPage extends StatefulWidget {
  const DispatchPage({super.key, required this.orderId, this.reassign = false});

  final String orderId;
  final bool reassign;

  @override
  State<DispatchPage> createState() => _DispatchPageState();
}

class _DispatchPageState extends State<DispatchPage> {
  List<BoardAgent> _board = const [];
  bool _loading = true;
  int? _selected;
  bool _submitting = false;
  String? _error;
  bool _unauthorized = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
      _unauthorized = false;
    });
    try {
      final board = await orderApi.board();
      if (!mounted) return;
      setState(() {
        _board = board;
        _loading = false;
      });
    } on UnauthorizedException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _unauthorized = true;
        _loading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = '网络异常，请重试';
        _loading = false;
      });
    }
  }

  Future<void> _submit() async {
    if (_selected == null) return;
    setState(() => _submitting = true);
    try {
      if (widget.reassign) {
        await orderApi.reassign(widget.orderId, _selected!);
      } else {
        await orderApi.dispatch(widget.orderId, _selected!);
      }
      if (!mounted) return;
      refreshBus.notifyDataChanged();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(widget.reassign ? '已改派' : '已派单')));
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
        title: Text(widget.reassign ? '改派' : '派单'),
        bottom: PreferredSize(preferredSize: const Size.fromHeight(1), child: Container(height: 1, color: AppTheme.line)),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(_error!),
                      TextButton(
                        onPressed: _unauthorized ? () => context.go('/login') : _load,
                        child: Text(_unauthorized ? '重新登录' : '重试'),
                      ),
                    ],
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(12),
                  itemCount: _board.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final a = _board[index];
                    final selected = _selected == a.agentId;
                    return Material(
                      color: selected ? AppTheme.primary.withValues(alpha: 0.06) : Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () => setState(() => _selected = a.agentId),
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: selected ? AppTheme.primary : AppTheme.line, width: selected ? 1.4 : 1),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(a.agentName, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                                  const Spacer(),
                                  if (selected) const Icon(Icons.check_circle, size: 18, color: AppTheme.primary),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  _metric('待预约', a.orders.where((o) => o.orderStatus == 20).length, true),
                                  const SizedBox(width: 18),
                                  _metric('待上门', a.orders.where((o) => o.orderStatus == 30).length, false),
                                  const Spacer(),
                                  Text('共 ${a.pendingCount} 单', style: const TextStyle(fontSize: 12, color: AppTheme.subText)),
                                ],
                              ),
                              if (a.orders.isNotEmpty) ...[
                                const SizedBox(height: 10),
                                ...a.orders.take(2).map((o) => Padding(
                                      padding: const EdgeInsets.only(top: 4),
                                      child: Row(
                                        children: [
                                          Expanded(child: Text('${o.orderNo}  ${o.customerName}', style: const TextStyle(fontSize: 12, color: AppTheme.subText))),
                                          Text(o.appointTime.isEmpty ? '' : o.appointTime, style: const TextStyle(fontSize: 12, color: AppTheme.subText)),
                                        ],
                                      ),
                                    )),
                              ],
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: AppTheme.line))),
          child: FilledButton(
            onPressed: _selected == null || _submitting ? null : _submit,
            child: _submitting ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('确认'),
          ),
        ),
      ),
    );
  }

  Widget _metric(String label, int value, bool warn) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$value', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: warn && value > 0 ? const Color(0xFFE5484D) : AppTheme.text)),
        Text(label, style: const TextStyle(fontSize: 12, color: AppTheme.subText)),
      ],
    );
  }
}
