import 'package:flutter/foundation.dart';
import '../core/constants/api_constants.dart';
import '../core/network/api_client.dart';
import '../core/network/api_exception.dart';
import '../models/dashboard_model.dart';
import '../models/order_detail_model.dart';
import '../models/order_model.dart';
import 'profile_service.dart';

class OrderPage {
  final List<RecentOrder> orders;
  final bool hasMore;

  const OrderPage({required this.orders, required this.hasMore});
}

class OrderService {
  // Sends one order to the backend. Throws an ApiException if it fails.
  // Sends one order to the backend. Throws an ApiException if it fails.
  // The owner passes the booker he selected. A booker passes nothing,
  // because the logged-in booker is the booker of the order.
  Future<void> placeOrder(OrderModel order, {String? bookerId}) async {
    if (bookerId == null) {
      final user = await ProfileService().getProfile();
      bookerId = user.id;
    }
    if (bookerId.isEmpty) {
      throw const ApiException('Could not find your booker id. Please log in again.');
    }

    final body = order.toApiJson(bookerId: bookerId);
    debugPrint('Order body: $body'); // check this in the debug console

    await ApiClient().post(ApiConstants.orderBooking, body: body);
  }

  // The orders list, one page at a time
  Future<OrderPage> getPage(int page) async {
    final url = Uri.parse(ApiConstants.orders)
        .replace(queryParameters: {'page': '$page'})
        .toString();

    final body = await ApiClient().get(url);

    final orders = listFromResponse(body)
        .map((item) => RecentOrder.fromJson(item as Map<String, dynamic>))
        .toList();

    return OrderPage(
      orders: orders,
      hasMore: hasMorePages(body, page, orders.length),
    );
  }

  // One order with its items
  Future<OrderDetail> getDetail(String id) async {
    final body = await ApiClient().get('${ApiConstants.orders}/$id');

    // The order can be in body["data"], in body["data"]["order"], or be the body
    dynamic order = body['data'] ?? body;
    if (order is Map && order['order'] is Map) order = order['order'];

    if (order is! Map<String, dynamic>) {
      throw const ApiException('The order response was not understood.');
    }
    return OrderDetail.fromJson(order);
  }
}