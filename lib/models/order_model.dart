import '../core/cart/cart_controller.dart';
import 'customer_model.dart';

class OrderModel {
  final CustomerModel customer;
  final List<CartItem> items;
  final double total;
  final DateTime createdAt;
  final int itemsCount;

  const OrderModel({
    required this.customer,
    required this.items,
    required this.total,
    required this.createdAt,
    this.itemsCount = 0,
  });

  // The shape we will send to the API later (rename the keys to match it)
  // The exact body the order-booking API expects
  Map<String, dynamic> toApiJson({required String bookerId}) => {
    'customer_id': _asNumber(customer.id),
    'booker_id': _asNumber(bookerId),
    'sale_date': createdAt.toIso8601String().substring(0, 10), // 2026-12-11
    'pay': 0,
    'total_discount': 0,
    'itemsCount': 1,
    'items': items
        .map((item) => {
      'product_id': _asNumber(item.product.id),
      'quantity': item.quantity,
      'price': item.product.price,
      'discount': 0,
      'pack_unit': "packing"
    })
        .toList(),
  };

  // Ids are text inside the app, but the API wants numbers
  static Object _asNumber(String value) => int.tryParse(value) ?? value;
}