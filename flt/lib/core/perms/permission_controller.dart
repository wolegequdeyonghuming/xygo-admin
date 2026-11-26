import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/order.dart';
import '../http/api_client.dart';

/// 权限：登录后拉一次 my-perm，存内存，下拉刷新时重拉，不落盘。
class PermissionController extends StateNotifier<AsyncValue<MyPerm>> {
  PermissionController() : super(const AsyncValue.loading());

  Future<void> load() async {
    state = const AsyncValue.loading();
    try {
      final perm = await apiClient.get<MyPerm>(
        '/order/my-perm',
        parser: (data) => MyPerm.fromJson(
          ((data as Map)['perms'] as Map?)?.cast<String, dynamic>() ?? const {},
        ),
      );
      state = AsyncValue.data(perm);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  void reset() {
    state = const AsyncValue.loading();
  }

  Future<void> refresh() => load();
}

final permissionProvider =
    StateNotifierProvider<PermissionController, AsyncValue<MyPerm>>((ref) => PermissionController());

/// 便捷读取某个权限
extension PermissionX on WidgetRef {
  bool can(String key) {
    final perm = read(permissionProvider);
    return perm.maybeWhen(data: (p) => p.has(key), orElse: () => false);
  }

  bool get isAdmin {
    final perm = read(permissionProvider);
    return perm.maybeWhen(data: (p) => p.isAdmin, orElse: () => false);
  }
}
