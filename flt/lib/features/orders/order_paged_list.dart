import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../core/api/order_api.dart';
import '../../core/http/api_exception.dart';
import '../../models/order.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/order_card.dart';

/// 可复用的订单分页列表：下拉刷新 + 上滑加载 + 每页 10 条
class OrderPagedList extends ConsumerStatefulWidget {
  const OrderPagedList({
    super.key,
    this.statuses = const [],
    this.keyword,
    this.orderNo,
    this.onlyMine = false,
    this.deleted = false,
    this.scheduleStart,
    this.scheduleEnd,
    this.createdDateStart,
    this.createdDateEnd,
    this.visitDateStart,
    this.visitDateEnd,
    this.lastActionStart,
    this.lastActionEnd,
    this.hasAgent = false,
    this.onRefreshed,
    this.onTapOrder,
    this.emptyText = '暂无订单',
  });

  final List<int> statuses;
  final String? keyword;
  final String? orderNo;
  final bool onlyMine;
  final bool deleted;
  final String? scheduleStart;
  final String? scheduleEnd;
  final String? createdDateStart;
  final String? createdDateEnd;
  final String? visitDateStart;
  final String? visitDateEnd;
  final String? lastActionStart;
  final String? lastActionEnd;
  final bool hasAgent;
  final VoidCallback? onRefreshed;
  final void Function(OrderListItem item)? onTapOrder;
  final String emptyText;

  @override
  ConsumerState<OrderPagedList> createState() => OrderPagedListState();
}

class OrderPagedListState extends ConsumerState<OrderPagedList> {
  final _controller = ScrollController();
  final _items = <OrderListItem>[];

  int _page = 1;
  int _total = 0;
  bool _loading = true;
  bool _loadingMore = false;
  bool _hasMore = true;
  String? _error;
  bool _unauthorized = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onScroll);
    _reload();
  }

  @override
  void didUpdateWidget(covariant OrderPagedList oldWidget) {
    super.didUpdateWidget(oldWidget);
    final changed = oldWidget.statuses.join(',') != widget.statuses.join(',') ||
        oldWidget.keyword != widget.keyword ||
        oldWidget.orderNo != widget.orderNo ||
        oldWidget.scheduleStart != widget.scheduleStart ||
        oldWidget.scheduleEnd != widget.scheduleEnd ||
        oldWidget.createdDateStart != widget.createdDateStart ||
        oldWidget.createdDateEnd != widget.createdDateEnd ||
        oldWidget.visitDateStart != widget.visitDateStart ||
        oldWidget.visitDateEnd != widget.visitDateEnd ||
        oldWidget.lastActionStart != widget.lastActionStart ||
        oldWidget.lastActionEnd != widget.lastActionEnd ||
        oldWidget.hasAgent != widget.hasAgent;
    if (changed) _reload();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_controller.hasClients) return;
    final pos = _controller.position;
    if (pos.pixels >= pos.maxScrollExtent - 200) {
      _loadMore();
    }
  }

  Future<void> _reload() async {
    widget.onRefreshed?.call();
    setState(() {
      _loading = true;
      _error = null;
      _unauthorized = false;
      _page = 1;
      _hasMore = true;
    });
    try {
      final res = await orderApi.list(
        page: 1,
        statuses: widget.statuses,
        keyword: widget.keyword,
        orderNo: widget.orderNo,
        onlyMine: widget.onlyMine,
        deleted: widget.deleted,
        hasAgent: widget.hasAgent,
        createdDateStart: widget.createdDateStart,
        createdDateEnd: widget.createdDateEnd,
        visitDateStart: widget.visitDateStart,
        visitDateEnd: widget.visitDateEnd,
        lastActionStart: widget.lastActionStart,
        lastActionEnd: widget.lastActionEnd,
      );
      if (!mounted) return;
      setState(() {
        _items
          ..clear()
          ..addAll(res.list);
        _total = res.total;
        _hasMore = res.hasMore;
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

  Future<void> _loadMore() async {
    if (_loadingMore || !_hasMore || _loading) return;
    _loadingMore = true;
    try {
      final next = _page + 1;
      final res = await orderApi.list(
        page: next,
        statuses: widget.statuses,
        keyword: widget.keyword,
        orderNo: widget.orderNo,
        onlyMine: widget.onlyMine,
        deleted: widget.deleted,
        hasAgent: widget.hasAgent,
        createdDateStart: widget.createdDateStart,
        createdDateEnd: widget.createdDateEnd,
        visitDateStart: widget.visitDateStart,
        visitDateEnd: widget.visitDateEnd,
        lastActionStart: widget.lastActionStart,
        lastActionEnd: widget.lastActionEnd,
      );
      if (!mounted) return;
      setState(() {
        _page = next;
        _items.addAll(res.list);
        _hasMore = res.hasMore;
      });
    } on UnauthorizedException catch (e) {
      if (mounted) {
        setState(() {
          _error = e.message;
          _unauthorized = true;
          _items.clear();
        });
      }
    } catch (_) {
      // 加载更多失败不打断列表
    } finally {
      _loadingMore = false;
    }
  }

  Future<void> refresh() => _reload();

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null && _items.isEmpty) {
      return EmptyState(
        text: _error!,
        onRelogin: _unauthorized ? () => context.go('/login') : null,
        onRetry: _unauthorized ? null : _reload,
      );
    }
    if (_items.isEmpty) {
      return RefreshIndicator(
        onRefresh: _reload,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [SizedBox(height: 260, child: EmptyState(text: widget.emptyText))],
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: _reload,
      child: ListView.separated(
        controller: _controller,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
        itemCount: _items.length + 1,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          if (index == _items.length) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: _hasMore
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : Text('共 $_total 条', style: const TextStyle(fontSize: 12, color: AppTheme.subText)),
              ),
            );
          }
          final item = _items[index];
          return OrderCard(
            item: item,
            onTap: () {
              if (widget.onTapOrder != null) {
                widget.onTapOrder!(item);
              } else {
                context.push('/order/${item.id}');
              }
            },
            onAction: (action) => _runAction(action, item),
          );
        },
      ),
    );
  }

  void _runAction(OrderAction action, OrderListItem item) {
    switch (action.code) {
      case 'appoint':
        context.push('/order/${item.id}/appoint');
      case 'visit':
        context.push('/order/${item.id}/visit');
      case 'visitUpdate':
        context.push('/order/${item.id}/visit?update=1');
      default:
        context.push('/order/${item.id}');
    }
  }
}