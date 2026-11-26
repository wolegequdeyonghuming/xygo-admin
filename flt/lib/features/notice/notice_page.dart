import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/api/notice_api.dart';

/// 消息中心
class NoticePage extends StatefulWidget {
  const NoticePage({super.key});

  @override
  State<NoticePage> createState() => _NoticePageState();
}

class _NoticePageState extends State<NoticePage> {
  List<NoticeMessage> _list = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final list = await noticeApi.pull();
      if (mounted) setState(() => _list = list);
    } catch (_) {
      // 忽略
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _open(NoticeMessage msg) async {
    if (!msg.isRead) {
      try {
        await noticeApi.read(msg.id);
        msg.isRead = true;
        setState(() {});
      } catch (_) {}
    }
    if (!mounted) return;
    if (msg.link.contains('/order/manage/index')) {
      final uri = Uri.tryParse(msg.link);
      final id = uri?.queryParameters['orderId'];
      if (id != null && id.isNotEmpty) {
        context.push('/order/$id');
        return;
      }
    }
    if (msg.bizType == 'order' && msg.bizId.isNotEmpty) {
      context.push('/order/${msg.bizId}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('消息')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: _list.isEmpty
                  ? ListView(physics: const AlwaysScrollableScrollPhysics(), children: const [SizedBox(height: 240, child: Center(child: Text('暂无消息')))])
                  : ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(12),
                      itemCount: _list.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final m = _list[index];
                        return Card(
                          child: ListTile(
                            leading: Icon(Icons.notifications_outlined, color: m.isRead ? const Color(0xFFB0B5BE) : const Color(0xFF1677FF)),
                            title: Text(m.title, style: TextStyle(fontWeight: m.isRead ? FontWeight.normal : FontWeight.w600)),
                            subtitle: Text(m.content, maxLines: 2, overflow: TextOverflow.ellipsis),
                            trailing: Text(DateFormat('MM-dd HH:mm').format(DateTime.fromMillisecondsSinceEpoch(m.createdAt * 1000)), style: const TextStyle(fontSize: 11, color: Color(0xFFB0B5BE))),
                            onTap: () => _open(m),
                          ),
                        );
                      },
                    ),
            ),
    );
  }
}
