import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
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
      if (_selected == index) {
        _selected = null;
        _statuses = const [];
      } else {
        _selected = index;
        _statuses = statuses;
      }
    });
  }

  List<({String label, int value, List<int> statuses, IconData icon, bool warn})> _cards(MyPerm perm) {
    final isAgent = perm.isAdmin || perm.has('appoint') || perm.has('visit');
    if (isAgent) {
      return [
        (label: '今日上门', value: _stats.value('todayVisit'), statuses: const [], icon: Icons.today_outlined, warn: false),
        (label: '今日完成', value: _stats.value('todayCompleted'), statuses: const [90], icon: Icons.check_circle_outline, warn: false),
        (label: '待预约', value: _stats.value('pendingAppoint'), statuses: const [20], icon: Icons.event_available_outlined, warn: true),
        (label: '待上门', value: _stats.value('pendingVisit'), statuses: const [30], icon: Icons.directions_walk_outlined, warn: true),
        (label: '已完成', value: _stats.value('completed'), statuses: const [90], icon: Icons.verified_outlined, warn: false),
      ];
    }
    if (perm.has('record')) {
      return [
        (label: '今日录单', value: _stats.value('todayRecord'), statuses: const [], icon: Icons.today_outlined, warn: false),
        (label: '本月录单', value: _stats.value('monthRecord'), statuses: const [], icon: Icons.date_range_outlined, warn: false),
        (label: '所有录单', value: _stats.value('allRecord'), statuses: const [], icon: Icons.folder_open_outlined, warn: false),
      ];
    }
    if (perm.has('dispatch')) {
      return [
        (label: '待派单', value: _stats.value('pendingDispatch'), statuses: const [10], icon: Icons.assignment_outlined, warn: true),
        (label: '已派单', value: _stats.value('dispatched'), statuses: const [], icon: Icons.send_outlined, warn: false),
      ];
    }
    return const [];
  }

  @override
  Widget build(BuildContext context) {
    final permState = ref.watch(permissionProvider);
    final perm = permState.maybeWhen(data: (p) => p, orElse: () => MyPerm(const {}));
    final cards = _cards(perm);

    return Scaffold(
      appBar: AppBar(
        title: const Text('首页'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppTheme.line),
        ),
      ),
      body: Column(
        children: [
          if (_loading)
            const Padding(padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator()))
          else if (cards.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  const gap = 10.0;
                  final columns = cards.length >= 4 ? 2 : cards.length;
                  final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
                  return Wrap(
                    spacing: gap,
                    runSpacing: gap,
                    children: List.generate(cards.length, (i) {
                      final c = cards[i];
                      return SizedBox(
                        width: width,
                        child: StatCard(
                          label: c.label,
                          value: c.value,
                          selected: _selected == i,
                          icon: c.icon,
                          warning: c.warn,
                          onTap: () => _select(i, c.statuses),
                        ),
                      );
                    }),
                  );
                },
              ),
            ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: OrderPagedList(key: _listKey, statuses: _statuses, emptyText: _selected == null ? '暂无订单' : '该分类暂无订单'),
            ),
          ),
        ],
      ),
    );
  }
}
