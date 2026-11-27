import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/notice_api.dart';

/// 未读通知数（StateNotifier 方式，避免 StateProvider 的 notifier 访问限制）
class UnreadController extends StateNotifier<int> {
  UnreadController() : super(0);

  void set(int value) {
    if (value < 0) value = 0;
    state = value;
  }

  void increment() => state++;

  void clear() => state = 0;

  Future<void> refresh() async {
    try {
      final count = await noticeApi.unreadCount();
      set(count);
    } catch (_) {
      // 拉不到不打断
    }
  }
}

final unreadProvider = StateNotifierProvider<UnreadController, int>((ref) => UnreadController());
