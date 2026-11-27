import 'dart:io';

import 'package:dio/dio.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';

import '../http/api_client.dart';
import '../../models/app_version.dart';

/// 应用内更新：下载 APK 并调系统安装器
class AppUpdater {
  static Future<void> install(AppVersionInfo version) async {
    final url = '${apiClient.raw.options.baseUrl.replaceAll(RegExp(r'/admin$'), '')}${version.filePath}';
    final dir = await getApplicationDocumentsDirectory();
    final target = '${dir.path}/update/app-${version.versionName}.apk';
    final file = File(target);
    file.parent.createSync(recursive: true);

    await Dio().download(url, target);

    final result = await OpenFilex.open(target);
    if (result.type != ResultType.done) {
      throw Exception('打开安装包失败');
    }
  }
}
