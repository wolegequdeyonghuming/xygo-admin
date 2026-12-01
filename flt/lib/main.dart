import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/router.dart';
import 'app/theme.dart';
import 'core/config/app_config.dart';
import 'core/perms/permission_controller.dart';
import 'core/site/site_info.dart';
import 'core/ws/notice_socket.dart';
import 'core/http/api_client.dart';
import 'core/storage/token_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await TokenStore.load();
  final config = await AppConfig.load();
  apiClient.setBaseUrl(config.baseUrl);
  runApp(const ProviderScope(child: XygoApp()));
}

class XygoApp extends ConsumerStatefulWidget {
  const XygoApp({super.key});

  @override
  ConsumerState<XygoApp> createState() => _XygoAppState();
}

class _XygoAppState extends ConsumerState<XygoApp> {
  @override
  void initState() {
    super.initState();
    // 已登录直接进首页时也要拉权限，否则按钮和统计都显示不出来
    if (!TokenStore.isExpired) {
      ref.read(siteInfoProvider.notifier).load();
      Future.microtask(() async {
        ref.read(permissionProvider.notifier).load();
        NoticeSocketController.start();
      });
    }
    // 登录失效统一处理：清状态、回登录页、给提示
    onUnauthorized = (message) {
      NoticeSocketController.stop();
      ref.read(permissionProvider.notifier).reset();
      rootScaffoldMessengerKey.currentState?.showSnackBar(SnackBar(content: Text(message)));
      router.go(Routes.login);
    };
  }

  @override
  Widget build(BuildContext context) {
    final site = ref.watch(siteInfoProvider);
    return MaterialApp.router(
      title: site.siteName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      routerConfig: router,
      scaffoldMessengerKey: rootScaffoldMessengerKey,
      locale: const Locale('zh', 'CN'),
      supportedLocales: const [Locale('zh', 'CN')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
    );
  }
}