import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/order_api.dart';
import '../../core/perms/permission_controller.dart';
import '../../models/order.dart';
import '../../shared/widgets/stat_card.dart';
import '../orders/order_paged_list.dart';

/// 首页：上统计、下列表
class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  OrderStats _stats = OrderStats.empty();
  int? _selected;
  List<int> _statuses = const [];
  bool _loading = true;
  final _listKey = GlobalKey<OrderPagedListState>();

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    try {
      final stats = await orderApi.stats();
      if (mounted) setState(() => _stats = stats);
    } catch (_) {
      // 统计失败不挡列表
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _select(int index, List<int> statuses) {
    setState(() {
      _selected = _selected == index ? null : index;
      _statuses = _selected == null ? const [] : statuses;
    });
    _listKey.currentState?.refresh();
  }

  List<Widget> _statCards(MyPerm perm) {
    final cards = <Widget>[];
    final isAgent = perm.isAdmin || perm.has('appoint') || perm.has('visit');
    if (isAgent) {
      cards.add(StatCard(label: '今日上门', value: _stats.value('todayVisit'), selected: _selected == 0, onTap: () => _select(0, const [])));
      cards.add(StatCard(label: '今日完成', value: _stats.value('todayCompleted'), selected: _selected == 1, onTap: () => _select(1, const [90])));
      cards.add(StatCard(label: '待预约', value: _stats.value('pendingAppoint'), selected: _selected == 2, onTap: () => _select(2, const [20])));
      cards.add(StatCard(label: '待上门', value: _stats.value('pendingVisit'), selected: _selected == 3, onTap: () => _select(3, const [30])));
      cards.add(StatCard(label: '已完成', value: _stats.value('completed'), selected: _selected == 4, onTap: () => _select(4, const [90])));
    } else if (perm.has('record')) {
      cards.add(StatCard(label: '今日录单', value: _stats.value('todayRecord'), selected: _selected == 0, onTap: () => _select(0, const [])));
      cards.add(StatCard(label: '本月录单', value: _stats.value('monthRecord'), selected: _selected == 1, onTap: () => _select(1, const [])));
      cards.add(StatCard(label: '所有录单', value: _stats.value('allRecord'), selected: _selected == 2, onTap: () => _select(2, const [])));
    } else if (perm.has('dispatch')) {
      cards.add(StatCard(label: '待派单', value: _stats.value('pendingDispatch'), selected: _selected == 0, onTap: () => _select(0, const [10])));
      cards.add(StatCard(label: '已派单', value: _stats.value('dispatched'), selected: _selected == 1, onTap: () => _select(1, const [])));
    }
    return cards;
  }

  @override
  Widget build(BuildContext context) {
    final permState = ref.watch(permissionProvider);
    final perm = permState.maybeWhen(data: (p) => p, orElse: () => MyPerm(const {}));
    final cards = _statCards(perm);
    return Scaffold(
      appBar: AppBar(title: const Text('首页')),
      body: Column(
        children: [
          if (_loading)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (cards.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
              child: Wrap(spacing: 8, runSpacing: 8, children: cards.map((c) => SizedBox(width: (MediaQuery.sizeOf(context).width - 24 - 8) / 2, child: c)).toList()),
            ),
          Expanded(
            child: OrderPagedList(key: _listKey, statuses: _statuses),
          ),
        ],
      ),
    );
  }
}