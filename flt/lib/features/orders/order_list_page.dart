import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/perms/permission_controller.dart';
import '../../models/order.dart';
import 'order_paged_list.dart';

/// 订单页：搜索 + 状态 tab + 列表
class OrderListPage extends ConsumerStatefulWidget {
  const OrderListPage({super.key});

  @override
  ConsumerState<OrderListPage> createState() => _OrderListPageState();
}

class _OrderListPageState extends ConsumerState<OrderListPage> {
  final _search = TextEditingController();
  String _keyword = '';
  int _tab = 0;
  final _listKey = GlobalKey<OrderPagedListState>();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<({String label, List<int> statuses})> _tabs(MyPerm perm) {
    if (perm.isAdmin || perm.has('appoint') || perm.has('visit')) {
      return const [
        (label: '待预约', statuses: [20]),
        (label: '待上门', statuses: [30]),
        (label: '已完成', statuses: [90]),
      ];
    }
    if (perm.has('record')) {
      return const [
        (label: '订单', statuses: []),
        (label: '待跟进', statuses: [50]),
        (label: '未成交', statuses: [60]),
      ];
    }
    if (perm.has('dispatch')) {
      return const [(label: '订单', statuses: [])];
    }
    return const [(label: '订单', statuses: [])];
  }

  @override
  Widget build(BuildContext context) {
    final permState = ref.watch(permissionProvider);
    final perm = permState.maybeWhen(data: (p) => p, orElse: () => MyPerm(const {}));
    final tabs = _tabs(perm);
    final statuses = tabs.isEmpty ? const <int>[] : tabs[_tab.clamp(0, tabs.length - 1)].statuses;

    return Scaffold(
      appBar: AppBar(title: const Text('订单')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
            child: TextField(
              controller: _search,
              decoration: InputDecoration(
                hintText: '单号 / 客户 / 电话',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _keyword.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear, size: 18),
                        onPressed: () {
                          _search.clear();
                          setState(() => _keyword = '');
                          _listKey.currentState?.refresh();
                        },
                      ),
              ),
              onSubmitted: (v) {
                setState(() => _keyword = v.trim());
                _listKey.currentState?.refresh();
              },
            ),
          ),
          if (tabs.length > 1)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: List.generate(tabs.length, (i) {
                  final active = i == _tab;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(tabs[i].label),
                      selected: active,
                      onSelected: (_) {
                        setState(() => _tab = i);
                        _listKey.currentState?.refresh();
                      },
                    ),
                  );
                }),
              ),
            ),
          Expanded(
            child: OrderPagedList(
              key: _listKey,
              statuses: statuses,
              keyword: _keyword.isEmpty ? null : _keyword,
            ),
          ),
        ],
      ),
    );
  }
}