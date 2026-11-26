import 'package:flutter/material.dart';

/// 手机壳：只做移动宽度，桌面打开居中显示，不铺满。
class PhoneShell extends StatelessWidget {
  const PhoneShell({super.key, required this.child});

  final Widget child;

  static const maxWidth = 430.0;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width <= maxWidth) return child;
    return ColoredBox(
      color: const Color(0xFFEDEFF2),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: maxWidth),
          child: ClipRect(child: child),
        ),
      ),
    );
  }
}
