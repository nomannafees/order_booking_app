import 'package:flutter/foundation.dart';
import '../../models/order_model.dart';

class OrderController extends ChangeNotifier {
  final List<OrderModel> _orders = [];

  List<OrderModel> get orders => List.unmodifiable(_orders);

  // All orders of one customer
  List<OrderModel> forCustomer(String customerId) =>
      _orders.where((order) => order.customer.id == customerId).toList();

  void add(OrderModel order) {
    _orders.add(order);
    notifyListeners();
  }
}

// All orders saved in the app (in memory for now)
final orderController = OrderController();