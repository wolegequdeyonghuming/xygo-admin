import 'package:flutter/material.dart';

/// 空状态
class EmptyState extends StatelessWidget {
  const EmptyState({super.key, this.text = '暂无数据', this.onRetry, this.onRelogin});

  final String text;
  final VoidCallback? onRetry;
  final VoidCallback? onRelogin;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.inbox_outlined, size: 56, color: Color(0xFFBFC4CC)),
          const SizedBox(height: 12),
          Text(text, style: const TextStyle(color: Color(0xFF9096A0))),
          if (onRelogin != null) ...[
            const SizedBox(height: 16),
            OutlinedButton(onPressed: onRelogin, child: const Text('重新登录')),
          ] else if (onRetry != null) ...[
            const SizedBox(height: 16),
            OutlinedButton(onPressed: onRetry, child: const Text('重试')),
          ],
        ],
      ),
    );
  }
}
