import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'data/api.dart';
import 'data/bag.dart';
import 'data/models.dart';
import 'data/settings.dart';
import 'pages/account.dart';
import 'pages/activity.dart';
import 'pages/auth.dart';
import 'pages/bag.dart';
import 'pages/dashboard.dart';
import 'pages/door.dart';
import 'pages/intro.dart';
import 'pages/orders.dart';
import 'pages/pass.dart';
import 'pages/pay.dart';
import 'pages/people.dart';
import 'pages/product_form.dart';
import 'pages/products.dart';
import 'pages/receipts.dart';
import 'pages/scan.dart';
import 'pages/tabs.dart';
import 'ui/theme.dart';
import 'ui/widgets.dart';

/// Gives every page the API, the bag and the settings.
class AppScope extends InheritedWidget {
  const AppScope({
    super.key,
    required this.api,
    required this.bag,
    required this.settings,
    required super.child,
  });

  final Api api;
  final Bag bag;
  final Settings settings;

  static AppScope of(BuildContext context) => context.getInheritedWidgetOfExactType<AppScope>()!;

  @override
  bool updateShouldNotify(AppScope oldWidget) => false;
}

extension AppScopeShortcuts on BuildContext {
  Api get api => AppScope.of(this).api;
  Bag get bag => AppScope.of(this).bag;
  Settings get settings => AppScope.of(this).settings;
  bool get isAdmin => api.session.user?.isAdmin ?? false;
}

String homeOf(User user) => switch (user.role) {
  UserRole.admin => '/dashboard',
  UserRole.staff => '/door',
  UserRole.shopper => '/scan',
};

class BipmunkApp extends StatefulWidget {
  const BipmunkApp({
    super.key,
    required this.api,
    required this.bag,
    required this.settings,
    this.start = '/',
  });

  final Api api;
  final Bag bag;
  final Settings settings;
  final String start;

  @override
  State<BipmunkApp> createState() => _BipmunkAppState();
}

class _BipmunkAppState extends State<BipmunkApp> {
  static const _signedOutPages = {'/', '/intro', '/login', '/register', '/forgot-password'};

  /// Staff and admins check passes; only shoppers can shop. The API has the same rule.
  static const _staffPages = {'/door', '/products', '/account', '/account/password'};

  static final _productPage = RegExp(r'^/products/(?!new$)[^/]+$');

  /// Only for admins, next to the staff pages.
  static final _adminPages = RegExp(
    r'^/(dashboard|orders|orders/[^/]+|people|activity|products/new|products/[^/]+/edit)$',
  );

  static bool _mayOpen(User user, String path) {
    final isForStaff = _staffPages.contains(path) || _productPage.hasMatch(path);
    final isForAdmins = _adminPages.hasMatch(path);
    return switch (user.role) {
      UserRole.admin => isForStaff || isForAdmins,
      UserRole.staff => isForStaff,
      UserRole.shopper =>
        path.startsWith('/account') ||
            !(isForStaff || isForAdmins || _signedOutPages.contains(path)),
    };
  }

  late final _router = GoRouter(
    initialLocation: widget.start,
    // Signing in or out, also when a session ends by itself, moves to the right page.
    refreshListenable: widget.api.session,
    redirect: _redirect,
    routes: [
      GoRoute(path: '/', builder: (_, _) => const WelcomePage()),
      GoRoute(path: '/intro', builder: (_, _) => const IntroPage()),
      GoRoute(
        path: '/login',
        builder: (_, state) => LoginPage(email: state.extra as String?),
      ),
      GoRoute(
        path: '/register',
        builder: (_, state) => RegisterPage(email: state.extra as String?),
      ),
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
            ('/dashboard', DashboardPage()),
          ])
            GoRoute(
              path: path,
              pageBuilder: (_, _) => NoTransitionPage(child: page),
            ),
          GoRoute(
            path: '/orders',
            pageBuilder: (_, state) =>
                NoTransitionPage(child: OrdersPage(status: state.uri.queryParameters['status'])),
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
        path: '/orders/:id',
        builder: (_, state) => OrderPage(orderId: state.pathParameters['id']!),
      ),
      GoRoute(path: '/people', builder: (_, _) => const PeoplePage()),
      GoRoute(path: '/activity', builder: (_, _) => const ActivityPage()),
      GoRoute(path: '/products/new', builder: (_, _) => const AddProductPage()),
      GoRoute(
        path: '/products/:barcode/edit',
        builder: (_, state) => EditProductPage(barcode: state.pathParameters['barcode']!),
      ),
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
    if (user == null) {
      if (path == '/' && !widget.settings.hasSeenIntro) return '/intro';
      return _signedOutPages.contains(path) ? null : '/login';
    }
    widget.settings.finishIntro(); // Whoever has an account knows how it works.
    return _mayOpen(user, path) ? null : homeOf(user);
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
    settings: widget.settings,
    child: ListenableBuilder(
      listenable: widget.settings,
      builder: (_, _) => MaterialApp.router(
        title: 'bipmunk',
        debugShowCheckedModeBanner: false,
        theme: appTheme(Brightness.light),
        darkTheme: appTheme(Brightness.dark),
        themeMode: widget.settings.theme,
        routerConfig: _router,
        // Keeps the phone's status icons readable; pages with the camera at the top set their own.
        builder: (context, child) => AnnotatedRegion(
          value: Theme.of(context).brightness == Brightness.dark
              ? SystemUiOverlayStyle.light
              : SystemUiOverlayStyle.dark,
          child: child!,
        ),
      ),
    ),
  );
}
