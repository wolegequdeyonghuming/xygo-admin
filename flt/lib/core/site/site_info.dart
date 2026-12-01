import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../http/api_client.dart';

/// 站点信息：系统名、副标题、logo，来自公开接口 /site/index
class SiteInfo {
  const SiteInfo({this.siteName = '跑单系统', this.siteSubtitle = '', this.logo = ''});

  final String siteName;
  final String siteSubtitle;
  final String logo;
}

class SiteInfoController extends StateNotifier<SiteInfo> {
  SiteInfoController() : super(const SiteInfo());

  Future<void> load() async {
    try {
      final base = apiClient.raw.options.baseUrl.replaceAll(RegExp(r'/admin$'), '');
      final res = await Dio().get('$base/site/index');
      final data = res.data?['data'];
      if (data == null) return;
      state = SiteInfo(
        siteName: '${data['siteName'] ?? state.siteName}',
        siteSubtitle: '${data['siteSubtitle'] ?? ''}',
        logo: '${data['logo'] ?? ''}',
      );
    } catch (_) {
      // 拿不到用默认
    }
  }
}

final siteInfoProvider = StateNotifierProvider<SiteInfoController, SiteInfo>((ref) => SiteInfoController());
