/// 收单员选项
class AgentOption {
  AgentOption({required this.id, required this.name});

  final int id;
  final String name;

  factory AgentOption.fromJson(Map<String, dynamic> json) {
    return AgentOption(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: "${json['name'] ?? ''}",
    );
  }
}

/// 看板里的订单
class BoardOrder {
  BoardOrder({
    required this.id,
    required this.orderNo,
    required this.customerName,
    required this.orderStatus,
    required this.appointTime,
    required this.areaLabel,
  });

  final String id;
  final String orderNo;
  final String customerName;
  final int orderStatus;
  final String appointTime;
  final String areaLabel;

  factory BoardOrder.fromJson(Map<String, dynamic> json) {
    return BoardOrder(
      id: "${json['id'] ?? ''}",
      orderNo: "${json['orderNo'] ?? ''}",
      customerName: "${json['customerName'] ?? ''}",
      orderStatus: (json['orderStatus'] as num?)?.toInt() ?? 0,
      appointTime: "${json['appointTime'] ?? ''}",
      areaLabel: "${json['areaLabel'] ?? ''}",
    );
  }
}

/// 看板里的收单员负荷
class BoardAgent {
  BoardAgent({
    required this.agentId,
    required this.agentName,
    required this.pendingCount,
    required this.orders,
  });

  final int agentId;
  final String agentName;
  final int pendingCount;
  final List<BoardOrder> orders;

  factory BoardAgent.fromJson(Map<String, dynamic> json) {
    return BoardAgent(
      agentId: (json['agentId'] as num?)?.toInt() ?? 0,
      agentName: "${json['agentName'] ?? ''}",
      pendingCount: (json['pendingCount'] as num?)?.toInt() ?? 0,
      orders: (((json['orders'] as List?) ?? const [])
          .map((e) => BoardOrder.fromJson(e as Map<String, dynamic>))
          .toList()),
    );
  }
}
