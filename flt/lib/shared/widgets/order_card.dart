import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/theme.dart';
import '../../models/order.dart';
import 'status_tag.dart';

/// 订单卡片
class OrderCard extends StatelessWidget {
  const OrderCard({super.key, required this.item, required this.onTap, this.onAction});

  final OrderListItem item;
  final VoidCallback onTap;
  final void Function(OrderAction action)? onAction;

  @override
  Widget build(BuildContext context) {
    // 卡片只显示待办类业务动作，编辑完工这类补充动作不占卡片位置
    final business = {'appoint', 'visit', 'dispatch', 'reassign', 'handle', 'reopen', 'archiveChange'};
    final primary = item.actions.where((a) => a.enabled && business.contains(a.code)).take(1).toList();
    final meta = [
      if (item.areaLabel.isNotEmpty) item.areaLabel,
      if (item.businessType.isNotEmpty) item.businessType,
    ].join(' · ');

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.line),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      item.orderNo,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.text, letterSpacing: 0.2),
                    ),
                  ),
                  StatusTag(status: item.orderStatus, text: item.statusName),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      item.customerName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.text),
                    ),
                  ),
                  InkWell(
                    onTap: () async {
                      final uri = Uri(scheme: 'tel', path: item.contactPhone);
                      if (await canLaunchUrl(uri)) {
                        await launchUrl(uri);
                      }
                    },
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      child: Row(
                        children: [
                          const Icon(Icons.phone_outlined, size: 15, color: AppTheme.primary),
                          const SizedBox(width: 4),
                          Text(item.contactPhone, style: const TextStyle(fontSize: 12, color: AppTheme.primary)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              if (meta.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(meta, style: const TextStyle(fontSize: 12, color: AppTheme.subText)),
              ],
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '责任人 ${item.handlerName.isEmpty ? '-' : item.handlerName}',
                      style: const TextStyle(fontSize: 12, color: AppTheme.subText),
                    ),
                  ),
                  if (primary.isNotEmpty && onAction != null)
                    FilledButton.tonal(
                      onPressed: () => onAction!(primary.first),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 34),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        backgroundColor: AppTheme.primary.withValues(alpha: 0.1),
                        foregroundColor: AppTheme.primary,
                        textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                      child: Text(primary.first.label),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}