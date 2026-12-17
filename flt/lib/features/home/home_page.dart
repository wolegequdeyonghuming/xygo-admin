import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../app/theme.dart';
import '../../core/api/order_api.dart';
import '../../core/perms/permission_controller.dart';
import '../../core/refresh/refresh_bus.dart';
import '../../core/site/site_info.dart';
import '../../core/ws/notice_center.dart';
import '../../core/ws/notice_socket.dart';
import '../../models/order.dart';
import '../../shared/widgets/stat_card.dart';
import '../orders/order_paged_list.dart';

/// 首页：上统计、下列表
class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _StatFilter {
  const _StatFilter({
    this.statuses = const [],
    this.createdStart,
    this.createdEnd,
    this.visitStart,
    this.visitEnd,
    this.lastActionStart,
    this.lastActionEnd,
    this.hasAgent = false,
  });

  final List<int> statuses;
  final String? createdStart;
  final String? createdEnd;
  final String? visitStart;
  final String? visitEnd;
  final String? lastActionStart;
  final String? lastActionEnd;
  final bool hasAgent;
}

class _HomePageState extends ConsumerState<HomePage> with WidgetsBindingObserver {
  OrderStats _stats = OrderStats.empty();
  int? _selected;
  _StatFilter _filter = const _StatFilter();
  bool _loading = true;
  int _refreshTick = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadStats();
    // 进入首页拉一次未读
    Future.microtask(() {
      ref.read(unreadProvider.notifier).refresh();
    });
    // WS 收消息未读 +1
    noticeSocket.onNotice = (msg) {
      if (mounted) ref.read(unreadProvider.notifier).increment();
    };
    refreshBus.home.addListener(_onHomeRefresh);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    refreshBus.home.removeListener(_onHomeRefresh);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // 从后台切回前台时也刷新
    if (state == AppLifecycleState.resumed) _refreshAfterReturn();
  }

  void _onHomeRefresh() {
    if (!mounted) return;
    _loadStats();
    setState(() => _refreshTick++);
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

  /// 回到首页后刷新：统计 + 列表
  void _refreshAfterReturn() {
    if (!mounted) return;
    _loadStats();
    setState(() => _refreshTick++);
  }

  void _select(int index, _StatFilter filter) {
    setState(() {
      if (_selected == index) {
        _selected = null;
        _filter = const _StatFilter();
      } else {
        _selected = index;
        _filter = filter;
      }
    });
  }

  List<({String label, int value, _StatFilter filter, IconData icon, bool warn})> _cards(MyPerm perm) {
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final now = DateTime.now();
    final monthStart = DateFormat('yyyy-MM-dd').format(DateTime(now.year, now.month, 1));
    final isAgent = perm.isAdmin || perm.has('appoint') || perm.has('visit');

    if (isAgent) {
      return [
        (label: '今日上门', value: _stats.value('todayVisit'), filter: _StatFilter(visitStart: today, visitEnd: today), icon: Icons.today_outlined, warn: false),
        (label: '今日完成', value: _stats.value('todayCompleted'), filter: _StatFilter(statuses: [90], lastActionStart: today, lastActionEnd: today), icon: Icons.check_circle_outline, warn: false),
        (label: '待预约', value: _stats.value('pendingAppoint'), filter: const _StatFilter(statuses: [20]), icon: Icons.event_available_outlined, warn: true),
        (label: '待上门', value: _stats.value('pendingVisit'), filter: const _StatFilter(statuses: [30]), icon: Icons.directions_walk_outlined, warn: true),
        (label: '已完成', value: _stats.value('completed'), filter: const _StatFilter(statuses: [90]), icon: Icons.verified_outlined, warn: false),
      ];
    }
    if (perm.has('record')) {
      return [
        (label: '今日录单', value: _stats.value('todayRecord'), filter: _StatFilter(createdStart: today, createdEnd: today), icon: Icons.today_outlined, warn: false),
        (label: '本月录单', value: _stats.value('monthRecord'), filter: _StatFilter(createdStart: monthStart, createdEnd: today), icon: Icons.date_range_outlined, warn: false),
        (label: '所有录单', value: _stats.value('allRecord'), filter: const _StatFilter(), icon: Icons.folder_open_outlined, warn: false),
      ];
    }
    if (perm.has('dispatch')) {
      return [
        (label: '待派单', value: _stats.value('pendingDispatch'), filter: const _StatFilter(statuses: [10]), icon: Icons.assignment_outlined, warn: true),
        (label: '已派单', value: _stats.value('dispatched'), filter: const _StatFilter(hasAgent: true), icon: Icons.send_outlined, warn: false),
      ];
    }
    return const [];
  }

  /// 五个统计按 2 + 3 排：前两个大卡，后三个小卡
  Widget _statsGrid(List<({String label, int value, _StatFilter filter, IconData icon, bool warn})> cards) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 10.0;
        Widget card(int i, double width) {
          final c = cards[i];
          return SizedBox(
            width: width,
            child: StatCard(
              label: c.label,
              value: c.value,
              selected: _selected == i,
              icon: c.icon,
              warning: c.warn,
              onTap: () => _select(i, c.filter),
            ),
          );
        }

        if (cards.length == 5) {
          final half = (constraints.maxWidth - gap) / 2;
          final third = (constraints.maxWidth - gap * 2) / 3;
          return Column(
            children: [
              Row(children: [card(0, half), const SizedBox(width: gap), card(1, half)]),
              const SizedBox(height: gap),
              Row(children: [card(2, third), const SizedBox(width: gap), card(3, third), const SizedBox(width: gap), card(4, third)]),
            ],
          );
        }
        final width = (constraints.maxWidth - gap * (cards.length - 1)) / cards.length;
        return Row(children: List.generate(cards.length, (i) => card(i, width)));
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final permState = ref.watch(permissionProvider);
    final perm = permState.maybeWhen(data: (p) => p, orElse: () => MyPerm(const {}));
    final cards = _cards(perm);
    final showRecord = perm.has('record');
    final statuses = _filter.statuses.isEmpty ? const <int>[] : _filter.statuses;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset('assets/images/logo.webp', width: 28, height: 28, fit: BoxFit.cover),
            ),
            const SizedBox(width: 8),
            Consumer(
              builder: (context, ref, _) {
                final site = ref.watch(siteInfoProvider);
                return Text(site.siteName, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700));
              },
            ),
          ],
        ),
        actions: [
          Consumer(
            builder: (context, ref, _) {
              final unread = ref.watch(unreadProvider);
              return IconButton(
                tooltip: '消息',
                icon: Badge(
                  isLabelVisible: unread > 0,
                  label: Text(unread > 99 ? '99+' : '$unread'),
                  child: const Icon(Icons.notifications_none),
                ),
                onPressed: () {
                  ref.read(unreadProvider.notifier).clear();
                  context.push('/notice').then((_) => _refreshAfterReturn());
                },
              );
            },
          ),
        ],
        bottom: PreferredSize(preferredSize: const Size.fromHeight(1), child: Container(height: 1, color: AppTheme.line)),
      ),
      body: Column(
        children: [
          if (_loading)
            const Padding(padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator()))
          else if (cards.isNotEmpty)
            Padding(padding: const EdgeInsets.fromLTRB(12, 12, 12, 4), child: _statsGrid(cards)),
          Expanded(
            child: OrderPagedList(
              refreshTick: _refreshTick,
              statuses: statuses,
              createdDateStart: _filter.createdStart,
              createdDateEnd: _filter.createdEnd,
              visitDateStart: _filter.visitStart,
              visitDateEnd: _filter.visitEnd,
              lastActionStart: _filter.lastActionStart,
              lastActionEnd: _filter.lastActionEnd,
              hasAgent: _filter.hasAgent,
              onRefreshed: _loadStats,
              emptyText: _selected == null ? '暂无订单' : '该分类暂无订单',
            ),
          ),
          if (showRecord)
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(0, 8, 0, 12),
                child: SizedBox(
                  width: MediaQuery.sizeOf(context).width * 0.8,
                  height: 48,
                  child: FilledButton.icon(
                    onPressed: () => context.push('/order/new').then((_) => _refreshAfterReturn()),
                    icon: const Icon(Icons.add_circle_outline, size: 18),
                    label: const Text('录单'),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}