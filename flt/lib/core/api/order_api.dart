import '../../models/order.dart';
import '../../models/agent.dart';
import '../../models/app_version.dart';
import '../http/api_client.dart';
import '../storage/token_store.dart';

/// 订单接口封装，路径与 PC 端一致
class OrderApi {
  OrderApi(this._client);

  final ApiClient _client;

  Future<MyPerm> myPerm() async {
    return _client.get<MyPerm>(
      '/order/my-perm',
      parser: (data) => MyPerm.fromJson(
        ((data as Map)['perms'] as Map?)?.cast<String, dynamic>() ?? const {},
      ),
    );
  }

  Future<OrderStats> stats() async {
    return _client.get<OrderStats>(
      '/order/stats',
      parser: (data) => OrderStats.fromJson((data as Map?)?.cast<String, dynamic>() ?? const {}),
    );
  }

  Future<PageResult<OrderListItem>> list({
    int page = 1,
    int pageSize = 10,
    List<int> statuses = const [],
    String? orderNo,
    String? keyword,
    bool onlyMine = false,
    bool deleted = false,
    String? createdDateStart,
    String? createdDateEnd,
    String? visitDateStart,
    String? visitDateEnd,
    String? lastActionStart,
    String? lastActionEnd,
    bool hasAgent = false,
  }) async {
    return _client.get<PageResult<OrderListItem>>(
      '/order/list',
      query: {
        'page': page,
        'pageSize': pageSize,
        if (statuses.isNotEmpty) 'statuses': statuses.join(','),
        if (orderNo != null && orderNo.isNotEmpty) 'orderNo': orderNo,
        if (keyword != null && keyword.isNotEmpty) 'keyword': keyword,
        if (onlyMine) 'onlyMine': '1',
        if (deleted) 'deleted': '1',
        if (hasAgent) 'hasAgent': '1',
        if (createdDateStart != null) 'createdDateStart': createdDateStart,
        if (createdDateEnd != null) 'createdDateEnd': createdDateEnd,
        if (visitDateStart != null) 'visitDateStart': visitDateStart,
        if (visitDateEnd != null) 'visitDateEnd': visitDateEnd,
        if (lastActionStart != null) 'lastActionStart': lastActionStart,
        if (lastActionEnd != null) 'lastActionEnd': lastActionEnd,
      },
      parser: (data) => PageResult.fromJson(
        (data as Map?)?.cast<String, dynamic>() ?? const {},
        OrderListItem.fromJson,
      ),
    );
  }

  Future<OrderDetail> detail(String id) async {
    return _client.get<OrderDetail>(
      '/order/view',
      query: {'id': id},
      parser: (data) => OrderDetail.fromJson((data as Map).cast<String, dynamic>()),
    );
  }

  Future<List<OrderFlowItem>> flow(String orderId) async {
    return _client.get<List<OrderFlowItem>>(
      '/order/flow/list',
      query: {'orderId': orderId},
      parser: (data) => (((data as Map)['list'] as List?) ?? const [])
          .map((e) => OrderFlowItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Future<List<OrderCommentItem>> comments(String orderId) async {
    return _client.get<List<OrderCommentItem>>(
      '/order/comment/list',
      query: {'orderId': orderId},
      parser: (data) => (((data as Map)['list'] as List?) ?? const [])
          .map((e) => OrderCommentItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Future<void> addComment(String orderId, String content) async {
    await _client.post('/order/comment/add', data: {'orderId': orderId, 'content': content});
  }

  Future<void> saveRecord(Map<String, dynamic> data) async {
    await _client.post('/order/record/save', data: data);
  }

  Future<void> appoint(Map<String, dynamic> data) async {
    await _client.post('/order/appoint', data: data);
  }

  Future<void> visit(Map<String, dynamic> data) async {
    await _client.post('/order/visit', data: data);
  }

  Future<void> handle(Map<String, dynamic> data) async {
    await _client.post('/order/handle', data: data);
  }

  Future<void> reopen(String id, {String? remark}) async {
    await _client.post('/order/reopen', data: {'id': id, 'remark': remark ?? ''});
  }

  Future<void> archiveChange(String id, int toStatus, {String? remark}) async {
    await _client.post('/order/archive/change', data: {'id': id, 'toStatus': toStatus, 'remark': remark ?? ''});
  }

  Future<List<AgentOption>> agents() async {
    return _client.get<List<AgentOption>>(
      '/order/agents',
      parser: (data) => (((data as Map)['list'] as List?) ?? const [])
          .map((e) => AgentOption.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Future<List<BoardAgent>> board() async {
    return _client.get<List<BoardAgent>>(
      '/order/dispatch/board',
      parser: (data) => (((data as Map)['list'] as List?) ?? const [])
          .map((e) => BoardAgent.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Future<void> changePassword(String oldPassword, String newPassword) async {
    await _client.post('/auth/changePassword', data: {'oldPassword': oldPassword, 'newPassword': newPassword});
  }

  /// 检查更新
  Future<AppVersionInfo?> checkUpdate(int currentCode) async {
    return _client.get<AppVersionInfo?>(
      '/app/version/latest',
      query: {'currentCode': currentCode},
      parser: (data) {
        final map = (data as Map?)?.cast<String, dynamic>() ?? const {};
        if (map['hasUpdate'] != true) return null;
        final v = (map['version'] as Map?)?.cast<String, dynamic>() ?? const {};
        return AppVersionInfo(
          versionName: '${v['versionName'] ?? ''}',
          versionCode: (v['versionCode'] as num?)?.toInt() ?? 0,
          filePath: '${v['filePath'] ?? ''}',
          fileSize: (v['fileSize'] as num?)?.toInt() ?? 0,
          changelog: '${v['changelog'] ?? ''}',
          forceUpdate: v['forceUpdate'] == true,
        );
      },
    );
  }

  Future<void> dispatch(String id, int agentId) async {
    await _client.post('/order/dispatch', data: {'id': id, 'agentId': agentId});
  }

  Future<void> reassign(String id, int agentId) async {
    await _client.post('/order/reassign', data: {'id': id, 'agentId': agentId});
  }

  Future<void> delete(String id) async {
    await _client.post('/order/delete', data: {'id': id});
  }

  Future<void> adminSave(Map<String, dynamic> data) async {
    await _client.post('/order/admin/save', data: data);
  }

  Future<Map<String, dynamic>> login(String username, String password) async {
    final data = await _client.post<Map<String, dynamic>>(
      '/auth/login',
      data: {'username': username, 'password': password},
      parser: (d) => (d as Map).cast<String, dynamic>(),
    );
    await TokenStore.save(
      token: "${data['accessToken'] ?? ''}",
      refreshToken: data['refreshToken']?.toString(),
      user: data,
    );
    return data;
  }

  Future<void> logout() async {
    try {
      await _client.post('/auth/logout');
    } catch (_) {
      // 忽略退出失败
    }
    await TokenStore.clear();
  }
}

final orderApi = OrderApi(apiClient);