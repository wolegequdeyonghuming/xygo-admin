import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/refresh/refresh_bus.dart';
import '../core/storage/token_store.dart';
import '../features/auth/login_page.dart';
import '../features/home/home_page.dart';
import '../features/notice/notice_page.dart';
import '../features/orders/appoint_page.dart';
import '../features/orders/order_detail_page.dart';
import '../features/orders/order_list_page.dart';
import '../features/orders/admin_edit_page.dart';
import '../features/orders/deleted_orders_page.dart';
import '../features/orders/dispatch_page.dart';
import '../features/orders/handle_page.dart';
import '../features/orders/record_page.dart';
import '../features/profile/change_password_page.dart';
import '../models/order.dart';
import '../features/orders/visit_page.dart';
import '../features/profile/profile_page.dart';
import '../shared/widgets/phone_shell.dart';

class Routes {
  static const login = '/login';
  static const home = '/home';
  static const orders = '/orders';
  static const profile = '/profile';
}

final rootNavigatorKey = GlobalKey<NavigatorState>();
final rootScaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

final router = GoRouter(
  navigatorKey: rootNavigatorKey,
  initialLocation: Routes.home,
  redirect: (context, state) {
    final loggedIn = !TokenStore.isExpired;
    final atLogin = state.matchedLocation == Routes.login;
    if (!loggedIn && !atLogin) return Routes.login;
    if (loggedIn && atLogin) return Routes.home;
    return null;
  },
  routes: [
    GoRoute(
      path: Routes.login,
      builder: (context, state) => const PhoneShell(child: LoginPage()),
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) => PhoneShell(child: AppShell(navigationShell: navigationShell)),
      branches: [
        StatefulShellBranch(routes: [GoRoute(path: Routes.home, builder: (context, state) => const HomePage())]),
        StatefulShellBranch(routes: [GoRoute(path: Routes.orders, builder: (context, state) => const OrderListPage())]),
        StatefulShellBranch(routes: [GoRoute(path: Routes.profile, builder: (context, state) => const ProfilePage())]),
      ],
    ),
    GoRoute(path: '/notice', builder: (context, state) => const PhoneShell(child: NoticePage())),
    GoRoute(path: '/order/new', builder: (context, state) => const PhoneShell(child: RecordPage())),
    GoRoute(
      path: '/order/:id',
      builder: (context, state) => PhoneShell(
        child: OrderDetailPage(
          orderId: state.pathParameters['id']!,
          deleted: state.uri.queryParameters['deleted'] == '1',
        ),
      ),
    ),
    GoRoute(path: '/order/:id/appoint', builder: (context, state) => PhoneShell(child: AppointPage(orderId: state.pathParameters['id']!))),
    GoRoute(
      path: '/order/:id/visit',
      builder: (context, state) => PhoneShell(
        child: VisitPage(
          orderId: state.pathParameters['id']!,
          update: state.uri.queryParameters['update'] == '1',
        ),
      ),
    ),
    GoRoute(
      path: '/order/:id/dispatch',
      builder: (context, state) => PhoneShell(
        child: DispatchPage(
          orderId: state.pathParameters['id']!,
          reassign: state.uri.queryParameters['reassign'] == '1',
        ),
      ),
    ),
    GoRoute(path: '/order/:id/handle', builder: (context, state) => PhoneShell(child: HandlePage(orderId: state.pathParameters['id']!))),
    GoRoute(path: '/order/:id/record', builder: (context, state) => PhoneShell(child: RecordPage(orderId: state.pathParameters['id']!))),
    GoRoute(
      path: '/order/:id/edit',
      builder: (context, state) => PhoneShell(child: AdminEditPage(order: state.extra as OrderDetail)),
    ),
    GoRoute(path: '/order/deleted/list', builder: (context, state) => const PhoneShell(child: DeletedOrdersPage())),
    GoRoute(path: '/profile/password', builder: (context, state) => const PhoneShell(child: ChangePasswordPage())),
  ],
);

/// 底部三个 tab 的外壳
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PhoneShell(child: navigationShell),
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) {
          if (index == 0) refreshBus.notifyHome();
          navigationShell.goBranch(index, initialLocation: index == navigationShell.currentIndex);
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: '首页'),
          NavigationDestination(icon: Icon(Icons.list_alt_outlined), selectedIcon: Icon(Icons.list_alt), label: '订单'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: '我的'),
        ],
      ),
    );
  }
}