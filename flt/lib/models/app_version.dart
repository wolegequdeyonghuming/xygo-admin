/// APP 版本信息
class AppVersionInfo {
  AppVersionInfo({
    required this.versionName,
    required this.versionCode,
    required this.filePath,
    required this.fileSize,
    required this.changelog,
    required this.forceUpdate,
  });

  final String versionName;
  final int versionCode;
  final String filePath;
  final int fileSize;
  final String changelog;
  final bool forceUpdate;
}
