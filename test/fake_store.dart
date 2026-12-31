import 'dart:convert';

import 'package:bipmunk/app.dart';
import 'package:bipmunk/data/api.dart';
import 'package:bipmunk/data/bag.dart';
import 'package:bipmunk/data/session.dart';
import 'package:bipmunk/data/settings.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// An in-memory store that follows the same rules as the bipmunk API.
class FakeStore {
  final accounts = {
    'shopper@example.com': ('password1', 'Shopper'),
    'staff@example.com': ('password1', 'Staff'),
    'admin@example.com': ('password1', 'Admin'),
  };
  final products = {
    '123456789012': _product(
      'p1',
      '123456789012',
      'Fuji apples',
      4.99,
      'Fruit and vegetables',
      120,
    ),
    '987654321098': _product('p2', '987654321098', 'Whole milk', 3.49, 'Dairy', 4),
  };

  static Map<String, dynamic> _product(
    String id,
    String barcode,
    String name,
    double price,
    String category,
    int stock,
  ) => {
    'id': id,
    'barcode': barcode,
    'name': name,
    'price': price,
    'category': category,
    'stockQuantity': stock,
    'isActive': true,
    'updatedAt': '2026-01-05T09:30:00Z',
  };

  /// Adds more products, enough for several pages.
  void addProducts(int count) {
    for (var i = 1; i <= count; i++) {
      final barcode = '20000${'$i'.padLeft(7, '0')}';
      final name = 'Rice number ${'$i'.padLeft(3, '0')}';
      products[barcode] = _product('r$i', barcode, name, 50, 'Rice and grains', 40);
    }
  }

  final orders = <Map<String, dynamic>>[];

  /// The audit log, newest first.
  final activity = <Map<String, dynamic>>[
    {
      'action': 'product.stock_adjusted',
      'details': '{"Delta":5,"NewStock":9,"StoreId":"s1"}',
      'createdAt': '2026-01-05T10:00:00Z',
    },
    {
      'action': 'auth.login_failed',
      'details': '{"Reason":"wrong_password"}',
      'createdAt': '2026-01-05T09:00:00Z',
    },
  ];

  /// What the last refund or cancellation asked for.
  Map<String, dynamic>? lastBody;

  /// Adds an order that someone has paid, and returns its id.
  String addPaidOrder() {
    final order = _newOrder([
      {'productId': 'p2', 'quantity': 1},
    ]);
    order['status'] = 'Completed';
    order['paidAt'] = DateTime.now().toUtc().toIso8601String();
    orders.add(order);
    return order['id'] as String;
  }

  final _orderByKey = <String, Map<String, dynamic>>{};

  /// Every request, for example "POST /orders".
  final log = <String>[];

  /// Makes a request fail: return a response, or throw to act as if offline.
  http.Response? Function(String call)? onCall;
  Duration passLife = const Duration(minutes: 15);
  double taxRate = 0;

  int _count = 0;
  String accessToken = '';
  String _refreshToken = '';
  String _email = '';

  late final client = MockClient((request) async {
    final call = '${request.method} ${request.url.path.replaceFirst('/api/v1', '')}';
    log.add(call);
    return onCall?.call(call) ?? _answer(call, request);
  });

  int calls(String call) => log.where((entry) => entry == call).length;

  Map<String, dynamic> tokens(String email) {
    _email = email;
    final claims = {'email': email, 'role': accounts[email]!.$2, 'n': ++_count};
    accessToken = 'x.${base64Url.encode(utf8.encode(jsonEncode(claims)))}.x';
    _refreshToken = 'refresh$_count';
    return {'accessToken': accessToken, 'refreshToken': _refreshToken};
  }

  static http.Response ok(Object? body) => http.Response.bytes(utf8.encode(jsonEncode(body)), 200);
  static http.Response problem(int status, [String? detail]) =>
      http.Response(jsonEncode({'status': status, 'detail': ?detail}), status);

  http.Response _answer(String call, http.Request request) {
    final body = request.body.isEmpty
        ? const <String, dynamic>{}
        : jsonDecode(request.body) as Map<String, dynamic>;
    switch (call) {
      case 'POST /auth/login':
        final email = body['email'] as String;
        return accounts[email]?.$1 == body['password']
            ? ok(tokens(email))
            : problem(401, 'Invalid email or password.');
      case 'POST /auth/register':
        accounts.putIfAbsent(
          body['email'] as String,
          () => (body['password'] as String, 'Shopper'),
        );
        return ok({'message': 'ok'});
      case 'POST /auth/refresh':
        return body['refreshToken'] == _refreshToken
            ? ok(tokens(_email))
            : problem(401, 'Refresh token is not valid.');
      case 'POST /auth/logout' || 'POST /auth/forgot-password' || 'POST /auth/reset-password':
        return ok({'message': 'ok'});
      case 'GET /product-pictures':
        return http.Response(
          '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 9 9"><rect width="9" height="9"/></svg>',
          200,
        );
    }

    if (request.headers['Authorization'] != 'Bearer $accessToken') return problem(401);
    final parts = call.split('/');
    switch (call) {
      case 'POST /auth/change-password':
        return accounts[_email]!.$1 == body['currentPassword']
            ? ok({'message': 'ok'})
            : problem(401, 'Current password is incorrect.');
      case 'POST /auth/logout-all' || 'DELETE /users/me':
        return http.Response('', 204);
      case 'POST /products':
        if (products.containsKey(body['barcode'])) {
          return problem(409, 'A product with this barcode already exists in this store.');
        }
        return ok(
          products[body['barcode'] as String] = _product(
            'new${products.length}',
            body['barcode'] as String,
            body['name'] as String,
            (body['price'] as num).toDouble(),
            body['category'] as String,
            body['stockQuantity'] as int,
          ),
        );
      case 'GET /admin/orders':
        final status = request.url.queryParameters['status'];
        return ok({
          'items': [
            for (final order in orders.reversed)
              if (status == null || (order['status'] as String).toLowerCase() == status) order,
          ],
          'hasNextPage': false,
        });
      case 'GET /admin/audit-logs':
        final action = request.url.queryParameters['action'];
        return ok({
          'items': [
            for (final item in activity)
              if (action == null || item['action'] == action) item,
          ],
          'hasNextPage': false,
        });
      case 'PUT /admin/users/role':
        final person = accounts[body['email']];
        if (person == null) return problem(404, 'User account was not found.');
        accounts[body['email'] as String] = (person.$1, body['role'] as String);
        return http.Response('', 204);
      case 'GET /products':
        final query = request.url.queryParameters;
        final search = (query['search'] ?? '').toLowerCase();
        final found = [
          for (final product in products.values)
            if (product['isActive'] == true ||
                (query['includeInactive'] == 'true' && accounts[_email]!.$2 == 'Admin'))
              if ('${product['name']} ${product['barcode']} ${product['category']}'
                  .toLowerCase()
                  .contains(search))
                product,
        ]..sort((a, b) => (a['name'] as String).compareTo(b['name'] as String));
        final size = int.parse(query['pageSize']!);
        final end = int.parse(query['page']!) * size;
        return ok({
          'items': found.skip(end - size).take(size).toList(),
          'hasNextPage': end < found.length,
        });
      case 'GET /orders':
        return ok({'items': orders.reversed.toList(), 'hasNextPage': false});
      case 'POST /orders':
        if (accounts[_email]!.$2 != 'Shopper') return problem(403);
        for (final item in (body['items'] as List).cast<Map<String, dynamic>>()) {
          final product = products.values.firstWhere((p) => p['id'] == item['productId']);
          if ((product['stockQuantity'] as int) < (item['quantity'] as int)) {
            return problem(409, 'Insufficient stock.');
          }
        }
        final order = _orderByKey.putIfAbsent(request.headers['Idempotency-Key']!, () {
          final created = _newOrder(body['items'] as List);
          orders.add(created);
          return created;
        });
        return ok(order);
      case 'POST /payments/dummy/simulate':
        final order = orders.firstWhere(
          (order) => 'pay-${order['id']}' == body['paymentReference'],
        );
        order['status'] = 'Completed';
        order['paidAt'] = DateTime.now().toUtc().toIso8601String();
        return ok({});
      case 'POST /orders/verify-exit':
        return _letOut(orders.where((order) => 'pass-${order['id']}' == body['token']).firstOrNull);
      case 'POST /orders/verify-exit/sound':
        return _letOut(orders.elementAtOrNull((body['passNumber'] as int) - 1));
      case 'GET /orders/sound-door-keys':
        return ok([
          {'domainId': 1, 'secret': 'ZG9vcg==', 'validFrom': 0, 'validUntil': 4102444800},
        ]);
    }
    if (parts[1] == 'admin') {
      final order = orders.firstWhere((order) => order['id'] == parts[3]);
      final isRefund = parts[4] == 'refund';
      lastBody = body;
      order['status'] = isRefund ? 'Refunded' : 'Cancelled';
      if (isRefund) order['refundedAt'] = DateTime.now().toUtc().toIso8601String();
      return isRefund ? ok({}) : http.Response('', 204);
    }
    if (parts[1] == 'products' && request.method != 'GET') {
      final product = products.values.firstWhere((product) => product['id'] == parts[2]);
      switch (request.method) {
        case 'DELETE':
          product['isActive'] = false;
          return http.Response('', 204);
        case 'PATCH':
          product['stockQuantity'] = (product['stockQuantity'] as int) + (body['delta'] as int);
        default:
          product.addAll(body);
      }
      return ok(product);
    }
    if (parts[1] == 'products') {
      final product = products[parts[2]];
      return product == null ? problem(404, 'Product was not found.') : ok(product);
    }
    if (parts[1] == 'orders') {
      final order = orders.firstWhere((order) => order['id'] == parts[2]);
      return switch (parts.elementAtOrNull(3)) {
        'payment-intent' => ok({'paymentReference': 'pay-${order['id']}'}),
        'exit-pass' => ok({
          'token': 'pass-${order['id']}',
          'expiresAt': DateTime.now().add(passLife).toUtc().toIso8601String(),
          'soundTicket': {
            'purpose': 'ticket',
            'domainId': 1,
            'subjectId': orders.indexOf(order) + 1,
            'secret': 'dGlja2V0',
            'validUntil': 4102444800,
          },
        }),
        _ => ok(order),
      };
    }
    return problem(404, 'Not found.');
  }

  http.Response _letOut(Map<String, dynamic>? order) {
    if (order == null) return problem(404, 'Order was not found.');
    if (order['exitedAt'] != null) return problem(409, 'Exit pass has already been used.');
    order['exitedAt'] = DateTime.now().toUtc().toIso8601String();
    return ok({
      'totalAmount': order['totalAmount'],
      'itemCount': (order['items'] as List).fold<int>(
        0,
        (sum, item) => sum + ((item as Map)['quantity'] as int),
      ),
    });
  }

  Map<String, dynamic> _newOrder(List items) {
    final lines = [
      for (final item in items.cast<Map<String, dynamic>>())
        {
          'productName': products.values.firstWhere((p) => p['id'] == item['productId'])['name'],
          'quantity': item['quantity'],
          'unitPrice': products.values.firstWhere((p) => p['id'] == item['productId'])['price'],
        },
    ];
    final subtotal = lines.fold<double>(
      0,
      (sum, line) => sum + (line['unitPrice'] as num) * (line['quantity'] as int),
    );
    final tax = (subtotal * taxRate * 100).round() / 100;
    return {
      'id': '0000000${orders.length + 1}-0000-4000-8000-000000000000',
      'status': 'Pending',
      'createdAt': DateTime.now().toUtc().toIso8601String(),
      'subtotalAmount': subtotal,
      'taxAmount': tax,
      'totalAmount': subtotal + tax,
      'items': lines,
    };
  }
}

/// The app's own parts, connected to a [FakeStore].
class TestApp {
  TestApp._(this.store, this.api, this.bag, this.settings);

  final FakeStore store;
  final Api api;
  final Bag bag;
  final Settings settings;

  static Future<TestApp> create({
    String? signedInAs,
    bool isFirstTime = false,
    Map<String, Object> saved = const {},
  }) async {
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({if (!isFirstTime) 'intro_seen': true, ...saved});
    final store = FakeStore();
    final session = Session();
    if (signedInAs != null) await session.save(store.tokens(signedInAs));
    final api = Api(session, client: store.client, baseUrl: 'https://store.test');
    final storage = await SharedPreferences.getInstance();
    return TestApp._(store, api, Bag(api, storage, taxRate: 0), Settings(storage));
  }

  BipmunkApp widget({String start = '/'}) =>
      BipmunkApp(api: api, bag: bag, settings: settings, start: start);
}
