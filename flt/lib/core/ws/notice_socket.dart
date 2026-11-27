import 'dart:async';
import 'dart:convert';

import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:web_socket_channel/status.dart' as ws_status;

import '../http/api_client.dart';
import '../storage/token_store.dart';
import 'notice_settings.dart';

/// WebSocket 通知：前台实时收消息，断线重连，重连后补拉未读。
class NoticeSocket {
  NoticeSocket();

  WebSocketChannel? _channel;
  Timer? _pingTimer;
  Timer? _retryTimer;
  int _retryCount = 0;
  bool _manualClosed = false;

  /// 收到通知的回调（id、title、content、link、bizType、bizId）
  void Function(Map<String, dynamic> message)? onNotice;

  /// 连接状态变化回调
  void Function(bool connected)? onStatusChanged;

  bool get isConnected => _channel != null;

  String get _wsUrl {
    final base = apiClient.raw.options.baseUrl;
    final host = base.replaceAll(RegExp(r'/admin$'), '');
    final http = Uri.parse(host);
    final scheme = http.scheme == 'https' ? 'wss' : 'ws';
    final token = TokenStore.token ?? '';
    return '$scheme://${http.host}:${http.port}/socket/?token=$token';
  }

  void connect() {
    _manualClosed = false;
    _open();
  }

  void _open() {
    try {
      _channel?.sink.close();
    } catch (_) {}
    final url = _wsUrl;
    final channel = WebSocketChannel.connect(Uri.parse(url));
    _channel = channel;
    onStatusChanged?.call(true);

    channel.stream.listen(
      (data) => _onData(data),
      onDone: () => _onClosed(),
      onError: (_) => _onClosed(),
    );

    // 心跳：30 秒一次 ping
    _pingTimer?.cancel();
    _pingTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      try {
        _channel?.sink.add(jsonEncode({'event': 'ping'}));
      } catch (_) {}
    });
  }

  void _onData(dynamic data) {
    try {
      final text = data is String ? data : utf8.decode(data is List<int> ? data : const []);
      final decoded = jsonDecode(text) as Map<String, dynamic>;
      final event = decoded['event'];
      final payload = decoded['data'];
      if (event == 'notice' && payload is Map) {
        onNotice?.call(payload.cast<String, dynamic>());
      }
    } catch (_) {
      // 非 JSON 消息忽略
    }
  }

  void _onClosed() {
    _channel = null;
    _pingTimer?.cancel();
    onStatusChanged?.call(false);
    if (_manualClosed) return;
    // 退避重连：1s、2s、4s、8s，封顶 30s
    final delay = _retryCount >= 4 ? 30 : (1 << _retryCount);
    _retryCount++;
    _retryTimer = Timer(Duration(seconds: delay), () {
      if (!_manualClosed) _open();
    });
  }

  void close() {
    _manualClosed = true;
    _retryTimer?.cancel();
    _pingTimer?.cancel();
    try {
      _channel?.sink.close(ws_status.goingAway);
    } catch (_) {}
    _channel = null;
  }
}

final noticeSocket = NoticeSocket();

/// 通知连接控制：登录后连（开关打开才连），退出断开
class NoticeSocketController {
  static Future<void> start() async {
    noticeSocket.close();
    final on = await NoticeSettings.enabled;
    if (on) noticeSocket.connect();
  }

  static Future<void> stop() async {
    noticeSocket.close();
  }
}
