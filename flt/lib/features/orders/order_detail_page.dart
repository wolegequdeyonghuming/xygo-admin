import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/api/order_api.dart';
import '../../core/http/api_exception.dart';
import '../../core/perms/permission_controller.dart';
import '../../models/order.dart';

/// 订单详情：三个 tab，底部最多两个业务按钮
class OrderDetailPage extends ConsumerStatefulWidget {
  const OrderDetailPage({super.key, required this.orderId});

  final String orderId;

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
  final _commentInput = TextEditingController();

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
      default:
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${action.label} 待接入')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final item = _detail?.listItem;
    return Scaffold(
      appBar: AppBar(
        title: Text(item?.orderNo ?? '订单详情'),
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
        bottom: TabBar(controller: _tab, tabs: const [Tab(text: '订单详情'), Tab(text: '流程记录'), Tab(text: '详细情况')]),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [Text(_error!), TextButton(onPressed: _load, child: const Text('重试'))]))
              : TabBarView(
                  controller: _tab,
                  children: [
                    RefreshIndicator(onRefresh: _load, child: _infoTab()),
                    RefreshIndicator(onRefresh: _load, child: _flowTab()),
                    RefreshIndicator(onRefresh: _load, child: _commentTab()),
                  ],
                ),
      bottomNavigationBar: item == null || _businessActions.isEmpty
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                child: Row(
                  children: _businessActions
                      .map((a) => Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                              child: a.enabled
                                  ? FilledButton(onPressed: () => _runAction(a), child: Text(a.label))
                                  : FilledButton(
                                      onPressed: null,
                                      child: Text(a.label, overflow: TextOverflow.ellipsis),
                                    ),
                            ),
                          ))
                      .toList(),
                ),
              ),
            ),
    );
  }

  Widget _infoTab() {
    final d = _detail!;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(12),
      children: [
        _section('客户信息', [
          _kv('客户姓名', d.listItem.customerName),
          _kv('联系电话', d.listItem.contactPhone),
          _kv('区县', d.listItem.areaLabel),
          _kv('安装地址', d.str('installAddress')),
          _kv('预约业务', d.listItem.businessType),
          _kv('可联系时间', d.str('availableTimeDesc')),
        ]),
        const SizedBox(height: 10),
        _section('预约信息', [
          _kv('预约结果', d.appointResultName),
          _kv('预约上门时间', d.str('appointTime')),
          _kv('预约情况', d.str('appointDesc')),
        ]),
        const SizedBox(height: 10),
        _section('上门信息', [
          _kv('上门结果', d.visitResultName),
          _kv('上门日期', d.listItem.visitDate ?? ''),
          _kv('未成交原因', d.str('visitFailReason')),
          _kv('成交业务', d.str('dealtBusinessType')),
          _kv('宽带账号', d.str('broadbandAccount')),
          _kv('设备串码', d.str('deviceSerial')),
        ]),
        const SizedBox(height: 10),
        _section('归属信息', [
          _kv('录单话务员', d.listItem.telemarketerName),
          _kv('收单员', d.listItem.agentName),
          _kv('当前责任人', d.listItem.handlerName),
        ]),
        const SizedBox(height: 10),
        _section('备注', [_kv('备注', d.str('remark'))]),
      ],
    );
  }

  Widget _flowTab() {
    if (_flow.isEmpty) {
      return ListView(physics: const AlwaysScrollableScrollPhysics(), children: const [SizedBox(height: 240, child: Center(child: Text('暂无流程记录')))]);
    }
    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(12),
      itemCount: _flow.length,
      itemBuilder: (context, index) {
        final f = _flow[index];
        final time = DateFormat('yyyy-MM-dd HH:mm').format(DateTime.fromMillisecondsSinceEpoch(f.createdAt * 1000));
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 4),
                child: Icon(Icons.circle, size: 8, color: Color(0xFF1677FF)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('【${f.actionName}】${f.operatorName}  $time', style: const TextStyle(fontSize: 13)),
                    if (f.remark.isNotEmpty)
                      Text(f.remark, style: const TextStyle(fontSize: 12, color: Color(0xFF646A73))),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _commentTab() {
    return Column(
      children: [
        Expanded(
          child: _comments.isEmpty
              ? ListView(physics: const AlwaysScrollableScrollPhysics(), children: const [SizedBox(height: 200, child: Center(child: Text('暂无详细情况')))])
              : ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(12),
                  itemCount: _comments.length,
                  itemBuilder: (context, index) {
                    final c = _comments[index];
                    final time = DateFormat('MM-dd HH:mm').format(DateTime.fromMillisecondsSinceEpoch(c.createdAt * 1000));
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${c.userName}  $time', style: const TextStyle(fontSize: 12, color: Color(0xFF9096A0))),
                          const SizedBox(height: 2),
                          Text(c.content, style: const TextStyle(fontSize: 14)),
                        ],
                      ),
                    );
                  },
                ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _commentInput,
                    maxLength: 500,
                    decoration: const InputDecoration(hintText: '填写详细情况', counterText: ''),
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
        context.push('/order/${widget.orderId}/edit').then((_) => _load());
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
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('已删除')));
      context.pop();
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Widget _section(String title, List<Widget> children) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
            const SizedBox(height: 10),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _kv(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 88, child: Text(label, style: const TextStyle(fontSize: 13, color: Color(0xFF9096A0)))),
          Expanded(child: Text(value.isEmpty ? '-' : value, style: const TextStyle(fontSize: 13))),
        ],
      ),
    );
  }
}