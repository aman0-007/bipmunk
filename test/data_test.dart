import 'dart:convert';

import 'package:bipmunk/data/api.dart';
import 'package:bipmunk/data/bag.dart';
import 'package:bipmunk/data/code_gate.dart';
import 'package:bipmunk/data/models.dart';
import 'package:bipmunk/data/session.dart';
import 'package:bipmunk/format.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_store.dart';

const milk = Product(id: 'p2', name: 'Whole milk', cents: 349);
const apples = Product(id: 'p1', name: 'Fuji apples', cents: 499);

Matcher failsWith(String message) =>
    throwsA(isA<ApiException>().having((error) => error.message, 'message', contains(message)));

void main() {
  late TestApp app;
  setUp(() async => app = await TestApp.create(signedInAs: 'shopper@example.com'));

  group('session', () {
    test('is stored and read back', () async {
      final again = Session();
      await again.load();
      expect(again.user!.email, 'shopper@example.com');
      expect(again.user!.role, UserRole.shopper);
    });

    test('renews a refused token once, also for several requests at the same time', () async {
      app.store.accessToken = 'expired';
      final found = await Future.wait([
        for (var i = 0; i < 4; i++) app.api.findProduct('987654321098'),
      ]);
      expect(found.map((product) => product.name), everyElement('Whole milk'));
      expect(app.store.calls('POST /auth/refresh'), 1);
    });

    test('signs out when it cannot be renewed', () async {
      app.store.accessToken = 'expired';
      app.store.onCall = (call) =>
          call == 'POST /auth/refresh' ? FakeStore.problem(401, 'Not valid.') : null;
      await expectLater(app.api.getReceipts(), failsWith('You were signed out'));
      expect(app.api.session.user, isNull);
    });

    test('stays signed in when offline', () async {
      app.store.accessToken = 'expired';
      app.store.onCall = (call) =>
          call == 'POST /auth/refresh' ? throw http.ClientException('offline') : null;
      await expectLater(app.api.getReceipts(), failsWith('offline'));
      expect(app.api.session.user, isNotNull);
    });

    test('a sign-out during a renewal stays signed out', () async {
      app.store.accessToken = 'expired';
      app.store.onCall = (call) {
        if (call == 'POST /auth/refresh') app.api.logout().ignore();
        return null;
      };
      await expectLater(app.api.getReceipts(), throwsA(isA<ApiException>()));
      expect(app.api.session.user, isNull);
    });

    test('a wrong current password is not mistaken for an expired session', () async {
      await expectLater(
        app.api.changePassword('wrong', 'password2'),
        failsWith('Current password is incorrect.'),
      );
      expect(app.store.calls('POST /auth/refresh'), 0);
      expect(app.api.session.user, isNotNull);
    });
  });

  group('errors', () {
    test('show the first field error', () async {
      app.store.onCall = (_) => http.Response(
        jsonEncode({
          'errors': {
            'Email': ['Enter a valid email.'],
          },
        }),
        400,
      );
      await expectLater(app.api.forgotPassword('x'), failsWith('Enter a valid email.'));
    });

    test('do not show a proxy page', () async {
      app.store.onCall = (_) => http.Response('<html>Bad gateway</html>', 502);
      await expectLater(app.api.getReceipts(), failsWith('could not do that right now'));
    });
  });

  test('a barcode is found with and without a leading zero', () async {
    expect((await app.api.findProduct('0987654321098')).name, 'Whole milk');
    app.store.products['0111111111111'] = {'id': 'p3', 'name': 'Tea', 'price': 1};
    expect((await app.api.findProduct('111111111111')).name, 'Tea');
    await expectLater(app.api.findProduct('5'), throwsA(isA<ApiException>()));
  });

  group('bag', () {
    test('adds up and survives a restart', () async {
      app.bag
        ..add(milk)
        ..add(apples)
        ..add(milk);
      expect(app.bag.count, 3);
      expect(app.bag.totalCents, 2 * 349 + 499);
      expect(app.bag.lastItem!.quantity, 2);

      final again = Bag(app.api, await SharedPreferences.getInstance(), taxRate: 0.1);
      expect(again.count, 3);
      expect(again.taxCents, 120);

      again.setQuantity(milk, 0);
      expect(again.items.single.product.name, 'Fuji apples');
    });

    test('starts empty when the saved one cannot be read', () async {
      app = await TestApp.create(saved: {'bag': '{broken'});
      expect(app.bag.count, 0);
    });

    test('shows what is left when someone else was faster', () async {
      final found = await app.api.findProduct('987654321098');
      app.bag
        ..add(found)
        ..add(found);
      app.store.products['987654321098']!['stockQuantity'] = 1;
      await expectLater(app.bag.pay(698), failsWith('Insufficient stock'));
      expect(app.bag.isOverLimit, isTrue);
      expect(app.bag.count, 2);

      app.bag.setQuantity(found, 1);
      expect(app.bag.items.single.isAtLimit, isTrue);
      expect((await app.bag.pay(349)).totalCents, 349);
      expect(app.bag.count, 0);
    });

    test('an unpaid order does not count against the bag', () async {
      final found = await app.api.findProduct('987654321098');
      app.bag.add(found);
      app.store.onCall = (call) =>
          call == 'POST /payments/dummy/simulate' ? throw http.ClientException('offline') : null;
      await expectLater(app.bag.pay(349), throwsA(anything));
      app.store.products['987654321098']!['stockQuantity'] = 0;
      await app.bag.refresh();
      expect(app.bag.isOverLimit, isFalse);
    });

    test('is paid for and emptied', () async {
      app.bag.add(milk);
      final order = await app.bag.pay(349);
      expect(order.status, OrderStatus.completed);
      expect(order.canShowPass, isTrue);
      expect(app.bag.count, 0);
    });

    test('is never paid twice when an answer is lost', () async {
      app.bag.add(milk);
      app.store.onCall = (call) => call.startsWith('GET /orders/') ? throw Exception('lost') : null;
      await expectLater(app.bag.pay(349), failsWith('offline'));
      expect(app.bag.count, 1);

      app.store.onCall = null;
      // As after a restart: a new bag from what was saved.
      final again = Bag(app.api, await SharedPreferences.getInstance(), taxRate: 0);
      await again.pay(349);
      expect(app.store.orders, hasLength(1));
      expect(app.store.calls('POST /payments/dummy/simulate'), 1);
    });

    test('is a new purchase after a change', () async {
      app.bag.add(milk);
      app.store.onCall = (call) => call.endsWith('payment-intent') ? throw Exception('lost') : null;
      await expectLater(app.bag.pay(349), failsWith('offline'));
      app.store.onCall = null;
      app.bag.add(milk);
      expect((await app.bag.pay(698)).totalCents, 698);
      expect(app.store.orders, hasLength(2));
    });

    test('asks again when the store has another total', () async {
      app.bag.add(milk);
      app.store.taxRate = 0.1;
      await expectLater(
        app.bag.pay(349),
        throwsA(isA<TotalChangedException>().having((e) => e.totalCents, 'total', 384)),
      );
      expect(app.store.calls('POST /payments/dummy/simulate'), 0);
      expect((await app.bag.pay(384)).status, OrderStatus.completed);
      expect(app.store.orders, hasLength(1));
    });

    test('makes a new order when the earlier one expired', () async {
      app.bag.add(milk);
      app.store.onCall = (call) => call.endsWith('payment-intent') ? throw Exception('lost') : null;
      await expectLater(app.bag.pay(349), failsWith('offline'));
      app.store.onCall = null;
      app.store.orders.single['status'] = 'Cancelled';
      expect((await app.bag.pay(349)).status, OrderStatus.completed);
      expect(app.store.orders, hasLength(2));
    });
  });

  test('a code in view counts once, and again after a gap', () {
    final gate = CodeGate();
    final start = DateTime(2026);
    DateTime at(int ms) => start.add(Duration(milliseconds: ms));
    expect(gate.isNew('a', at(0)), isTrue);
    expect(gate.isNew('a', at(1000)), isFalse);
    expect(gate.isNew('a', at(2000)), isFalse);
    expect(gate.isNew('a', at(4000)), isTrue);
    expect(gate.isNew('b', at(4100)), isTrue);
  });

  test('dates and amounts read well', () {
    final now = DateTime(2026, 3, 10, 9);
    expect(day(DateTime(2026, 3, 10, 1), now: now), 'Today');
    expect(day(DateTime(2026, 3, 9, 23), now: now), 'Yesterday');
    expect(day(DateTime(2026, 3, 5), now: now), 'Thursday');
    expect(day(DateTime(2026, 2, 1), now: now), '1 February');
    expect(day(DateTime(2025, 2, 1), now: now), '1 February 2025');
    expect(money(12345678), '₹1,23,456.78');
    expect(things(1), '1 thing');
  });
}
