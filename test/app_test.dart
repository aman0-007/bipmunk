import 'package:bipmunk/data/api.dart';
import 'package:bipmunk/data/models.dart';
import 'package:bipmunk/ui/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import 'fake_camera.dart';
import 'fake_store.dart';

const milk = Product(id: 'p2', name: 'Whole milk', cents: 349);

/// Lets answers and animations finish. pumpAndSettle would wait forever on pages with the camera,
/// which never starts in a test and keeps its spinner going.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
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
    await press(tester, r'Pay $6.98');
    expect(find.text('Paid. Off you go.'), findsOne);
    expect(find.byType(QrImageView), findsOne);

    await press(tester, 'See receipt');
    expect(find.text(r'2 × $3.49'), findsOne);
    expect(find.text('Thank you!'), findsOne);
    expect(app.bag.count, 0);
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
    await press(tester, r'Pay $3.49');
    expect(find.textContaining(r'The total changed from $3.49'), findsOne);
    await press(tester, r'Pay $3.84');
    expect(find.text('Paid. Off you go.'), findsOne);
  });

  testWidgets('paying offline keeps the bag and can be tried again', (tester) async {
    final app = await TestApp.create(signedInAs: 'shopper@example.com');
    app.bag.add(milk);
    await open(tester, app, start: '/pay');
    app.store.onCall = (_) => throw http.ClientException('offline');
    await press(tester, r'Pay $3.49');
    expect(find.textContaining('You seem to be offline'), findsOne);
    app.store.onCall = null;
    await press(tester, r'Pay $3.49');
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
    expect(find.text(r'1 thing, $3.49'), findsOne);
    await press(tester, 'Scan next pass');
    await check('pass-$orderId');
    expect(find.text('Pass already used'), findsOne);
    await press(tester, 'Scan again');
    await check('nonsense');
    expect(find.text('Pass not valid'), findsOne);
  });

  testWidgets('staff cannot shop', (tester) async {
    final app = await TestApp.create(signedInAs: 'staff@example.com');
    final orderId = app.store.addPaidOrder();
    for (final page in ['/scan', '/bag', '/pay', '/receipts/$orderId', '/pass/$orderId']) {
      await tester.pumpWidget(const SizedBox());
      await open(tester, app, start: page);
      expect(find.text('Door check'), findsOne, reason: page);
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

    final staff = await TestApp.create(signedInAs: 'staff@example.com');
    for (final page in ['/door', '/account']) {
      await tester.pumpWidget(const SizedBox());
      await open(tester, staff, start: page, text: 2);
      expect(tester.takeException(), isNull, reason: page);
    }
  });
}
