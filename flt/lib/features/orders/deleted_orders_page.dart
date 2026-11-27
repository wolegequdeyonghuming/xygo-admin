import 'package:flutter/material.dart';

import '../../app/theme.dart';
import 'order_paged_list.dart';

/// 已删除订单：只读，管理员可修改
class DeletedOrdersPage extends StatelessWidget {
  const DeletedOrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('已删除订单'),
        bottom: PreferredSize(preferredSize: const Size.fromHeight(1), child: Container(height: 1, color: AppTheme.line)),
      ),
      body: const OrderPagedList(deleted: true, emptyText: '暂无已删除订单'),
    );
  }
}

/// 已删除订单点击进详情时的只读提示
void openDeletedTip(BuildContext context) {
  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('已删除订单仅可查看')));
}