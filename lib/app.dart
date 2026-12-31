import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'data/api.dart';
import 'data/bag.dart';
import 'data/models.dart';
import 'pages/account.dart';
import 'pages/auth.dart';
import 'pages/bag.dart';
import 'pages/door.dart';
import 'pages/pass.dart';
import 'pages/pay.dart';
import 'pages/products.dart';
import 'pages/receipts.dart';
import 'pages/scan.dart';
import 'pages/tabs.dart';
import 'ui/theme.dart';
import 'ui/widgets.dart';

/// Gives every page the API and the bag.
class AppScope extends InheritedWidget {
  const AppScope({super.key, required this.api, required this.bag, required super.child});

  final Api api;
  final Bag bag;

  static AppScope of(BuildContext context) => context.getInheritedWidgetOfExactType<AppScope>()!;

  @override
  bool updateShouldNotify(AppScope oldWidget) => false;
}

extension AppScopeShortcuts on BuildContext {
  Api get api => AppScope.of(this).api;
  Bag get bag => AppScope.of(this).bag;
}

String homeOf(User user) => user.isStaff ? '/door' : '/scan';

class BipmunkApp extends StatefulWidget {
  const BipmunkApp({super.key, required this.api, required this.bag, this.start = '/'});

  final Api api;
  final Bag bag;
  final String start;

  @override
  State<BipmunkApp> createState() => _BipmunkAppState();
}

class _BipmunkAppState extends State<BipmunkApp> {
  static const _signedOutPages = {'/', '/login', '/register', '/forgot-password'};

  /// Staff and admins check passes; only shoppers can shop. The API has the same rule.
  static const _staffPages = {'/door', '/products', '/account', '/account/password'};

  static bool _isForStaff(String path) =>
      _staffPages.contains(path) || path.startsWith('/products/');

  late final _router = GoRouter(
    initialLocation: widget.start,
    // Signing in or out, also when a session ends by itself, moves to the right page.
    refreshListenable: widget.api.session,
    redirect: _redirect,
    routes: [
      GoRoute(path: '/', builder: (_, _) => const WelcomePage()),
      GoRoute(
        path: '/login',
        builder: (_, state) => LoginPage(email: state.extra as String?),
      ),
      GoRoute(path: '/register', builder: (_, _) => const RegisterPage()),
      GoRoute(path: '/forgot-password', builder: (_, _) => const ForgotPasswordPage()),
      GoRoute(
        path: '/reset-password',
        builder: (_, state) => ResetPasswordPage(token: state.uri.queryParameters['token']),
      ),
      ShellRoute(
        builder: (_, state, child) => TabsPage(path: state.uri.path, child: child),
        routes: [
          for (final (path, page) in const [
            ('/scan', ScanPage()),
            ('/bag', BagPage()),
            ('/receipts', ReceiptsPage()),
            ('/door', DoorPage()),
            ('/products', ProductsPage()),
          ])
            GoRoute(
              path: path,
              pageBuilder: (_, _) => NoTransitionPage(child: page),
            ),
        ],
      ),
      GoRoute(path: '/pay', builder: (_, _) => const PayPage()),
      GoRoute(
        path: '/pass/:id',
        builder: (_, state) => PassPage(orderId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/receipts/:id',
        builder: (_, state) => ReceiptPage(orderId: state.pathParameters['id']!),
      ),
      GoRoute(path: '/account', builder: (_, _) => const AccountPage()),
      GoRoute(path: '/account/password', builder: (_, _) => const ChangePasswordPage()),
      GoRoute(
        path: '/products/:barcode',
        builder: (_, state) => ProductPage(barcode: state.pathParameters['barcode']!),
      ),
    ],
    errorBuilder: (context, _) => AppPage(
      child: Message(
        title: 'This page does not exist',
        action: AppButton('Go to the start', onPressed: () => context.go('/')),
      ),
    ),
  );

  String? _redirect(BuildContext context, GoRouterState state) {
    // Links from outside: bipmunk://open, and bipmunk://reset-password?token=...
    if (state.uri.scheme == 'bipmunk') {
      return state.uri.host == 'reset-password'
          ? Uri(path: '/reset-password', queryParameters: state.uri.queryParameters).toString()
          : '/';
    }
    final user = widget.api.session.user;
    final path = state.uri.path;
    if (path == '/reset-password') return null;
    if (user == null) return _signedOutPages.contains(path) ? null : '/login';
    final isAllowed = user.isStaff
        ? _isForStaff(path)
        : path != '/door' && !path.startsWith('/products') && !_signedOutPages.contains(path);
    return isAllowed ? null : homeOf(user);
  }

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AppScope(
    api: widget.api,
    bag: widget.bag,
    child: MaterialApp.router(
      title: 'bipmunk',
      debugShowCheckedModeBanner: false,
      theme: appTheme(Brightness.light),
      darkTheme: appTheme(Brightness.dark),
      routerConfig: _router,
      // Keeps the phone's status icons readable; pages with the camera at the top set their own.
      builder: (context, child) => AnnotatedRegion(
        value: Theme.of(context).brightness == Brightness.dark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
        child: child!,
      ),
    ),
  );
}
