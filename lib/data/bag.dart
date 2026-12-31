import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config.dart';
import 'api.dart';
import 'models.dart';

class BagItem {
  const BagItem(this.product, this.quantity);

  final Product product;
  final int quantity;
}

/// The store's total differs from the one the shopper agreed to, so nothing was charged.
class TotalChangedException implements Exception {
  const TotalChangedException(this.totalCents);

  final int totalCents;
}

/// What the shopper has picked up. It is saved on the phone, so it survives closing the app.
class Bag extends ChangeNotifier {
  Bag(this._api, this._storage, {double? taxRate}) : _taxRate = taxRate ?? _defaultTaxRate {
    try {
      final saved = jsonDecode(_storage.getString(_itemsKey) ?? '[]') as List;
      _items = [
        for (final item in saved.cast<Map<String, dynamic>>())
          BagItem(
            Product.fromJson(item['product'] as Map<String, dynamic>),
            item['quantity'] as int,
          ),
      ];
    } catch (_) {
      _items = [];
    }
  }

  static const _itemsKey = 'bag';
  static const _orderKey = 'bag_order_key';
  static final _defaultTaxRate = taxRate;

  final Api _api;
  final SharedPreferences _storage;
  final double _taxRate;
  List<BagItem> _items = [];
  String? _lastId;

  List<BagItem> get items => List.unmodifiable(_items);

  /// The thing added most recently, while it is still in the bag.
  BagItem? get lastItem => _items.where((item) => item.product.id == _lastId).firstOrNull;

  int get count => _items.fold(0, (sum, item) => sum + item.quantity);
  int get subtotalCents => _items.fold(0, (sum, item) => sum + item.product.cents * item.quantity);

  /// An estimate; the store sets the final tax.
  int get taxCents => (subtotalCents * _taxRate).round();
  int get totalCents => subtotalCents + taxCents;

  void add(Product product) {
    final index = _items.indexWhere((item) => item.product.id == product.id);
    _lastId = product.id;
    _change(
      index < 0
          ? [BagItem(product, 1), ..._items]
          : ([..._items]..[index] = BagItem(product, _items[index].quantity + 1)),
    );
  }

  /// A quantity of zero removes the product.
  void setQuantity(Product product, int quantity) => _change([
    for (final item in _items)
      if (item.product.id != product.id)
        item
      else if (quantity > 0)
        BagItem(item.product, quantity),
  ]);

  void clear() => _change([]);

  void _change(List<BagItem> items) {
    _items = items;
    // A changed bag is a new purchase, so an earlier unfinished order is never paid by mistake.
    _storage.remove(_orderKey);
    _storage.setString(
      _itemsKey,
      jsonEncode([
        for (final item in items) {'product': item.product.toJson(), 'quantity': item.quantity},
      ]),
    );
    notifyListeners();
  }

  /// Creates the order, pays for it and empties the bag. Safe to call again after any failure, even
  /// a lost answer or a restart: an unchanged bag resumes the same order and is never paid twice.
  Future<Order> pay(int agreedCents) async {
    final bought = _items;
    final quantities = {for (final item in bought) item.product.id: item.quantity};

    var order = await _api.createOrder(quantities, await _orderKeyFor());
    if (order.status == OrderStatus.cancelled ||
        order.status == OrderStatus.refunded ||
        order.exitedAt != null) {
      // The earlier try expired or is already finished, so this is a new purchase.
      order = await _api.createOrder(quantities, await _orderKeyFor(startNew: true));
    }
    if (order.status == OrderStatus.pending) {
      if (order.totalCents != agreedCents) throw TotalChangedException(order.totalCents);
      await _api.payWithTestCard(order.id);
      order = await _api.getOrder(order.id);
    }
    if (order.status != OrderStatus.completed) {
      throw const ApiException('The payment did not go through. Please try again.');
    }
    if (identical(_items, bought)) clear();
    return order;
  }

  Future<String> _orderKeyFor({bool startNew = false}) async {
    final saved = startNew ? null : _storage.getString(_orderKey);
    if (saved != null) return saved;
    final random = Random.secure();
    final key = [for (var i = 0; i < 16; i++) random.nextInt(256).toRadixString(16).padLeft(2, '0')]
        .join();
    // Stored before the order is made, so a restart in between still finds it.
    await _storage.setString(_orderKey, key);
    return key;
  }
}
