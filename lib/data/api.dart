import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart' show ValueNotifier;
import 'package:http/http.dart' as http;
import 'package:noctule/noctule.dart' show IssuerKey;

import '../config.dart';
import 'models.dart';
import 'session.dart';

/// Something that went wrong, in words that can be shown to people.
class ApiException implements Exception {
  const ApiException(this.message, [this.status]);

  final String message;

  /// Null when the store could not be reached.
  final int? status;

  @override
  String toString() => message;
}

String errorText(Object error) =>
    error is ApiException ? error.message : 'Something went wrong. Please try again.';

/// Everything the app asks of the bipmunk API.
class Api {
  Api(this.session, {http.Client? client, this.baseUrl = apiUrl})
    : client = client ?? http.Client();

  final Session session;
  final String baseUrl;
  final http.Client client;

  static const _timeout = Duration(seconds: 15);

  // Sign-in and account

  Future<void> login(String email, String password) async {
    final tokens = await _send(
      'POST',
      '/auth/login',
      body: {'email': email.trim(), 'password': password},
      isPublic: true,
    );
    await session.save(tokens as Map<String, dynamic>);
  }

  /// Creates a shopper account. The API answers the same way when the email is already taken.
  Future<void> register(String email, String password) => _send(
    'POST',
    '/auth/register',
    body: {'email': email.trim(), 'password': password},
    isPublic: true,
  );

  /// Signs out on this phone at once. Ending the session at the store may fail quietly.
  Future<void> logout() async {
    final refreshToken = session.refreshToken;
    await session.clear();
    if (refreshToken != null) _revoke(refreshToken).ignore();
  }

  Future<void> logoutEverywhere() async {
    await _send('POST', '/auth/logout-all');
    await session.clear();
  }

  Future<void> forgotPassword(String email) =>
      _send('POST', '/auth/forgot-password', body: {'email': email.trim()}, isPublic: true);

  Future<void> resetPassword(String token, String newPassword) => _send(
    'POST',
    '/auth/reset-password',
    body: {'token': token.trim(), 'newPassword': newPassword},
    isPublic: true,
  );

  /// The API ends every session after this, so the person signs in again.
  Future<void> changePassword(String current, String next) async {
    await _send(
      'POST',
      '/auth/change-password',
      body: {'currentPassword': current, 'newPassword': next},
    );
    await session.clear();
  }

  /// Removes the account's personal details for good.
  Future<void> deleteAccount() async {
    await _send('DELETE', '/users/me');
    await session.clear();
  }

  // Shopping

  /// Looks a scanned code up. A 12-digit UPC-A code is the same as the 13-digit EAN with a leading
  /// zero, and scanners report either one, so the other form is tried when the first is unknown.
  Future<Product> findProduct(String code) async {
    final barcode = code.trim();
    Future<Product> find(String code) async => Product.fromJson(
      await _send('GET', '/products/${Uri.encodeComponent(code)}') as Map<String, dynamic>,
    );
    try {
      return await find(barcode);
    } on ApiException catch (error) {
      final other = RegExp(r'^0\d{12}$').hasMatch(barcode)
          ? barcode.substring(1)
          : RegExp(r'^\d{12}$').hasMatch(barcode)
          ? '0$barcode'
          : null;
      if (error.status != 404 || other == null) rethrow;
      return find(other);
    }
  }

  /// Creates an unpaid order. The same key again gives the same order instead of a second one.
  Future<Order> createOrder(Map<String, int> quantities, String key) async => Order.fromJson(
    await _send(
      'POST',
      '/orders',
      headers: {'Idempotency-Key': key},
      body: {
        'items': [
          for (final MapEntry(key: productId, value: quantity) in quantities.entries)
            {'productId': productId, 'quantity': quantity},
        ],
      },
    ) as Map<String, dynamic>,
  );

  Future<Order> getOrder(String id) async =>
      Order.fromJson(await _send('GET', '/orders/$id') as Map<String, dynamic>);

  /// Pays through the API's test provider, until a real one is connected.
  Future<void> payWithTestCard(String orderId) async {
    final intent = await _send('POST', '/orders/$orderId/payment-intent') as Map<String, dynamic>;
    await _send(
      'POST',
      '/payments/dummy/simulate',
      body: {'paymentReference': intent['paymentReference'], 'outcome': 'payment.succeeded'},
    );
  }

  /// Staff only. One page of products by name, and whether there are more. The search covers the
  /// name, the barcode and the category. Only admins get products that are off sale, if they ask.
  Future<(List<StockItem>, bool)> getProducts({
    String search = '',
    bool withOffSale = false,
    int page = 1,
    int pageSize = 30,
  }) async {
    final query = Uri(
      queryParameters: {
        'page': '$page',
        'pageSize': '$pageSize',
        if (withOffSale) 'includeInactive': 'true',
        if (search.isNotEmpty) 'search': search,
      },
    ).query;
    return _page('/products?$query', StockItem.fromJson);
  }

  /// Staff only. The details of one product.
  Future<StockItem> getStockItem(String barcode) async => StockItem.fromJson(
    await _send('GET', '/products/${Uri.encodeComponent(barcode)}') as Map<String, dynamic>,
  );

  /// Where the drawing of a product is. It needs no sign-in.
  String pictureUrl(String name, String category) =>
      Uri.parse('$baseUrl/api/v1/product-pictures')
          .replace(queryParameters: {'name': name, 'category': category})
          .toString();

  // The store, for admins only

  /// Goes up after each change an admin makes, so that open pages load again.
  final storeChanges = ValueNotifier(0);

  Future<Object?> _change(String method, String path, [Object? body]) async {
    final result = await _send(method, path, body: body);
    storeChanges.value++;
    return result;
  }

  Future<(List<T>, bool)> _page<T>(String path, T Function(Map<String, dynamic>) read) async {
    final result = await _send('GET', path) as Map<String, dynamic>;
    return (
      [for (final item in result['items'] as List) read(item as Map<String, dynamic>)],
      result['hasNextPage'] == true,
    );
  }

  Future<void> addProduct({
    required String barcode,
    required String name,
    required String category,
    required int cents,
    required int stock,
  }) => _change('POST', '/products', {
    'barcode': barcode,
    'name': name,
    'category': category,
    'price': cents / 100,
    'stockQuantity': stock,
  });

  Future<void> saveProduct(
    String id, {
    required String name,
    required String category,
    required int cents,
    required bool isActive,
  }) => _change('PUT', '/products/$id', {
    'name': name,
    'category': category,
    'price': cents / 100,
    'isActive': isActive,
  });

  /// Takes a product off sale. The API keeps it, because past orders point to it.
  Future<void> removeProduct(String id) => _change('DELETE', '/products/$id');

  /// Adds to the stock, or takes away with a negative number. Sales made meanwhile still count.
  Future<void> changeStock(String id, int by) =>
      _change('PATCH', '/products/$id/stock', {'delta': by});

  /// One page of everyone's orders, newest first, and whether there are more.
  Future<(List<Order>, bool)> getAllOrders({OrderStatus? status, int page = 1, int pageSize = 30}) {
    final filter = status == null ? '' : '&status=${status.name}';
    return _page('/admin/orders?page=$page&pageSize=$pageSize$filter', Order.fromJson);
  }

  /// Only for orders that are not paid. The things go back into stock.
  Future<void> cancelOrder(String id) => _change('POST', '/admin/orders/$id/cancel');

  Future<void> refundOrder(String id, {required String reason, required bool restock}) => _change(
    'POST',
    '/admin/orders/$id/refund',
    {if (reason.isNotEmpty) 'reason': reason, 'restock': restock},
  );

  /// The person is signed out everywhere and gets the new role when they sign in again.
  Future<void> setRole(String email, UserRole role) => _change('PUT', '/admin/users/role', {
    'email': email.trim(),
    'role': role == UserRole.staff ? 'Staff' : 'Shopper',
  });

  /// One page of what happened, newest first, and whether there is more.
  Future<(List<Activity>, bool)> getActivity({String action = '', int page = 1}) => _page(
    '/admin/audit-logs?page=$page&pageSize=30${action.isEmpty ? '' : '&action=$action'}',
    Activity.fromJson,
  );

  /// Reads the orders of the last week, up to a thousand, and all products.
  Future<StoreSummary> getSummary() async {
    final now = DateTime.now();
    final from = DateTime(now.year, now.month, now.day - StoreSummary.dayCount + 1);

    Future<(List<Order>, bool)> readOrders() async {
      final orders = <Order>[];
      for (var page = 1; page <= 10; page++) {
        final (items, hasMore) = await getAllOrders(page: page, pageSize: 100);
        orders.addAll(items);
        if (!hasMore || items.last.createdAt.isBefore(from)) return (orders, false);
      }
      return (orders, true);
    }

    Future<List<StockItem>> readProducts() async {
      final products = <StockItem>[];
      for (var page = 1; ; page++) {
        final (items, hasMore) = await getProducts(page: page, pageSize: 100);
        products.addAll(items);
        if (!hasMore) return products;
      }
    }

    final [found, products] = await Future.wait<Object>([readOrders(), readProducts()]);
    final (orders, isPartial) = found as (List<Order>, bool);
    return StoreSummary(
      orders: orders,
      products: products as List<StockItem>,
      isPartial: isPartial,
      now: now,
    );
  }

  // Receipts

  /// Every order that was paid for, newest first.
  Future<List<Order>> getReceipts() async {
    final receipts = <Order>[];
    for (var page = 1; ; page++) {
      final result = await _send('GET', '/orders?page=$page&pageSize=100') as Map<String, dynamic>;
      for (final item in result['items'] as List) {
        final order = Order.fromJson(item as Map<String, dynamic>);
        if (order.paidAt != null) receipts.add(order);
      }
      if (result['hasNextPage'] != true) return receipts;
    }
  }

  // Exit passes

  /// The pass expires, so ask for it when it is shown.
  Future<ExitPass> issueExitPass(String orderId) async =>
      ExitPass.fromJson(await _send('POST', '/orders/$orderId/exit-pass') as Map<String, dynamic>);

  /// Staff only. Each pass works once.
  Future<ExitCheck> checkExitPass(String token) async => ExitCheck.fromJson(
    await _send('POST', '/orders/verify-exit', body: {'token': token.trim()})
        as Map<String, dynamic>,
  );

  /// Staff only. The keys that recognise passes sent by sound, new each day.
  Future<List<IssuerKey>> getSoundDoorKeys() async => [
    for (final key in await _send('GET', '/orders/sound-door-keys') as List)
      IssuerKey.fromJson(key as Map<String, dynamic>),
  ];

  /// Staff only. The number comes with a pass that this phone has heard.
  Future<ExitCheck> checkSoundPass(int passNumber) async => ExitCheck.fromJson(
    await _send('POST', '/orders/verify-exit/sound', body: {'passNumber': passNumber})
        as Map<String, dynamic>,
  );

  // Requests

  Future<void> _revoke(String refreshToken) =>
      _send('POST', '/auth/logout', body: {'refreshToken': refreshToken}, isPublic: true);

  Future<Object?> _send(
    String method,
    String path, {
    Object? body,
    Map<String, String> headers = const {},
    bool isPublic = false,
  }) async {
    final token = isPublic ? null : session.accessToken;
    var response = await _request(method, path, body, headers, token);
    // A 401 with a reason is about the request itself, such as a wrong current password or an
    // expired exit pass. Only one without a reason means the access token was refused.
    if (response.statusCode == 401 && token != null && _json(response)?['detail'] == null) {
      final newToken = await _refresh(token);
      if (newToken != null) response = await _request(method, path, body, headers, newToken);
    }
    if (response.statusCode >= 400) throw _error(response);
    return response.body.isEmpty ? null : jsonDecode(utf8.decode(response.bodyBytes));
  }

  Future<http.Response> _request(
    String method,
    String path,
    Object? body,
    Map<String, String> headers,
    String? token,
  ) async {
    if (baseUrl.isEmpty) {
      throw const ApiException('This app was built without a store address (API_URL).');
    }
    final request = http.Request(method, Uri.parse('$baseUrl/api/v1$path'))
      ..headers.addAll({
        'Accept': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
        ...headers,
      });
    if (body != null) {
      request
        ..headers['Content-Type'] = 'application/json'
        ..body = jsonEncode(body);
    }
    try {
      return await client.send(request).then(http.Response.fromStream).timeout(_timeout);
    } on Exception {
      throw const ApiException('You seem to be offline. Check your connection and try again.');
    }
  }

  Future<String?>? _refreshing;

  /// Renews the access token, or returns null when the session has ended. Refresh tokens work once
  /// and the API ends the session if one is used again, so only one renewal runs at a time.
  Future<String?> _refresh(String refusedToken) {
    if (session.accessToken != refusedToken) return Future.value(session.accessToken);
    return _refreshing ??= _renew().whenComplete(() => _refreshing = null);
  }

  Future<String?> _renew() async {
    final refreshToken = session.refreshToken;
    if (refreshToken == null) return null;
    try {
      final tokens = await _send(
        'POST',
        '/auth/refresh',
        body: {'refreshToken': refreshToken},
        isPublic: true,
      ) as Map<String, dynamic>;
      if (session.refreshToken != refreshToken) {
        // Signed out meanwhile: do not bring the session back.
        _revoke(tokens['refreshToken'] as String).ignore();
        return null;
      }
      await session.save(tokens);
      return session.accessToken;
    } on ApiException catch (error) {
      if (error.status != 400 && error.status != 401) rethrow; // Stay signed in while offline.
      if (session.refreshToken == refreshToken) await session.clear();
      return null;
    }
  }

  static Map<String, dynamic>? _json(http.Response response) {
    try {
      return jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  static ApiException _error(http.Response response) {
    final json = _json(response);
    final errors = json?['errors'];
    final message = errors is Map && errors.isNotEmpty
        ? (errors.values.first as List).first as String
        : json?['detail'] as String?;
    final status = response.statusCode;
    return ApiException(
      message ??
          switch (status) {
            401 => 'You were signed out. Please sign in again.',
            403 => 'You are not allowed to do that.',
            429 => 'Too many tries. Wait a minute and try again.',
            _ => 'The store could not do that right now. Please try again.',
          },
      status,
    );
  }
}
