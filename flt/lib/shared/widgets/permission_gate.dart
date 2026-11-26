import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/perms/permission_controller.dart';

/// 权限门：没权限的按钮直接不渲染，不置灰不占位。
class PermissionGate extends ConsumerWidget {
  const PermissionGate({super.key, required this.perm, required this.child});

  final String perm;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(permissionProvider);
    final allowed = state.maybeWhen(data: (p) => p.has(perm), orElse: () => false);
    if (!allowed) return const SizedBox.shrink();
    return child;
  }
}
