import 'package:flutter/material.dart';

/// 订单状态标签
class StatusTag extends StatelessWidget {
  const StatusTag({super.key, required this.status, required this.text});

  final int status;
  final String text;

  static const _colors = <int, Color>{
    10: Color(0xFF8C8C8C),
    20: Color(0xFF1677FF),
    30: Color(0xFF722ED1),
    40: Color(0xFFFA8C16),
    50: Color(0xFF13A8A8),
    60: Color(0xFF8C8C8C),
    90: Color(0xFF52C41A),
  };

  @override
  Widget build(BuildContext context) {
    final color = _colors[status] ?? const Color(0xFF8C8C8C);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(text, style: TextStyle(fontSize: 12, color: color)),
    );
  }
}