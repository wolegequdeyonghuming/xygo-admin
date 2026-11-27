import '../http/api_client.dart';

/// 消息
class NoticeMessage {
  NoticeMessage({
    required this.id,
    required this.title,
    required this.content,
    required this.isRead,
    required this.link,
    required this.bizType,
    required this.bizId,
    required this.createdAt,
  });

  final int id;
  final String title;
  final String content;
  bool isRead;
  final String link;
  final String bizType;
  final String bizId;
  final int createdAt;

  factory NoticeMessage.fromJson(Map<String, dynamic> json) {
    return NoticeMessage(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: "${json['title'] ?? ''}",
      content: "${json['content'] ?? ''}",
      isRead: json['isRead'] == true,
      link: "${json['link'] ?? ''}",
      bizType: "${json['bizType'] ?? ''}",
      bizId: "${json['bizId'] ?? ''}",
      createdAt: (json['createdAt'] as num?)?.toInt() ?? 0,
    );
  }
}

class NoticeApi {
  NoticeApi(this._client);

  final ApiClient _client;

  Future<List<NoticeMessage>> pull() async {
    return _client.get<List<NoticeMessage>>(
      '/notice/pull',
      parser: (data) => (((data as Map)['list'] as List?) ?? const [])
          .map((e) => NoticeMessage.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Future<void> read(int id) async {
    await _client.post('/notice/read', data: {'id': id});
  }

  /// 未读总数
  Future<int> unreadCount() async {
    return _client.get<int>(
      '/notice/unreadCount',
      parser: (data) => ((data as Map)['total'] as num?)?.toInt() ?? 0,
    );
  }

  /// 全部已读
  Future<void> readAll() async {
    await _client.post('/notice/readAll', data: {'type': 0});
  }
}

final noticeApi = NoticeApi(apiClient);