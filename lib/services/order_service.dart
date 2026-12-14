import 'package:order_booking_app/models/order_model.dart';

import '../core/constants/api_constants.dart';
import '../core/network/api_client.dart';
import '../core/network/api_exception.dart';
import '../models/dashboard_model.dart';
import '../models/order_detail_model.dart';

class OrderPage {
  final List<RecentOrder> orders;
  final bool hasMore;

  const OrderPage({required this.orders, required this.hasMore});
}

class OrderService {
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

  Future<void> placeOrder(OrderModel order) async {}
}