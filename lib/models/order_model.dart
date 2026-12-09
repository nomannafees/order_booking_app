import '../core/cart/cart_controller.dart';
import 'customer_model.dart';

class OrderModel {
  final CustomerModel customer;
  final List<CartItem> items;
  final double total;
  final DateTime createdAt;

  const OrderModel({
    required this.customer,
    required this.items,
    required this.total,
    required this.createdAt,
  });

  // The shape we will send to the API later (rename the keys to match it)
  Map<String, dynamic> toJson() => {
    'customer_id': customer.id,
    'total': total,
    'created_at': createdAt.toIso8601String(),
    'items': items
        .map((item) => {
      'product_id': item.product.id,
      'quantity': item.quantity,
      'price': item.product.price,
      'total': item.total,
    })
        .toList(),
  };
}