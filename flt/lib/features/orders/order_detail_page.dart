import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/refresh/refresh_bus.dart';
import '../../app/theme.dart';
import '../../core/api/order_api.dart';
import '../../core/http/api_exception.dart';
import '../../core/perms/permission_controller.dart';
import '../../models/order.dart';
import '../../shared/widgets/status_tag.dart';

/// 订单详情：三个 tab，底部最多两个业务按钮
class OrderDetailPage extends ConsumerStatefulWidget {
  const OrderDetailPage({super.key, required this.orderId, this.deleted = false});

  final String orderId;
  final bool deleted;

  @override
  ConsumerState<OrderDetailPage> createState() => _OrderDetailPageState();
}

class _OrderDetailPageState extends ConsumerState<OrderDetailPage> with SingleTickerProviderStateMixin {
  late final TabController _tab = TabController(length: 3, vsync: this);

  OrderDetail? _detail;
  List<OrderFlowItem> _flow = const [];
  List<OrderCommentItem> _comments = const [];
  bool _loading = true;
  String? _error;
  bool _unauthorized = false;
  final _commentInput = TextEditingController();

  static const _fieldLabels = <String, String>{
    '收单员': '收单员',
    'agent_id': '收单员',
    'appoint_result': '预约结果',
    'appoint_time': '预约上门时间',
    'appoint_desc': '预约情况',
    'visit_result': '上门结果',
    'visit_date': '上门日期',
    'visit_fail_reason': '未成交原因',
    'archive_reason': '原因',
    'archive_remark': '备注',
    'outcome': '处理结果',
    'status': '订单状态',
    'order_status': '订单状态',
    'customer_name': '客户姓名',
    'contact_phone': '联系电话',
    'install_address': '安装地址',
    'business_type': '预约业务',
    'area': '区域',
    'order_no': '订单编号',
    'created_at': '创建时间',
    'updated_at': '更新时间',
    'available_time_desc': '可联系时间',
    'expiry_date': '到期时间',
    'primary_tel_no': '主卡号码',
    'schedule_date': '排单日期',
    'customer_real_name': '客户实际姓名',
    'customer_id_number': '身份证号',
    'dealt_business_type': '成交业务',
    'porting_status': '携转情况',
    'broadband_account': '宽带账号',
    'device_serial': '终端串码',
    'paid_amount': '实缴额度',
    'subsidy_amount': '话补',
    'agency_no': '工号',
    'is_rural_order': '是否乡下单',
    'is_completed': '是否完工',
    'is_new': '是否纯新增',
    'new_phone_no': '新开号码',
    'has_appoint': '是否已预约',
    'attachment_id': '附件',
    'remark': '备注',
    'deleted': '是否删除',
  };

  static const _valueLabels = <String, Map<String, String>>{
    'appoint_result': {'1': '成功', '2': '失败'},
    'visit_result': {'1': '成交', '2': '未成交'},
    'outcome': {'close': '未成交', 'follow': '待跟进', 'reschedule': '二次排单'},
    'is_completed': {'1': '已完工', '0': '未完工'},
    'is_rural_order': {'1': '是', '0': '否'},
    'is_new': {'1': '是', '0': '否'},
    'has_appoint': {'1': '是', '0': '否'},
    'deleted': {'1': '是', '0': '否'},
    'status': {'10': '待派单', '20': '待预约', '30': '待上门', '40': '待话务处理', '50': '待跟进', '60': '未成交', '90': '已完成'},
    'order_status': {'10': '待派单', '20': '待预约', '30': '待上门', '40': '待话务处理', '50': '待跟进', '60': '未成交', '90': '已完成'},
  };

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _tab.dispose();
    _commentInput.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
      _unauthorized = false;
    });
    try {
      final results = await Future.wait([
        orderApi.detail(widget.orderId),
        orderApi.flow(widget.orderId),
        orderApi.comments(widget.orderId),
      ]);
      if (!mounted) return;
      setState(() {
        _detail = results[0] as OrderDetail;
        _flow = results[1] as List<OrderFlowItem>;
        _comments = results[2] as List<OrderCommentItem>;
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

  Future<void> _sendComment() async {
    final text = _commentInput.text.trim();
    if (text.isEmpty) return;
    try {
      await orderApi.addComment(widget.orderId, text);
      _commentInput.clear();
      await _load();
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  List<OrderAction> get _businessActions {
    final actions = (_detail?.listItem.actions ?? const <OrderAction>[])
        .where((a) => a.code != 'delete' && a.code != 'adminEdit')
        .toList();
    return actions.take(2).toList();
  }

  void _runAction(OrderAction action) {
    switch (action.code) {
      case 'appoint':
        context.push('/order/${widget.orderId}/appoint').then((_) => _load());
      case 'visit':
        context.push('/order/${widget.orderId}/visit').then((_) => _load());
      case 'visitUpdate':
        context.push('/order/${widget.orderId}/visit?update=1').then((_) => _load());
      case 'dispatch':
        context.push('/order/${widget.orderId}/dispatch').then((_) => _load());
      case 'reassign':
        context.push('/order/${widget.orderId}/dispatch?reassign=1').then((_) => _load());
      case 'handle':
        context.push('/order/${widget.orderId}/handle').then((_) => _load());
      case 'reopen':
        _reopen();
      case 'archiveChange':
        _archiveChange();
      case 'recordUpdate':
        context.push('/order/${widget.orderId}/record').then((_) => _load());
      default:
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${action.label} 待接入')));
    }
  }

  Future<void> _reopen() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('激活订单'),
        content: const Text('激活后会回到待派单，由派单员重新派单，确定？'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('取消')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('激活')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await orderApi.reopen(widget.orderId);
      if (!mounted) return;
      refreshBus.notifyDataChanged();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('已激活')));
      _load();
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Future<void> _archiveChange() async {
    final current = _detail?.listItem.orderStatus ?? 0;
    final target = current == 50 ? 60 : 50;
    final targetName = target == 50 ? '待跟进' : '未成交';
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('状态互转'),
        content: Text('是否转为「$targetName」？'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('取消')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('确定')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await orderApi.archiveChange(widget.orderId, target);
      if (!mounted) return;
      refreshBus.notifyDataChanged();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('已转为$targetName')));
      _load();
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final item = _detail?.listItem;
    return Scaffold(
      appBar: AppBar(
        title: const Text('订单详情'),
        actions: [
          if (item != null)
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_horiz),
              itemBuilder: (context) {
                final items = <PopupMenuEntry<String>>[];
                final perm = ref.read(permissionProvider).maybeWhen(data: (p) => p, orElse: () => MyPerm(const {}));
                if (perm.has('adminEdit')) items.add(const PopupMenuItem(value: 'adminEdit', child: Text('修改')));
                if (perm.has('delete')) items.add(const PopupMenuItem(value: 'delete', child: Text('删除')));
                if (items.isEmpty) items.add(const PopupMenuItem(value: 'none', child: Text('无可操作项')));
                return items;
              },
              onSelected: (v) => _onMore(v),
            ),
        ],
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
              : Column(
                  children: [
                    if (item != null) _header(item),
                    TabBar(controller: _tab, tabs: const [Tab(text: '订单详情'), Tab(text: '流程记录'), Tab(text: '详细情况')]),
                    Expanded(
                      child: TabBarView(
                        controller: _tab,
                        children: [
                          RefreshIndicator(onRefresh: _load, child: _infoTab()),
                          RefreshIndicator(onRefresh: _load, child: _flowTab()),
                          RefreshIndicator(onRefresh: _load, child: _commentTab()),
                        ],
                      ),
                    ),
                  ],
                ),
      bottomNavigationBar: widget.deleted || item == null || _businessActions.isEmpty
          ? null
          : SafeArea(
              child: Container(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: AppTheme.line))),
                child: Row(
                  children: _businessActions
                      .map((a) => Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                              child: a.enabled
                                  ? FilledButton(onPressed: () => _runAction(a), child: Text(a.label))
                                  : FilledButton(onPressed: null, child: Text(a.label, overflow: TextOverflow.ellipsis)),
                            ),
                          ))
                      .toList(),
                ),
              ),
            ),
    );
  }

  Widget _header(OrderListItem item) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
      color: AppTheme.bg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(item.orderNo, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, letterSpacing: 0.3)),
              ),
              StatusTag(status: item.orderStatus, text: item.statusName),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.person_outline, size: 16, color: AppTheme.subText),
              const SizedBox(width: 4),
              Text(item.customerName, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
              const SizedBox(width: 16),
              const Icon(Icons.phone_outlined, size: 16, color: AppTheme.subText),
              const SizedBox(width: 4),
              Text(item.contactPhone, style: const TextStyle(fontSize: 14, color: AppTheme.primary)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _infoTab() {
    final d = _detail!;
    final status = d.listItem.orderStatus;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
      children: [
        _section('基础资料', [
          _kv('排单日期', d.str('scheduleDate')),
          _kv('客户姓名', d.listItem.customerName),
          _kv('可联系时间', d.str('availableTimeDesc')),
          _kv('区域', d.listItem.areaLabel),
          _kv('安装地址', d.str('installAddress')),
          _kv('联系电话', d.listItem.contactPhone),
          _kv('预约业务', d.listItem.businessType),
          _kv('到期时间', d.str('expiryDate')),
          _kv('主卡号码', d.str('primaryTelNo')),
        ]),
        const SizedBox(height: 12),
        _section('归属信息', [
          _kv('录单话务员', d.listItem.telemarketerName),
          _kv('最近派单员', d.str('dispatcherName')),
          _kv('当前收单员', d.listItem.agentName),
          _kv('当前责任人', d.listItem.handlerName),
        ]),
        const SizedBox(height: 12),
        _section('预约信息', [
          _kv('预约结果', d.appointResultName),
          _kv('预约上门时间', d.str('appointTime')),
          _kv('预约情况', d.str('appointDesc')),
        ]),
        const SizedBox(height: 12),
        _section('上门信息', [
          _kv('上门结果', d.visitResultName),
          _kv('上门日期', d.listItem.visitDate ?? ''),
          _kv('未成交原因', d.str('visitFailReason')),
          _kv('成交业务', d.str('dealtBusinessType')),
          _kv('携转情况', d.str('portingStatus')),
          _kv('客户实际姓名', d.str('customerRealName')),
          _kv('身份证号', d.str('customerIdNumber')),
          _kv('实缴额度', d.str('paidAmount')),
          _kv('是否乡下单', _yesNo(d.str('isRuralOrder'))),
          _kv('新开号码', d.str('newPhoneNo')),
          _kv('终端串码', d.str('deviceSerial')),
          _kv('宽带账号', d.str('broadbandAccount')),
          _kv('是否完工', d.str('isCompleted') == '1' ? '已完工' : '未完工'),
          _kv('话补', d.str('subsidyAmount')),
          _kv('工号', d.str('agencyNo')),
          _kv('是否纯新增', _yesNo(d.str('isNew'))),
        ]),
        if (status == 50 || status == 60) ...[
          const SizedBox(height: 12),
          _section(status == 50 ? '待跟进信息' : '未成交信息', [
            _kv('原因', d.str('archiveReason')),
            _kv('备注', d.str('archiveRemark')),
          ]),
        ],
        const SizedBox(height: 12),
        _section('备注', [_kv('备注', d.str('remark'))]),
      ],
    );
  }

  String _yesNo(String v) {
    if (v == '1') return '是';
    if (v == '0') return '否';
    return '-';
  }

  Widget _flowTab() {
    if (_flow.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: const [SizedBox(height: 260, child: Center(child: Text('暂无流程记录')))],
      );
    }
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
      itemCount: _flow.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final f = _flow[index];
        final time = DateFormat('yyyy-MM-dd HH:mm').format(DateTime.fromMillisecondsSinceEpoch(f.createdAt * 1000));
        final fields = _payloadFields(f.payload);
        return Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), border: Border.all(color: AppTheme.line)),
            child: Theme(
              data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                tilePadding: const EdgeInsets.symmetric(horizontal: 14),
                childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
                shape: const Border(),
                collapsedShape: const Border(),
                leading: const Icon(Icons.adjust, size: 16, color: AppTheme.primary),
                title: Text(
                  '【${f.actionName.isNotEmpty ? f.actionName : f.action}】${f.operatorName}',
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                subtitle: Text(time, style: const TextStyle(fontSize: 12, color: AppTheme.subText)),
                children: [
                  if (fields.isNotEmpty)
                    ...fields.entries.map((e) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 3),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(width: 96, child: Text(e.key, style: const TextStyle(fontSize: 12, color: AppTheme.subText))),
                              Expanded(child: Text(e.value, style: const TextStyle(fontSize: 12))),
                            ],
                          ),
                        )),
                  if (fields.isEmpty && f.remark.isEmpty)
                    const Align(alignment: Alignment.centerLeft, child: Text('无字段明细', style: TextStyle(fontSize: 12, color: AppTheme.subText))),
                  if (f.remark.isNotEmpty)
                    Align(alignment: Alignment.centerLeft, child: Text('备注：${f.remark}', style: const TextStyle(fontSize: 12))),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Map<String, String> _payloadFields(String payload) {
    if (payload.isEmpty) return const {};
    try {
      final decoded = jsonDecode(payload);
      if (decoded is! Map) return const {};
      final result = <String, String>{};
      decoded.forEach((k, v) {
        final key = '$k';
        if (v == null || '$v'.isEmpty) return;
        final label = _fieldLabels[key] ?? key;
        final rawValue = '$v';
        result[label] = _valueLabels[key]?[rawValue] ?? rawValue;
      });
      return result;
    } catch (_) {
      return const {};
    }
  }

  Widget _commentTab() {
    return Column(
      children: [
        Expanded(
          child: _comments.isEmpty
              ? ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: const [SizedBox(height: 240, child: Center(child: Text('暂无详细情况')))],
                )
              : ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(12),
                  itemCount: _comments.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final c = _comments[index];
                    final time = DateFormat('MM-dd HH:mm').format(DateTime.fromMillisecondsSinceEpoch(c.createdAt * 1000));
                    return Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppTheme.line)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(c.userName, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                              const Spacer(),
                              Text(time, style: const TextStyle(fontSize: 11, color: AppTheme.subText)),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(c.content, style: const TextStyle(fontSize: 14, height: 1.4)),
                        ],
                      ),
                    );
                  },
                ),
        ),
        SafeArea(
          child: Container(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
            decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: AppTheme.line))),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _commentInput,
                    maxLength: 500,
                    minLines: 1,
                    maxLines: 3,
                    decoration: const InputDecoration(hintText: '填写详细情况', counterText: '', isDense: true),
                  ),
                ),
                const SizedBox(width: 8),
                Consumer(
                  builder: (context, ref, _) {
                    final perm = ref.watch(permissionProvider).maybeWhen(data: (p) => p, orElse: () => MyPerm(const {}));
                    if (!perm.has('commentAdd')) return const SizedBox.shrink();
                    return FilledButton(onPressed: _sendComment, child: const Text('发表'));
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _onMore(String value) {
    switch (value) {
      case 'adminEdit':
        if (_detail != null) {
          context.push('/order/${widget.orderId}/edit', extra: _detail).then((_) => _load());
        }
      case 'delete':
        _confirmDelete();
      default:
        break;
    }
  }

  Future<void> _confirmDelete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('删除订单'),
        content: const Text('删除后可在已删除订单里查看，确定删除？'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('取消')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('删除')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await orderApi.delete(widget.orderId);
      if (!mounted) return;
      refreshBus.notifyDataChanged();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('已删除')));
      context.pop();
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Widget _section(String title, List<Widget> children) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppTheme.line)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(width: 3, height: 14, decoration: BoxDecoration(color: AppTheme.primary, borderRadius: BorderRadius.circular(2))),
              const SizedBox(width: 8),
              Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
            ],
          ),
          const SizedBox(height: 10),
          ...children,
        ],
      ),
    );
  }

  Widget _kv(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 88, child: Text(label, style: const TextStyle(fontSize: 12, color: AppTheme.subText))),
          Expanded(child: Text(value.isEmpty ? '-' : value, style: const TextStyle(fontSize: 14))),
        ],
      ),
    );
  }
}