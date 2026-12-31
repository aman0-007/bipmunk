import 'package:barcode_widget/barcode_widget.dart';
import 'package:bipmunk/data/api.dart';
import 'package:bipmunk/data/models.dart';
import 'package:bipmunk/data/settings.dart';
import 'package:bipmunk/pages/auth.dart';
import 'package:bipmunk/pages/door.dart';
import 'package:bipmunk/pages/products.dart';
import 'package:bipmunk/ui/widgets.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_camera.dart';
import 'fake_sound.dart';
import 'fake_store.dart';

const milk = Product(id: 'p2', name: 'Whole milk', cents: 349);

/// Lets answers and animations finish. pumpAndSettle would wait forever on pages with the camera,
/// which never starts in a test and keeps its spinner going.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// The beeps and buzzes from now on.
List<String> recordSignals() {
  final signals = <String>[];
  const channel = MethodChannel('bipmunk/signal');
  final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(channel, (call) async => signals.add(call.method));
  addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
  return signals;
}

void main() {
  Future<void> press(WidgetTester tester, String label) async {
    await tester.tap(find.text(label).last);
    await settle(tester);
  }

  Future<void> fill(WidgetTester tester, String label, String text) async {
    final field = find.byWidgetPredicate((widget) => widget is AppField && widget.label == label);
    await tester.enterText(find.descendant(of: field, matching: find.byType(EditableText)), text);
  }

  /// Opens the app on a phone-sized screen.
  Future<void> open(WidgetTester tester, TestApp app, {String start = '/', double text = 1}) async {
    tester.view
      ..physicalSize = const Size(1080, 2280)
      ..devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = text;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpWidget(app.widget(start: start));
    await settle(tester);
  }

  testWidgets('a new shopper registers, types a barcode, pays and gets a pass', (tester) async {
    final app = await TestApp.create();
    await open(tester, app);

    await press(tester, 'Create an account');
    await press(tester, 'Create account');
    expect(find.text('Enter your email address.'), findsOne);
    await fill(tester, 'Email', 'new@example.com');
    await fill(tester, 'Password', 'short');
    await press(tester, 'Create account');
    expect(find.text('Use at least 8 characters.'), findsOne);
    await fill(tester, 'Password', 'password1');
    await press(tester, 'Create account');

    await tester.tap(find.byTooltip('Type the barcode'));
    await settle(tester);
    await fill(tester, 'Barcode number', '555');
    await press(tester, 'Add to bag');
    expect(find.text('This store does not know that barcode.'), findsOne);
    await fill(tester, 'Barcode number', '987654321098');
    await press(tester, 'Add to bag');
    expect(find.text('Whole milk added'), findsOne);
    await tester.tap(find.byTooltip('One more Whole milk'));
    await settle(tester);

    await press(tester, 'View bag (2)');
    await press(tester, 'Pay');
    expect(find.text('No real money moves yet'), findsOne);
    await press(tester, r'Pay ₹6.98');
    expect(find.text('Paid. Off you go.'), findsOne);
    expect(find.byType(QrImageView), findsOne);

    await press(tester, 'See receipt');
    expect(find.text(r'2 × ₹3.49'), findsOne);
    expect(find.text('Thank you!'), findsOne);
    expect(app.bag.count, 0);
  });

  testWidgets('the first time, the app shows how it works', (tester) async {
    final app = await TestApp.create(isFirstTime: true);
    await open(tester, app);
    expect(find.text('Scan as you shop'), findsOne);
    await press(tester, 'Next');
    expect(find.text('Pay on your phone'), findsOne);
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.text('Scan as you shop'), findsOne);
    await press(tester, 'Next');
    await press(tester, 'Next');
    await press(tester, 'Get started');
    expect(find.text('Scan, pay,\nwalk out.'), findsOne);

    // Not again.
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(app.widget());
    await settle(tester);
    expect(find.text('Scan, pay,\nwalk out.'), findsOne);
  });

  testWidgets('the introduction can be skipped, and is not for people with an account', (
    tester,
  ) async {
    await open(tester, await TestApp.create(isFirstTime: true));
    await press(tester, 'Skip');
    expect(find.text('Scan, pay,\nwalk out.'), findsOne);

    await tester.pumpWidget(const SizedBox());
    final app = await TestApp.create(isFirstTime: true, signedInAs: 'shopper@example.com');
    await open(tester, app);
    expect(find.byTooltip('Type the barcode'), findsOne);
    expect(app.settings.hasSeenIntro, isTrue);
  });

  testWidgets('signing in and registering do not pile up', (tester) async {
    await open(tester, await TestApp.create());
    await press(tester, 'Sign in');
    await fill(tester, 'Email', 'new@example.com');
    for (var i = 0; i < 3; i++) {
      await press(tester, 'Create an account');
      expect(find.byType(RegisterPage, skipOffstage: false), findsOne);
      expect(find.byType(LoginPage, skipOffstage: false), findsNothing);
      await press(tester, 'I already have an account');
      expect(find.byType(LoginPage, skipOffstage: false), findsOne);
    }
    expect(find.text('new@example.com'), findsOne);
    await tester.tap(find.byTooltip('Back'));
    await settle(tester);
    expect(find.text('Scan, pay,\nwalk out.'), findsOne);
  });

  testWidgets('the pages before signing in fit with large text', (tester) async {
    for (final page in ['/intro', '/', '/login', '/register', '/forgot-password']) {
      await tester.pumpWidget(const SizedBox());
      await open(tester, await TestApp.create(), start: page, text: 2);
      expect(tester.takeException(), isNull, reason: page);
    }

    // Also when signing in is the first page, as after signing out.
    await tester.pumpWidget(const SizedBox());
    await open(tester, await TestApp.create(), start: '/login');
    await press(tester, 'Create an account');
    await press(tester, 'I already have an account');
    await tester.tap(find.byTooltip('Back'));
    await settle(tester);
    expect(find.text('Scan, pay,\nwalk out.'), findsOne);
  });

  testWidgets('the theme can be chosen and is remembered', (tester) async {
    final app = await TestApp.create(signedInAs: 'shopper@example.com');
    Brightness brightness() => Theme.of(tester.element(find.text('Theme'))).brightness;
    await open(tester, app, start: '/account');
    expect(brightness(), Brightness.light);
    expect(find.text('Development version'), findsOne);

    await press(tester, 'Dark');
    expect(brightness(), Brightness.dark);
    expect(Settings(await SharedPreferences.getInstance()).theme, ThemeMode.dark);

    // The phone changes, the choice stays. Until it follows the phone again.
    await press(tester, 'Light');
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    await settle(tester);
    expect(brightness(), Brightness.light);
    await press(tester, 'System');
    expect(brightness(), Brightness.dark);
  });

  testWidgets('a barcode in front of the camera is added once', (tester) async {
    final camera = FakeCamera.install();
    final app = await TestApp.create(signedInAs: 'shopper@example.com');
    await open(tester, app);
    for (var i = 0; i < 5; i++) {
      camera.show('987654321098');
      await tester.pump(const Duration(milliseconds: 100));
    }
    await settle(tester);
    expect(find.text('Whole milk added'), findsOne);
    expect(app.bag.count, 1);

    camera.show('123456789012');
    await settle(tester);
    expect(app.bag.count, 2);

    // Nothing is added while the shopper types a code.
    await tester.tap(find.byTooltip('Type the barcode'));
    await settle(tester);
    camera.show('987654321098');
    await settle(tester);
    expect(app.bag.count, 2);
  });

  testWidgets('no more goes in the bag than the store has', (tester) async {
    final camera = FakeCamera.install();
    final signals = recordSignals();
    final app = await TestApp.create(signedInAs: 'shopper@example.com');
    app.store.products['987654321098']!['stockQuantity'] = 2;
    await open(tester, app);
    camera.show('987654321098');
    await settle(tester);
    expect(signals, ['beep']);
    expect(find.text('Only 2 left'), findsNothing);

    await tester.tap(find.byTooltip('One more Whole milk'));
    await settle(tester);
    expect(find.text('Only 2 left'), findsOne);
    await tester.tap(find.byTooltip('One more Whole milk'));
    await settle(tester);
    expect(app.bag.count, 2);

    // Scanning it again does not add it either.
    await tester.tap(find.byTooltip('Type the barcode'));
    await settle(tester);
    await fill(tester, 'Barcode number', '987654321098');
    await press(tester, 'Add to bag');
    expect(find.text('Only 2 of Whole milk left.'), findsOne);
    expect(app.bag.count, 2);
    expect(signals, ['beep', 'buzz']);
  });

  testWidgets('the bag asks again how many are left', (tester) async {
    final app = await TestApp.create(signedInAs: 'shopper@example.com');
    final found = await app.api.findProduct('987654321098');
    app.bag
      ..add(found)
      ..add(found)
      ..add(found);
    app.store.products['987654321098']!['stockQuantity'] = 1;
    await open(tester, app, start: '/bag');
    expect(find.text('Only 1 left'), findsOne);
    await press(tester, 'Pay');
    expect(find.text('To pay'), findsNothing);
    await tester.tap(find.byTooltip('One less Whole milk'));
    await tester.pump();
    await tester.tap(find.byTooltip('One less Whole milk'));
    await settle(tester);
    await press(tester, 'Pay');
    expect(find.text('To pay'), findsOne);
  });

  testWidgets('an email that is taken gets a helpful answer', (tester) async {
    await open(tester, await TestApp.create(), start: '/register');
    await fill(tester, 'Email', 'staff@example.com');
    await fill(tester, 'Password', 'another-one');
    await press(tester, 'Create account');
    expect(find.textContaining('may already have an account'), findsOne);
  });

  testWidgets('a changed total has to be agreed to', (tester) async {
    final app = await TestApp.create(signedInAs: 'shopper@example.com');
    app.bag.add(milk);
    app.store.taxRate = 0.1;
    await open(tester, app, start: '/bag');
    await press(tester, 'Pay');
    await press(tester, r'Pay ₹3.49');
    expect(find.textContaining(r'The total changed from ₹3.49'), findsOne);
    await press(tester, r'Pay ₹3.84');
    expect(find.text('Paid. Off you go.'), findsOne);
  });

  testWidgets('paying offline keeps the bag and can be tried again', (tester) async {
    final app = await TestApp.create(signedInAs: 'shopper@example.com');
    app.bag.add(milk);
    await open(tester, app, start: '/pay');
    app.store.onCall = (_) => throw http.ClientException('offline');
    await press(tester, r'Pay ₹3.49');
    expect(find.textContaining('You seem to be offline'), findsOne);
    app.store.onCall = null;
    await press(tester, r'Pay ₹3.49');
    expect(find.text('Paid. Off you go.'), findsOne);
  });

  testWidgets('the pass is renewed while it is shown', (tester) async {
    final app = await TestApp.create(signedInAs: 'shopper@example.com');
    app.bag.add(milk);
    final order = await app.bag.pay(349);
    app.store.passLife = const Duration(minutes: 2);
    await open(tester, app, start: '/pass/${order.id}');
    final call = 'POST /orders/${order.id}/exit-pass';
    expect(app.store.calls(call), 1);
    await tester.pump(const Duration(seconds: 91));
    expect(app.store.calls(call), 2);
  });

  testWidgets('staff let a pass through once', (tester) async {
    final signals = recordSignals();
    final app = await TestApp.create(signedInAs: 'staff@example.com');
    final orderId = app.store.addPaidOrder();
    await open(tester, app);

    Future<void> check(String code) async {
      await tester.tap(find.byTooltip('Enter the code'));
      await settle(tester);
      await fill(tester, 'Pass code', code);
      await press(tester, 'Check pass');
    }

    await check('pass-$orderId');
    expect(find.text('Let them go'), findsOne);
    expect(find.text(r'1 thing, ₹3.49'), findsOne);
    await press(tester, 'Scan next pass');
    await check('pass-$orderId');
    expect(find.text('Pass already used'), findsOne);
    await press(tester, 'Scan again');
    await check('nonsense');
    expect(find.text('Pass not valid'), findsOne);
    expect(signals, ['beep', 'buzz', 'buzz']);
  });

  testWidgets('a pass sent by sound lets the shopper out', (tester) async {
    final sound = FakeSound.install();
    final app = await TestApp.create(signedInAs: 'shopper@example.com');
    final orderId = app.store.addPaidOrder();
    await open(tester, app, start: '/pass/$orderId');
    await press(tester, 'Use sound instead');
    expect(find.text('Hold near the door phone'), findsOne);
    expect((sound.argumentsOf('sendToken')['key']! as Map)['subjectId'], 1);

    // Nobody answers the first time.
    await sound.answerTicket('noAnswer');
    await settle(tester);
    expect(find.text('The door did not hear you'), findsOne);
    await press(tester, 'Try again');

    // The door heard it, but only the store decides.
    await sound.answerTicket('verified');
    await settle(tester);
    expect(find.text('Heard. Waiting for the store'), findsOne);
    expect(find.text('You can go'), findsNothing);
    app.store.orders.single['exitedAt'] = DateTime.now().toUtc().toIso8601String();
    await settle(tester);
    expect(find.text('You can go'), findsOne);
    await press(tester, 'Done');
    expect(find.text('Receipts'), findsWidgets);
    expect(find.text('Show pass'), findsNothing);
  });

  testWidgets('a pass goes on by itself after the app was hidden', (tester) async {
    final sound = FakeSound.install();
    final app = await TestApp.create(signedInAs: 'shopper@example.com');
    await open(tester, app, start: '/pass/${app.store.addPaidOrder()}');
    await press(tester, 'Use sound instead');
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await settle(tester);
    expect(sound.isRunning('sendToken'), isFalse);
    for (final state in [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await settle(tester);
    expect(sound.isRunning('sendToken'), isTrue);
    expect(find.text('Hold near the door phone'), findsOne);

    await press(tester, 'Show the QR code instead');
    expect(find.byType(QrImageView), findsOne);
    expect(sound.isRunning('sendToken'), isFalse);
  });

  testWidgets('sound says what is in the way', (tester) async {
    final sound = FakeSound.install()..problem = {'code': 'speakerMuted', 'advice': ''};
    final app = await TestApp.create(signedInAs: 'shopper@example.com');
    await open(tester, app, start: '/pass/${app.store.addPaidOrder()}');
    await press(tester, 'Use sound instead');
    expect(find.text('Turn up the volume'), findsOne);
    sound.problem = null;
    await press(tester, 'Try again');
    expect(find.text('Hold near the door phone'), findsOne);
  });

  testWidgets('the door hears passes and lets each out once', (tester) async {
    final signals = recordSignals();
    final sound = FakeSound.install();
    final app = await TestApp.create(signedInAs: 'staff@example.com');
    app.store
      ..addPaidOrder()
      ..addPaidOrder();
    await open(tester, app);
    await press(tester, 'Listen instead');
    expect(find.text('Waiting for a pass'), findsOne);
    expect(sound.argumentsOf('listen')['singleUse'], isFalse);

    await sound.hear('accepted', 1);
    await sound.hear('repeated', 1);
    await settle(tester);
    expect(find.text('Let them go'), findsOne);
    expect(find.text(r'1 thing, ₹3.49'), findsOne);
    await tester.pump(const Duration(seconds: 6));
    expect(find.text('Listening'), findsOne);

    await sound.hear('accepted', 1);
    await settle(tester);
    expect(find.text('Pass already used'), findsOne);

    // Two at once are both checked.
    await sound.hear('accepted', 9);
    await sound.hear('accepted', 2);
    await settle(tester);
    expect(find.text('Let them go'), findsOne);
    expect(find.text('Ready for the next, 2 let out'), findsOne);
    expect(app.store.calls('POST /orders/verify-exit/sound'), 4);
    expect(signals, ['beep', 'buzz', 'buzz', 'beep']);

    await press(tester, 'Scan the QR code instead');
    expect(sound.isRunning('listen'), isFalse);
  });

  testWidgets('phones without Noctule only offer the QR code', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    try {
      final app = await TestApp.create(signedInAs: 'shopper@example.com');
      await open(tester, app, start: '/pass/${app.store.addPaidOrder()}');
      expect(find.byType(QrImageView), findsOne);
      expect(find.text('Use sound instead'), findsNothing);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  testWidgets('staff cannot shop', (tester) async {
    final app = await TestApp.create(signedInAs: 'staff@example.com');
    final orderId = app.store.addPaidOrder();
    for (final page in ['/scan', '/bag', '/pay', '/receipts/$orderId', '/pass/$orderId']) {
      await tester.pumpWidget(const SizedBox());
      await open(tester, app, start: page);
      expect(find.byType(DoorPage), findsOne, reason: page);
    }
    app.bag.add(milk);
    await expectLater(app.bag.pay(349), throwsA(isA<ApiException>()));
    expect(app.store.orders, hasLength(1));

    await tester.pumpWidget(const SizedBox());
    await open(tester, app, start: '/account');
    expect(find.text('Shop'), findsNothing);
  });

  testWidgets('shoppers cannot open the door check', (tester) async {
    final app = await TestApp.create(signedInAs: 'shopper@example.com');
    await open(tester, app, start: '/door');
    expect(find.text('Door check'), findsNothing);
    expect(find.text('Receipts'), findsOne);
  });

  testWidgets('staff look through the products and open one', (tester) async {
    final app = await TestApp.create(signedInAs: 'staff@example.com');
    app.store.addProducts(70);
    await open(tester, app);
    await press(tester, 'Products');
    expect(find.text('Fuji apples'), findsOne);
    expect(find.text('120 left'), findsOne);
    expect(app.store.calls('GET /products'), 1);
    // The icon is only for pictures that did not load.
    expect(
      find.descendant(of: find.byType(ListView), matching: find.byIcon(LucideIcons.package)),
      findsNothing,
    );

    // Scrolling loads the rest.
    await tester.scrollUntilVisible(
      find.text('Whole milk'),
      600,
      scrollable: find.descendant(of: find.byType(ListView), matching: find.byType(Scrollable)),
      maxScrolls: 100,
    );
    expect(app.store.calls('GET /products'), 3);

    await tester.enterText(find.byType(TextField), 'milk');
    await settle(tester);
    expect(find.textContaining('Rice number'), findsNothing);
    expect(find.text('4 left'), findsOne);
    await press(tester, 'Whole milk');
    expect(find.byType(BarcodeWidget), findsOne);
    expect(find.text('987654321098'), findsOne);
    expect(find.text('₹3.49'), findsOne);
    expect(find.text('Dairy'), findsOne);

    await tester.tap(find.byTooltip('Back'));
    await settle(tester);
    await tester.enterText(find.byType(TextField), 'nothing like this');
    await settle(tester);
    expect(find.text('No match'), findsOne);
    await tester.tap(find.byTooltip('Clear search'));
    await settle(tester);
    expect(find.text('Fuji apples'), findsOne);
  });

  testWidgets('a product without its picture shows an icon', (tester) async {
    svg.cache.clear(); // Earlier tests have loaded them.
    final app = await TestApp.create(signedInAs: 'staff@example.com');
    app.store.onCall = (call) => call == 'GET /product-pictures' ? FakeStore.problem(404) : null;
    await open(tester, app, start: '/products');
    expect(
      find.descendant(of: find.byType(ListView), matching: find.byIcon(LucideIcons.package)),
      findsWidgets,
    );
  });

  testWidgets('a failed page of products can be loaded again', (tester) async {
    final app = await TestApp.create(signedInAs: 'staff@example.com');
    app.store.onCall = (_) => throw http.ClientException('offline');
    await open(tester, app, start: '/products');
    expect(find.text('That did not load'), findsOne);
    app.store.onCall = null;
    await press(tester, 'Try again');
    expect(find.text('Fuji apples'), findsOne);
  });

  testWidgets('shoppers cannot open the product details', (tester) async {
    final app = await TestApp.create(signedInAs: 'shopper@example.com');
    for (final page in ['/products', '/products/987654321098']) {
      await tester.pumpWidget(const SizedBox());
      await open(tester, app, start: page);
      expect(find.text('4 left'), findsNothing, reason: page);
      expect(find.text('Receipts'), findsOne, reason: page);
    }
  });

  Future<TestApp> openAsAdmin(WidgetTester tester, String page, {double text = 1}) async {
    final app = await TestApp.create(signedInAs: 'admin@example.com');
    app.store.addPaidOrder();
    await open(tester, app, start: page, text: text);
    return app;
  }

  testWidgets('admins start at the dashboard', (tester) async {
    await openAsAdmin(tester, '/');
    expect(find.text('Sales, today'), findsOne);
    expect(find.text('₹3.49'), findsWidgets);
    expect(find.text('1 order'), findsOne);
    await tester.tap(find.text('Not paid yet'));
    await settle(tester);
    expect(find.text('No orders here'), findsOne);
    await press(tester, 'All');
    expect(find.text('ORD-00000001'), findsOne);

    await press(tester, 'Dashboard');
    await tester.drag(find.byType(ListView), const Offset(0, -900));
    await settle(tester);
    expect(find.text('Running low (1)'), findsOne);
    expect(find.text('Whole milk'), findsOne);
  });

  testWidgets('admins add a product', (tester) async {
    final app = await openAsAdmin(tester, '/products');
    await press(tester, 'Add product');
    final add = find.widgetWithText(TextButton, 'Add product');
    Future<void> submit() async {
      await tester.ensureVisible(add);
      await tester.tap(add);
      await settle(tester);
    }

    await submit();
    expect(find.text('Enter the name.'), findsOne);
    await fill(tester, 'Barcode', '987654321098');
    await fill(tester, 'Name', 'Tata Salt 1 kg');
    await fill(tester, 'Category', 'Salt and masala');
    await fill(tester, 'Price (₹)', '28.567');
    await fill(tester, 'How many in stock', '150');
    await submit();
    expect(find.text('Enter a price, such as 45.50.'), findsOne);
    await fill(tester, 'Price (₹)', '28.5');
    await submit();
    expect(find.textContaining('already exists'), findsOne);
    await fill(tester, 'Barcode', '8904043901015');
    await submit();
    expect(app.store.products['8904043901015'], containsPair('price', 28.5));
    // The list underneath has loaded again.
    expect(find.text('Tata Salt 1 kg'), findsOne);
  });

  testWidgets('admins change, remove and put back a product', (tester) async {
    final app = await openAsAdmin(tester, '/products/987654321098');
    final product = app.store.products['987654321098']!;

    await press(tester, 'Change stock');
    await press(tester, 'Take away');
    await fill(tester, 'How many', '9');
    await press(tester, 'Save');
    expect(find.text('There are only 4.'), findsOne);
    await press(tester, 'Add');
    await press(tester, 'Save');
    expect(product['stockQuantity'], 13);
    expect(find.text('13 left'), findsOne);

    Future<void> tapRow(String label) async {
      await tester.scrollUntilVisible(
        find.text(label),
        200,
        scrollable: find
            .descendant(of: find.byType(ListView), matching: find.byType(Scrollable))
            .first,
      );
      await tester.ensureVisible(find.text(label));
      await settle(tester);
      await press(tester, label);
    }

    await tapRow('Edit details');
    await fill(tester, 'Price (₹)', '4');
    await tester.ensureVisible(find.text('Save'));
    await press(tester, 'Save');
    expect(product, containsPair('price', 4));
    expect(product, containsPair('isActive', true));

    await tapRow('Remove product');
    expect(product['isActive'], isTrue);
    await press(tester, 'Remove product');
    expect(product['isActive'], isFalse);

    // Gone from the list, until the admin asks for it.
    expect(find.byType(ProductsPage), findsOne);
    expect(find.text('Fuji apples'), findsOne);
    expect(find.text('Whole milk'), findsNothing);
    // The notes about each change go away, one after another.
    while (find.byType(SnackBar).evaluate().isNotEmpty) {
      await tester.pump(const Duration(seconds: 1));
    }
    await press(tester, 'Add product');
    await fill(tester, 'Barcode', '987654321098');
    await fill(tester, 'Name', 'Milk');
    await fill(tester, 'Price (₹)', '4');
    await fill(tester, 'How many in stock', '4');
    final add = find.widgetWithText(TextButton, 'Add product').last;
    await tester.ensureVisible(add);
    await tester.tap(add);
    await settle(tester);
    expect(find.textContaining('You removed Whole milk'), findsOne);
    await tester.tap(find.byTooltip('Back'));
    await settle(tester);

    await press(tester, 'Also removed');
    expect(find.text('987654321098, removed'), findsOne);
    await press(tester, 'Whole milk');
    await tapRow('Put back on sale');
    await press(tester, 'Put back on sale');
    expect(product['isActive'], isTrue);
    expect(product['name'], 'Whole milk');
  });

  testWidgets('admins refund a paid order and cancel an unpaid one', (tester) async {
    final app = await openAsAdmin(tester, '/orders');
    await press(tester, 'ORD-00000001');
    await press(tester, 'Refund');
    expect(app.store.orders.single['status'], 'Completed');
    await fill(tester, 'Reason (optional)', 'Broken');
    await press(tester, 'Put the things back into stock');
    await press(tester, 'Refund');
    expect(app.store.lastBody, {'reason': 'Broken', 'restock': false});
    expect(find.text('ORD-00000001, refunded'), findsOne);
    expect(find.text('Refund'), findsNothing);

    app.store.addPaidOrder();
    app.store.orders.last['status'] = 'Pending';
    await tester.tap(find.byTooltip('Back'));
    await settle(tester);
    await press(tester, 'Not paid');
    await press(tester, 'ORD-00000002');
    await press(tester, 'Cancel order');
    await press(tester, 'Cancel order');
    expect(app.store.orders.last['status'], 'Cancelled');
  });

  testWidgets('admins make someone staff', (tester) async {
    final app = await openAsAdmin(tester, '/people');
    await fill(tester, 'Email', 'nobody@example.com');
    await press(tester, 'Save');
    expect(find.text('User account was not found.'), findsOne);
    await fill(tester, 'Email', 'shopper@example.com');
    await press(tester, 'Save');
    expect(app.store.accounts['shopper@example.com']!.$2, 'Staff');
    expect(find.text('shopper@example.com is now staff.'), findsOne);
  });

  testWidgets('admins see what happened', (tester) async {
    await openAsAdmin(tester, '/activity');
    expect(find.text('Delta: 5, New stock: 9'), findsOne);
    await tester.tap(find.byTooltip('Choose what to show'));
    await settle(tester);
    await tester.ensureVisible(find.text('Sign-in failed').last);
    await press(tester, 'Sign-in failed');
    expect(find.text('Only: Sign-in failed'), findsOne);
    expect(find.text('Stock changed'), findsNothing);
  });

  const adminPages = [
    '/dashboard',
    '/orders',
    '/orders/00000001-0000-4000-8000-000000000000',
    '/people',
    '/activity',
    '/products/new',
    '/products/987654321098/edit',
  ];

  testWidgets('only admins open the admin pages', (tester) async {
    for (final (person, home) in [
      ('staff', 'Hold the shopper’s pass inside the frame.'),
      ('shopper', 'Receipts'),
    ]) {
      final app = await TestApp.create(signedInAs: '$person@example.com');
      app.store.addPaidOrder();
      for (final page in adminPages) {
        await tester.pumpWidget(const SizedBox());
        await open(tester, app, start: page);
        expect(find.text(home), findsOne, reason: '$person $page');
      }
      expect(app.store.log.where((call) => call.contains('/admin/')), isEmpty);
    }
  });

  testWidgets('the admin pages fit with large text', (tester) async {
    for (final page in [...adminPages, '/products', '/products/987654321098', '/door']) {
      await tester.pumpWidget(const SizedBox());
      await openAsAdmin(tester, page, text: 2);
      expect(tester.takeException(), isNull, reason: page);
    }
  });

  testWidgets('deleting the account asks first and then signs out', (tester) async {
    final app = await TestApp.create(signedInAs: 'shopper@example.com');
    await open(tester, app, start: '/account');
    await press(tester, 'Delete account');
    expect(app.store.calls('DELETE /users/me'), 0);
    await press(tester, 'Delete account');
    expect(app.store.calls('DELETE /users/me'), 1);
    expect(app.api.session.user, isNull);
    expect(find.text('Sign in'), findsWidgets);
  });

  testWidgets('changing the password signs out', (tester) async {
    final app = await TestApp.create(signedInAs: 'shopper@example.com');
    await open(tester, app, start: '/account/password');
    await fill(tester, 'Current password', 'wrong-one');
    await fill(tester, 'New password', 'password2');
    await press(tester, 'Save password');
    expect(find.text('Current password is incorrect.'), findsOne);
    await fill(tester, 'Current password', 'password1');
    await press(tester, 'Save password');
    expect(find.text('Password saved. Sign in with it now.'), findsOne);
    expect(app.api.session.user, isNull);
  });

  testWidgets('pages load again after a failure', (tester) async {
    final app = await TestApp.create(signedInAs: 'shopper@example.com');
    app.store.onCall = (_) => throw http.ClientException('offline');
    await open(tester, app, start: '/receipts');
    expect(find.text('That did not load'), findsOne);
    app.store.onCall = null;
    await press(tester, 'Try again');
    expect(find.text('No receipts yet'), findsOne);
  });

  testWidgets('every page fits with large text', (tester) async {
    final sound = FakeSound.install();
    final app = await TestApp.create(signedInAs: 'shopper@example.com');
    final orderId = app.store.addPaidOrder();
    app.bag.add(milk);
    for (final page in [
      '/scan',
      '/bag',
      '/pay',
      '/receipts',
      '/receipts/$orderId',
      '/pass/$orderId',
      '/account',
      '/account/password',
    ]) {
      await tester.pumpWidget(const SizedBox());
      await open(tester, app, start: page, text: 2);
      expect(tester.takeException(), isNull, reason: page);
    }

    // The sheets scroll, also with a verdict on them.
    await tester.pumpWidget(const SizedBox());
    await open(tester, app, start: '/pass/$orderId', text: 2);
    await press(tester, 'Use sound instead');
    expect(tester.takeException(), isNull);

    final staff = await TestApp.create(signedInAs: 'staff@example.com');
    for (final page in ['/door', '/products', '/products/987654321098', '/account']) {
      await tester.pumpWidget(const SizedBox());
      await open(tester, staff, start: page, text: 2);
      expect(tester.takeException(), isNull, reason: page);
    }
    staff.store.addPaidOrder();
    await tester.pumpWidget(const SizedBox());
    await open(tester, staff, text: 2);
    await press(tester, 'Listen instead');
    await sound.hear('accepted', 1);
    await settle(tester);
    expect(find.text('Let them go'), findsOne);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });
}
