import 'package:noctule/noctule.dart' show TokenKey;

enum UserRole { shopper, staff, admin }

class User {
  const User({required this.email, required this.role});

  final String email;
  final UserRole role;

  /// Staff and admins, who work in the store.
  bool get isStaff => role != UserRole.shopper;
  bool get isAdmin => role == UserRole.admin;
}

/// Amounts are kept in whole paise, so adding them up is always exact.
int _cents(Object? amount) => ((amount as num) * 100).round();

DateTime? _date(Object? value) => value == null ? null : DateTime.parse(value as String).toLocal();

class Product {
  const Product({
    required this.id,
    required this.name,
    required this.cents,
    this.barcode,
    this.stock,
  });

  Product.fromJson(Map<String, dynamic> json)
    : id = json['id'] as String,
      name = json['name'] as String,
      cents = _cents(json['price']),
      barcode = json['barcode'] as String?,
      stock = json['stockQuantity'] as int?;

  final String id;
  final String name;
  final int cents;

  // Both are missing in a bag that an older version of the app saved.
  final String? barcode;

  /// How many the store had when it was last asked.
  final int? stock;

  Product withStock(int stock) =>
      Product(id: id, name: name, cents: cents, barcode: barcode, stock: stock);

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'price': cents / 100,
    'barcode': barcode,
    'stockQuantity': stock,
  };
}

/// A product as the staff see it, with what shoppers do not need.
class StockItem {
  const StockItem({
    required this.id,
    required this.barcode,
    required this.name,
    required this.category,
    required this.cents,
    required this.stock,
    required this.isActive,
    required this.updatedAt,
  });

  StockItem.fromJson(Map<String, dynamic> json)
    : id = json['id'] as String,
      barcode = json['barcode'] as String,
      name = json['name'] as String,
      category = json['category'] as String,
      cents = _cents(json['price']),
      stock = json['stockQuantity'] as int,
      isActive = json['isActive'] as bool,
      updatedAt = _date(json['updatedAt'])!;

  final String id;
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
      createdAt = _date(json['createdAt'])!,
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
  final DateTime createdAt;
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

/// Something that happened in the store, from the API's audit log.
class Activity {
  Activity.fromJson(Map<String, dynamic> json)
    : action = json['action'] as String,
      details = json['details'] as String?,
      createdAt = _date(json['createdAt'])!;

  final String action;

  /// JSON whose fields depend on the action.
  final String? details;
  final DateTime createdAt;
}

/// The sales of one day, without refunded orders.
class DaySales {
  DaySales(this.date);

  final DateTime date;
  int cents = 0;
  int orders = 0;
}

/// What the dashboard shows, worked out from the store's orders and products.
class StoreSummary {
  StoreSummary({
    required List<Order> orders,
    required List<StockItem> products,
    required this.isPartial,
    required DateTime now,
  }) : latest = orders.take(3).toList(),
       low = products.where((item) => item.isActive && item.isLow).toList()
         ..sort((a, b) => a.stock.compareTo(b.stock)),
       productCount = products.where((item) => item.isActive).length,
       days = [
         for (var ago = dayCount - 1; ago >= 0; ago--)
           DaySales(DateTime(now.year, now.month, now.day - ago)),
       ] {
    for (final order in orders) {
      if (order.status == OrderStatus.pending) unpaid++;
      final paidAt = order.paidAt;
      if (paidAt == null) continue;
      final day = days
          .where((day) => DateTime(paidAt.year, paidAt.month, paidAt.day) == day.date)
          .firstOrNull;
      if (day == null) continue;
      if (order.status == OrderStatus.refunded) {
        refunded++;
      } else if (order.status == OrderStatus.completed) {
        day
          ..cents += order.totalCents
          ..orders += 1;
        if (order.exitedAt == null && day == days.last) inStore++;
      }
    }
  }

  static const dayCount = 7;

  /// The last seven days, today last.
  final List<DaySales> days;
  final List<Order> latest;

  /// Products that are running out, the emptiest first.
  final List<StockItem> low;
  final int productCount;

  /// Whether there were too many orders to count them all.
  final bool isPartial;

  int unpaid = 0;
  int refunded = 0;

  /// Paid today, and not checked at the door yet.
  int inStore = 0;

  int get weekCents => days.fold(0, (sum, day) => sum + day.cents);
}
