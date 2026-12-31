import 'package:noctule/noctule.dart' show TokenKey;

enum UserRole { shopper, staff, admin }

class User {
  const User({required this.email, required this.role});

  final String email;
  final UserRole role;

  bool get isStaff => role != UserRole.shopper;
}

/// Amounts are kept in whole paise, so adding them up is always exact.
int _cents(Object? amount) => ((amount as num) * 100).round();

DateTime? _date(Object? value) => value == null ? null : DateTime.parse(value as String).toLocal();

class Product {
  const Product({required this.id, required this.name, required this.cents});

  Product.fromJson(Map<String, dynamic> json)
    : id = json['id'] as String,
      name = json['name'] as String,
      cents = _cents(json['price']);

  final String id;
  final String name;
  final int cents;

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'price': cents / 100};
}

/// A product as the staff see it, with what shoppers do not need.
class StockItem {
  StockItem.fromJson(Map<String, dynamic> json)
    : barcode = json['barcode'] as String,
      name = json['name'] as String,
      category = json['category'] as String,
      cents = _cents(json['price']),
      stock = json['stockQuantity'] as int,
      isActive = json['isActive'] as bool,
      updatedAt = _date(json['updatedAt'])!;

  final String barcode;
  final String name;
  final String category;
  final int cents;
  final int stock;

  /// Whether shoppers can buy it.
  final bool isActive;
  final DateTime updatedAt;

  /// The same limit as in the website's admin pages.
  bool get isLow => stock < 10;
}

class OrderItem {
  OrderItem.fromJson(Map<String, dynamic> json)
    : name = json['productName'] as String,
      quantity = json['quantity'] as int,
      unitCents = _cents(json['unitPrice']);

  final String name;
  final int quantity;
  final int unitCents;
}

enum OrderStatus { pending, completed, cancelled, refunded }

class Order {
  Order.fromJson(Map<String, dynamic> json)
    : id = json['id'] as String,
      status = OrderStatus.values.byName((json['status'] as String).toLowerCase()),
      subtotalCents = _cents(json['subtotalAmount']),
      taxCents = _cents(json['taxAmount']),
      totalCents = _cents(json['totalAmount']),
      paidAt = _date(json['paidAt']),
      refundedAt = _date(json['refundedAt']),
      exitedAt = _date(json['exitedAt']),
      items = [
        for (final item in json['items'] as List) OrderItem.fromJson(item as Map<String, dynamic>),
      ];

  final String id;
  final OrderStatus status;
  final int subtotalCents;
  final int taxCents;
  final int totalCents;
  final DateTime? paidAt;
  final DateTime? refundedAt;
  final DateTime? exitedAt;
  final List<OrderItem> items;

  /// The start of the id, which is easier to read out.
  String get number => 'ORD-${id.substring(0, 8).toUpperCase()}';

  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);

  /// The API issues an exit pass only for paid orders that have not left the store.
  bool get canShowPass => status == OrderStatus.completed && exitedAt == null;

  /// Whether to offer the pass in the list. Older receipts still have it on their own page.
  bool get isPassDue =>
      canShowPass && paidAt != null && DateTime.now().difference(paidAt!).inHours < 24;
}

class ExitPass {
  ExitPass.fromJson(Map<String, dynamic> json)
    : token = json['token'] as String,
      expiresAt = _date(json['expiresAt'])!,
      soundTicket = json['soundTicket'] == null
          ? null
          : TokenKey.fromJson(json['soundTicket'] as Map<String, dynamic>);

  /// Shown as a QR code.
  final String token;
  final DateTime expiresAt;

  /// The same pass, for sending by sound.
  final TokenKey? soundTicket;
}

class ExitCheck {
  ExitCheck.fromJson(Map<String, dynamic> json)
    : totalCents = _cents(json['totalAmount']),
      itemCount = json['itemCount'] as int;

  final int totalCents;
  final int itemCount;
}
