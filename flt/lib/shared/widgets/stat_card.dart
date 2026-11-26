import 'package:flutter/material.dart';

import '../../app/theme.dart';

/// 首页统计数字卡片：选中态高亮，点击切换
class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.label,
    required this.value,
    required this.selected,
    required this.onTap,
    this.icon,
    this.warning = false,
  });

  final String label;
  final int value;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;
  final bool warning;

  @override
  Widget build(BuildContext context) {
    final accent = warning ? const Color(0xFFE5484D) : AppTheme.primary;
    return Material(
      color: selected ? accent : Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: selected ? accent : AppTheme.line),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 12,
                      color: selected ? Colors.white.withValues(alpha: 0.85) : AppTheme.subText,
                    ),
                  ),
                  const Spacer(),
                  if (icon != null)
                    Icon(icon, size: 15, color: selected ? Colors.white.withValues(alpha: 0.8) : AppTheme.subText),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                '$value',
                style: TextStyle(
                  fontSize: 26,
                  height: 1.1,
                  fontWeight: FontWeight.w700,
                  color: selected ? Colors.white : AppTheme.text,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
