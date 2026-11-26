import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../app/theme.dart';
import '../../core/perms/permission_controller.dart';
import '../../models/order.dart';
import 'order_paged_list.dart';

/// 订单页：搜索、筛选、状态 tab、列表
class OrderListPage extends ConsumerStatefulWidget {
  const OrderListPage({super.key});

  @override
  ConsumerState<OrderListPage> createState() => _OrderListPageState();
}

class _OrderListPageState extends ConsumerState<OrderListPage> {
  final _search = TextEditingController();
  String _keyword = '';
  int _tab = 0;

  DateTimeRange? _scheduleRange;
  final _orderNo = TextEditingController();
  String _orderNoValue = '';
  List<int> _statusFilter = const [];

  @override
  void dispose() {
    _search.dispose();
    _orderNo.dispose();
    super.dispose();
  }

  List<({String label, List<int> statuses})> _tabs(MyPerm perm) {
    if (perm.has('record') && !perm.isAdmin) {
      return const [
        (label: '全部', statuses: []),
        (label: '待跟进', statuses: [50]),
        (label: '未成交', statuses: [60]),
      ];
    }
    if (perm.has('dispatch') && !perm.has('appoint') && !perm.isAdmin) {
      return const [
        (label: '全部', statuses: []),
        (label: '待派单', statuses: [10]),
      ];
    }
    return const [
      (label: '全部', statuses: []),
      (label: '待预约', statuses: [20]),
      (label: '待上门', statuses: [30]),
      (label: '已完成', statuses: [90]),
    ];
  }

  /// 筛选可选状态，按角色给
  List<int> _filterableStatuses(MyPerm perm) {
    if (perm.isAdmin) return const [10, 20, 30, 40, 50, 60, 90];
    if (perm.has('record')) return const [10, 20, 30, 40, 50, 60, 90];
    if (perm.has('dispatch')) return const [10, 20, 30, 40, 50, 60, 90];
    return const [20, 30, 90];
  }

  Future<void> _openFilter(MyPerm perm) async {
    final applied = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      constraints: const BoxConstraints(maxWidth: double.infinity),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => _FilterSheet(
        orderNo: _orderNoValue,
        range: _scheduleRange,
        statuses: _statusFilter,
        statusOptions: _filterableStatuses(perm),
        onApply: (orderNo, range, statuses) {
          setState(() {
            _orderNoValue = orderNo;
            _orderNo.text = orderNo;
            _scheduleRange = range;
            _statusFilter = statuses;
          });
          Navigator.pop(context, true);
        },
      ),
    );
    if (applied == true && mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final permState = ref.watch(permissionProvider);
    final perm = permState.maybeWhen(data: (p) => p, orElse: () => MyPerm(const {}));
    final tabs = _tabs(perm);
    final statuses = _statusFilter.isNotEmpty
        ? _statusFilter
        : tabs.isEmpty
            ? const <int>[]
            : tabs[_tab.clamp(0, tabs.length - 1)].statuses;

    return Scaffold(
      appBar: AppBar(
        title: const Text('订单'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppTheme.line),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _search,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: '单号 / 客户 / 电话',
                      prefixIcon: const Icon(Icons.search, size: 20),
                      isDense: true,
                    ),
                    onSubmitted: (v) {
                      setState(() => _keyword = v.trim());
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => _openFilter(perm),
                    child: Container(
                      height: 46,
                      width: 46,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppTheme.line),
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          const Icon(Icons.tune, size: 20, color: AppTheme.text),
                          if (_hasFilter)
                            Positioned(
                              right: 10,
                              top: 10,
                              child: Container(width: 6, height: 6, decoration: const BoxDecoration(color: AppTheme.primary, shape: BoxShape.circle)),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (tabs.length > 1)
            SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: tabs.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, i) {
                  final active = i == _tab;
                  return ChoiceChip(
                    label: Text(tabs[i].label),
                    selected: active,
                    showCheckmark: false,
                    labelStyle: TextStyle(
                      fontSize: 12,
                      fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                      color: active ? AppTheme.primary : AppTheme.subText,
                    ),
                    onSelected: (_) => setState(() => _tab = i),
                  );
                },
              ),
            ),
          if (_hasFilter)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 6),
              child: Row(
                children: [
                  if (_orderNoValue.isNotEmpty) _tag('单号 $_orderNoValue', () => setState(() { _orderNoValue = ''; _orderNo.text = ''; })),
                  if (_scheduleRange != null)
                    _tag(
                      '${DateFormat('MM-dd').format(_scheduleRange!.start)} ~ ${DateFormat('MM-dd').format(_scheduleRange!.end)}',
                      () => setState(() => _scheduleRange = null),
                    ),
                  if (_statusFilter.isNotEmpty)
                    _tag('状态 ${_statusFilter.length} 项', () => setState(() => _statusFilter = const [])),
                ],
              ),
            ),
          Expanded(
            child: OrderPagedList(
              statuses: statuses,
              keyword: _keyword.isEmpty ? null : _keyword,
              orderNo: _orderNoValue.isEmpty ? null : _orderNoValue,
              scheduleStart: _scheduleRange == null ? null : DateFormat('yyyy-MM-dd').format(_scheduleRange!.start),
              scheduleEnd: _scheduleRange == null ? null : DateFormat('yyyy-MM-dd').format(_scheduleRange!.end),
            ),
          ),
        ],
      ),
    );
  }

  bool get _hasFilter => _orderNoValue.isNotEmpty || _scheduleRange != null || _statusFilter.isNotEmpty;

  Widget _tag(String text, VoidCallback onRemove) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: InputChip(
        label: Text(text, style: const TextStyle(fontSize: 12)),
        onDeleted: onRemove,
        deleteIcon: const Icon(Icons.close, size: 14),
        backgroundColor: AppTheme.primary.withValues(alpha: 0.08),
        side: BorderSide.none,
        padding: const EdgeInsets.symmetric(horizontal: 4),
        visualDensity: VisualDensity.compact,
      ),
    );
  }
}

/// 筛选抽屉
class _FilterSheet extends StatefulWidget {
  const _FilterSheet({required this.orderNo, required this.range, required this.statuses, required this.statusOptions, required this.onApply});

  final String orderNo;
  final DateTimeRange? range;
  final List<int> statuses;
  final List<int> statusOptions;
  final void Function(String orderNo, DateTimeRange? range, List<int> statuses) onApply;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late final _orderNo = TextEditingController(text: widget.orderNo);
  DateTimeRange? _range;
  late List<int> _statuses = [...widget.statuses];

  @override
  void initState() {
    super.initState();
    _range = widget.range;
  }

  String _statusName(int s) => switch (s) {
        10 => '待派单',
        20 => '待预约',
        30 => '待上门',
        40 => '待话务处理',
        50 => '待跟进',
        60 => '未成交',
        90 => '已完成',
        _ => '$s',
      };

  @override
  void dispose() {
    _orderNo.dispose();
    super.dispose();
  }

  Future<void> _pickRange() async {
    final now = DateTime.now();
    final r = await showDateRangePicker(
      context: context,
      firstDate: now.subtract(const Duration(days: 365)),
      lastDate: now.add(const Duration(days: 365)),
      initialDateRange: _range,
      helpText: '选择排单日期',
    );
    if (r != null) setState(() => _range = r);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('筛选', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              const SizedBox(height: 16),
              TextField(controller: _orderNo, decoration: const InputDecoration(labelText: '订单编号')),
              const SizedBox(height: 12),
              InkWell(
                onTap: _pickRange,
                borderRadius: BorderRadius.circular(12),
                child: InputDecorator(
                  decoration: const InputDecoration(labelText: '排单日期', suffixIcon: Icon(Icons.date_range_outlined)),
                  child: Text(
                    _range == null ? '不限' : '${DateFormat('yyyy-MM-dd').format(_range!.start)} ~ ${DateFormat('yyyy-MM-dd').format(_range!.end)}',
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text('状态', style: TextStyle(fontSize: 12, color: AppTheme.subText)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: widget.statusOptions.map((s) {
                  final active = _statuses.contains(s);
                  return FilterChip(
                    label: Text(_statusName(s)),
                    selected: active,
                    showCheckmark: false,
                    onSelected: (v) {
                      setState(() {
                        if (v) {
                          _statuses.add(s);
                        } else {
                          _statuses.remove(s);
                        }
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        _orderNo.clear();
                        setState(() {
                          _range = null;
                          _statuses = [];
                        });
                      },
                      style: OutlinedButton.styleFrom(minimumSize: const Size(0, 46)),
                      child: const Text('重置'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: () => widget.onApply(_orderNo.text.trim(), _range, _statuses),
                      child: const Text('应用'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}