import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../app/theme.dart';
import '../../core/perms/permission_controller.dart';
import '../../core/refresh/refresh_bus.dart';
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
  int _tab = 0;
  int _refreshTick = 0;

  DateTimeRange? _scheduleRange;
  DateTimeRange? _visitRange;
  final _orderNo = TextEditingController();
  String _orderNoValue = '';
  final _keyword = TextEditingController();
  String _keywordValue = '';
  final _businessType = TextEditingController();
  String _businessValue = '';
  int? _area;
  List<int> _statusFilter = const [];

  @override
  void initState() {
    super.initState();
    refreshBus.orders.addListener(_onOrdersRefresh);
  }

  void _onOrdersRefresh() {
    if (mounted) setState(() => _refreshTick++);
  }

  @override
  void dispose() {
    refreshBus.orders.removeListener(_onOrdersRefresh);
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
        keyword: _keywordValue,
        businessType: _businessValue,
        area: _area,
        range: _scheduleRange,
        visitRange: _visitRange,
        statuses: _statusFilter,
        statusOptions: _filterableStatuses(perm),
        onApply: (orderNo, keyword, businessType, area, range, visitRange, statuses) {
          setState(() {
            _orderNoValue = orderNo;
            _orderNo.text = orderNo;
            _keywordValue = keyword;
            _keyword.text = keyword;
            _businessValue = businessType;
            _businessType.text = businessType;
            _area = area;
            _scheduleRange = range;
            _visitRange = visitRange;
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
                      setState(() => _keywordValue = v.trim());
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
                  if (_keywordValue.isNotEmpty) _tag('关键词 $_keywordValue', () => setState(() { _keywordValue = ''; _keyword.text = ''; })),
                  if (_businessValue.isNotEmpty) _tag('业务 $_businessValue', () => setState(() { _businessValue = ''; _businessType.text = ''; })),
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
              key: ValueKey('${statuses.join(',')}-$_keywordValue-$_orderNoValue-${_scheduleRange?.start}-${_visitRange?.start}-${_statusFilter.join(',')}'),
              refreshTick: _refreshTick,
              statuses: statuses,
              keyword: _keywordValue.isEmpty ? null : _keywordValue,
              orderNo: _orderNoValue.isEmpty ? null : _orderNoValue,
              scheduleStart: _scheduleRange == null ? null : DateFormat('yyyy-MM-dd').format(_scheduleRange!.start),
              scheduleEnd: _scheduleRange == null ? null : DateFormat('yyyy-MM-dd').format(_scheduleRange!.end),
              visitDateStart: _visitRange == null ? null : DateFormat('yyyy-MM-dd').format(_visitRange!.start),
              visitDateEnd: _visitRange == null ? null : DateFormat('yyyy-MM-dd').format(_visitRange!.end),
            ),
          ),
        ],
      ),
    );
  }

  bool get _hasFilter =>
      _orderNoValue.isNotEmpty ||
      _keywordValue.isNotEmpty ||
      _businessValue.isNotEmpty ||
      _area != null ||
      _scheduleRange != null ||
      _visitRange != null ||
      _statusFilter.isNotEmpty;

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
  const _FilterSheet({
    required this.orderNo,
    required this.keyword,
    required this.businessType,
    required this.area,
    required this.range,
    required this.visitRange,
    required this.statuses,
    required this.statusOptions,
    required this.onApply,
  });

  final String orderNo;
  final String keyword;
  final String businessType;
  final int? area;
  final DateTimeRange? range;
  final DateTimeRange? visitRange;
  final List<int> statuses;
  final List<int> statusOptions;
  final void Function(String orderNo, String keyword, String businessType, int? area, DateTimeRange? range, DateTimeRange? visitRange, List<int> statuses) onApply;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late final _orderNo = TextEditingController(text: widget.orderNo);
  late final _keyword = TextEditingController(text: widget.keyword);
  late final _businessType = TextEditingController(text: widget.businessType);
  DateTimeRange? _range;
  DateTimeRange? _visitRange;
  int? _area;
  late List<int> _statuses = [...widget.statuses];

  @override
  void initState() {
    super.initState();
    _range = widget.range;
    _visitRange = widget.visitRange;
    _area = widget.area;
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
    _keyword.dispose();
    _businessType.dispose();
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

  Future<void> _pickVisitRange() async {
    final now = DateTime.now();
    final r = await showDateRangePicker(
      context: context,
      firstDate: now.subtract(const Duration(days: 365)),
      lastDate: now.add(const Duration(days: 365)),
      initialDateRange: _visitRange,
      helpText: '选择上门日期',
    );
    if (r != null) setState(() => _visitRange = r);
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
              TextField(controller: _keyword, decoration: const InputDecoration(labelText: '关键词', hintText: '单号 / 客户 / 电话')),
              const SizedBox(height: 12),
              TextField(controller: _businessType, decoration: const InputDecoration(labelText: '预约业务')),
              const SizedBox(height: 12),
              DropdownButtonFormField<int?>(
                value: _area,
                items: const [
                  DropdownMenuItem<int?>(value: null, child: Text('全部区县')),
                  DropdownMenuItem<int?>(value: 0, child: Text('无')),
                ],
                onChanged: (v) => setState(() => _area = v),
                decoration: const InputDecoration(labelText: '区县'),
              ),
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
              const SizedBox(height: 12),
              InkWell(
                onTap: _pickVisitRange,
                borderRadius: BorderRadius.circular(12),
                child: InputDecorator(
                  decoration: const InputDecoration(labelText: '上门日期', suffixIcon: Icon(Icons.date_range_outlined)),
                  child: Text(
                    _visitRange == null ? '不限' : '${DateFormat('yyyy-MM-dd').format(_visitRange!.start)} ~ ${DateFormat('yyyy-MM-dd').format(_visitRange!.end)}',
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
                        _keyword.clear();
                        _businessType.clear();
                        setState(() {
                          _range = null;
                          _visitRange = null;
                          _area = null;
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
                      onPressed: () => widget.onApply(
                        _orderNo.text.trim(),
                        _keyword.text.trim(),
                        _businessType.text.trim(),
                        _area,
                        _range,
                        _visitRange,
                        _statuses,
                      ),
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