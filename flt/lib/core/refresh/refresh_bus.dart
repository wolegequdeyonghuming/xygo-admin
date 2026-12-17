import 'package:flutter/foundation.dart';

/// 全局刷新通知：首页与订单列表页各自监听，数据变化或回到页面时刷新
class RefreshBus {
  /// 首页（统计 + 列表）
  final ValueNotifier<int> home = ValueNotifier<int>(0);

  /// 订单列表页
  final ValueNotifier<int> orders = ValueNotifier<int>(0);

  /// 回到首页时调用
  void notifyHome() => home.value++;

  /// 提交类操作成功后调用：首页与订单列表页一起刷新
  void notifyDataChanged() {
    home.value++;
    orders.value++;
  }
}

final refreshBus = RefreshBus();
