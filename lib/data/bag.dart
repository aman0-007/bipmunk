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

  /// Whether the store has no more than this.
  bool get isAtLimit => product.stock != null && quantity >= product.stock!;
  bool get isOverLimit => product.stock != null && quantity > product.stock!;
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

  /// Whether the bag has more of something than the store.
  bool get isOverLimit => _items.any((item) => item.isOverLimit);

  /// Fails when the store does not have one more.
  void add(Product product) {
    final index = _items.indexWhere((item) => item.product.id == product.id);
    final quantity = index < 0 ? 0 : _items[index].quantity;
    if (BagItem(product, quantity).isAtLimit) {
      throw ApiException(
        quantity == 0
            ? '${product.name} is out of stock.'
            : 'Only ${product.stock} of ${product.name} left.',
      );
    }
    _lastId = product.id;
    _change(
      index < 0
          ? [BagItem(product, 1), ..._items]
          : ([..._items]..[index] = BagItem(product, quantity + 1)),
    );
  }

  /// A quantity of zero removes the product. More than the store has is ignored.
  void setQuantity(Product product, int quantity) => _change([
    for (final item in _items)
      if (item.product.id != product.id || (quantity > item.quantity && item.isAtLimit))
        item
      else if (quantity > 0)
        BagItem(item.product, quantity),
  ]);

  void clear() => _change([]);

  /// Asks the store how many it has now, as others shop too. What cannot be asked stays as it was.
  Future<void> refresh() async {
    // An order that is not paid yet has already taken its things from the stock.
    if (_storage.getString(_orderKey) != null) return;
    final found = await _ask();
    if (_storage.getString(_orderKey) == null) _update(found);
  }

  Future<Map<String, Product>> _ask() async {
    final found = <String, Product>{};
    await Future.wait([
      for (final BagItem(:product) in _items)
        if (product.barcode case final barcode?)
          _api
              .findProduct(barcode)
              .then(
                (now) => found[product.id] = now,
                onError: (Object error) {
                  if (error is ApiException && error.status == 404) {
                    found[product.id] = product.withStock(0);
                  }
                },
              ),
    ]);
    return found;
  }

  void _update(Map<String, Product> found) {
    _items = [
      for (final item in _items) BagItem(found[item.product.id] ?? item.product, item.quantity),
    ];
    _save();
    notifyListeners();
  }

  void _change(List<BagItem> items) {
    _items = items;
    // A changed bag is a new purchase, so an earlier unfinished order is never paid by mistake.
    _storage.remove(_orderKey);
    _save();
    notifyListeners();
  }

  void _save() => _storage.setString(
    _itemsKey,
    jsonEncode([
      for (final item in _items) {'product': item.product.toJson(), 'quantity': item.quantity},
    ]),
  );

  /// Creates the order, pays for it and empties the bag. Safe to call again after any failure, even
  /// a lost answer or a restart: an unchanged bag resumes the same order and is never paid twice.
  Future<Order> pay(int agreedCents) async {
    final bought = _items;
    final quantities = {for (final item in bought) item.product.id: item.quantity};

    var order = await _createOrder(quantities, await _orderKeyFor());
    if (order.status == OrderStatus.cancelled ||
        order.status == OrderStatus.refunded ||
        order.exitedAt != null) {
      // The earlier try expired or is already finished, so this is a new purchase.
      order = await _createOrder(quantities, await _orderKeyFor(startNew: true));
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

  Future<Order> _createOrder(Map<String, int> quantities, String key) async {
    try {
      return await _api.createOrder(quantities, key);
    } on ApiException catch (error) {
      if (error.status == 409) {
        // Someone else was faster. The bag then shows what is left.
        _update(await _ask());
        if (isOverLimit) _storage.remove(_orderKey).ignore();
      }
      rethrow;
    }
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
