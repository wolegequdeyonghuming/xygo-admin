import 'package:flutter/material.dart';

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
    final primary = item.actions.where((a) => a.enabled).take(1).toList();
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      item.orderNo,
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                    ),
                  ),
                  StatusTag(status: item.orderStatus, text: item.statusName),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  const Icon(Icons.person_outline, size: 16, color: Color(0xFF9096A0)),
                  const SizedBox(width: 4),
                  Text(item.customerName, style: const TextStyle(fontSize: 14)),
                  const SizedBox(width: 12),
                  const Icon(Icons.phone_outlined, size: 16, color: Color(0xFF9096A0)),
                  const SizedBox(width: 4),
                  Text(item.contactPhone, style: const TextStyle(fontSize: 14)),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Text(
                    [item.areaLabel, item.businessType].where((e) => e.isNotEmpty).join(' · '),
                    style: const TextStyle(fontSize: 12, color: Color(0xFF646A73)),
                  ),
                  const Spacer(),
                  Text(
                    '责任人 ${item.handlerName}',
                    style: const TextStyle(fontSize: 12, color: Color(0xFF9096A0)),
                  ),
                ],
              ),
              if (primary.isNotEmpty && onAction != null) ...[
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton.tonal(
                    onPressed: () => onAction!(primary.first),
                    style: FilledButton.styleFrom(minimumSize: const Size(88, 34), padding: const EdgeInsets.symmetric(horizontal: 16)),
                    child: Text(primary.first.label),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
