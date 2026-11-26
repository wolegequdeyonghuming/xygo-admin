/// 订单列表项
class OrderListItem {
  OrderListItem({
    required this.id,
    required this.orderNo,
    required this.orderStatus,
    required this.statusName,
    required this.customerName,
    required this.contactPhone,
    required this.areaLabel,
    required this.businessType,
    required this.agentName,
    required this.telemarketerName,
    required this.handlerName,
    required this.appointResult,
    required this.visitResult,
    required this.visitDate,
    required this.updatedAt,
    required this.actions,
  });

  final String id;
  final String orderNo;
  final int orderStatus;
  final String statusName;
  final String customerName;
  final String contactPhone;
  final String areaLabel;
  final String businessType;
  final String agentName;
  final String telemarketerName;
  final String handlerName;
  final int appointResult;
  final int visitResult;
  final String? visitDate;
  final int updatedAt;
  final List<OrderAction> actions;

  factory OrderListItem.fromJson(Map<String, dynamic> json) {
    return OrderListItem(
      id: "${json['id'] ?? ''}",
      orderNo: "${json['orderNo'] ?? ''}",
      orderStatus: (json['orderStatus'] as num?)?.toInt() ?? 0,
      statusName: "${json['statusName'] ?? ''}",
      customerName: "${json['customerName'] ?? ''}",
      contactPhone: "${json['contactPhone'] ?? ''}",
      areaLabel: "${json['areaLabel'] ?? ''}",
      businessType: "${json['businessType'] ?? ''}",
      agentName: "${json['agentName'] ?? ''}",
      telemarketerName: "${json['telemarketerName'] ?? ''}",
      handlerName: "${json['handlerName'] ?? ''}",
      appointResult: (json['appointResult'] as num?)?.toInt() ?? 0,
      visitResult: (json['visitResult'] as num?)?.toInt() ?? 0,
      visitDate: json['visitDate'] as String?,
      updatedAt: (json['updatedAt'] as num?)?.toInt() ?? 0,
      actions: ((json['actions'] as List?) ?? const [])
          .map((e) => OrderAction.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

/// 订单可执行动作
class OrderAction {
  OrderAction({required this.code, required this.label, required this.enabled, required this.reason});

  final String code;
  final String label;
  final bool enabled;
  final String reason;

  factory OrderAction.fromJson(Map<String, dynamic> json) {
    return OrderAction(
      code: "${json['code'] ?? ''}",
      label: "${json['label'] ?? ''}",
      enabled: json['enabled'] == true,
      reason: "${json['reason'] ?? ''}",
    );
  }
}

/// 订单详情
class OrderDetail {
  OrderDetail({required this.listItem, required this.raw});

  final OrderListItem listItem;
  final Map<String, dynamic> raw;

  factory OrderDetail.fromJson(Map<String, dynamic> json) {
    return OrderDetail(listItem: OrderListItem.fromJson(json), raw: json);
  }

  String str(String key) => "${raw[key] ?? ''}";

  String get appointResultName => switch (listItem.appointResult) {
        1 => '成功',
        2 => '失败',
        _ => '-',
      };

  String get visitResultName => switch (listItem.visitResult) {
        1 => '成交',
        2 => '未成交',
        _ => '-',
      };
}

/// 流程记录
class OrderFlowItem {
  OrderFlowItem({
    required this.id,
    required this.action,
    required this.actionName,
    required this.operatorName,
    required this.toStatus,
    required this.remark,
    required this.payload,
    required this.createdAt,
  });

  final String id;
  final String action;
  final String actionName;
  final String operatorName;
  final int toStatus;
  final String remark;
  final String payload;
  final int createdAt;

  factory OrderFlowItem.fromJson(Map<String, dynamic> json) {
    return OrderFlowItem(
      id: "${json['id'] ?? ''}",
      action: "${json['action'] ?? ''}",
      actionName: "${json['actionName'] ?? ''}",
      operatorName: "${json['operatorName'] ?? ''}",
      toStatus: (json['toStatus'] as num?)?.toInt() ?? 0,
      remark: "${json['remark'] ?? ''}",
      payload: "${json['payload'] ?? ''}",
      createdAt: (json['createdAt'] as num?)?.toInt() ?? 0,
    );
  }
}

/// 详细情况
class OrderCommentItem {
  OrderCommentItem({
    required this.id,
    required this.userId,
    required this.userName,
    required this.content,
    required this.createdAt,
  });

  final String id;
  final int userId;
  final String userName;
  final String content;
  final int createdAt;

  factory OrderCommentItem.fromJson(Map<String, dynamic> json) {
    return OrderCommentItem(
      id: "${json['id'] ?? ''}",
      userId: (json['userId'] as num?)?.toInt() ?? 0,
      userName: "${json['userName'] ?? ''}",
      content: "${json['content'] ?? ''}",
      createdAt: (json['createdAt'] as num?)?.toInt() ?? 0,
    );
  }
}

/// 当前用户权限
class MyPerm {
  MyPerm(this.values);

  final Map<String, bool> values;

  factory MyPerm.fromJson(Map<String, dynamic> json) {
    return MyPerm(json.map((k, v) => MapEntry(k, v == true)));
  }

  bool has(String key) => values[key] ?? false;

  bool get isAdmin => has('isAdmin');
}

/// 分页结果
class PageResult<T> {
  PageResult({required this.list, required this.total, required this.page, required this.pageSize});

  final List<T> list;
  final int total;
  final int page;
  final int pageSize;

  bool get hasMore => page * pageSize < total;

  factory PageResult.fromJson(Map<String, dynamic> json, T Function(Map<String, dynamic>) mapper) {
    final rawList = (json['list'] as List?) ?? const [];
    return PageResult(
      list: rawList.map((e) => mapper(e as Map<String, dynamic>)).toList(),
      total: (json['total'] as num?)?.toInt() ?? 0,
      page: (json['page'] as num?)?.toInt() ?? 1,
      pageSize: (json['pageSize'] as num?)?.toInt() ?? 10,
    );
  }
}

/// 首页统计
class OrderStats {
  OrderStats(this.raw);

  final Map<String, dynamic> raw;

  int value(String key) => (raw[key] as num?)?.toInt() ?? 0;

  factory OrderStats.fromJson(Map<String, dynamic> json) => OrderStats(json);

  factory OrderStats.empty() => OrderStats(const {});
}
