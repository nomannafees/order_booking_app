import 'package:flutter/foundation.dart';

import '../core/constants/api_constants.dart';
import '../core/network/api_client.dart';
import '../core/network/api_exception.dart';
import '../core/storage/token_storage.dart';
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


  Future<void> placeOrder(OrderModel order, {String? bookerId}) async {
    // First read booker ID from secure storage
    bookerId ??= await TokenStorage.readBookerID();

    if (bookerId == null || bookerId.isEmpty) {
      throw const ApiException('Booker ID not found. Please login again.');
    }

    // Create order body
    final body = order.toApiJson(bookerId: bookerId);

    debugPrint('Booker ID: $bookerId');
    debugPrint('Order body: $body');

    // Send order to API
    await ApiClient().post(ApiConstants.orderBooking, body: body);
  }

  // The orders list, one page at a time.
  // customerId: only the orders of that customer (customer detail page).
  // search: text typed in the search box. date: "2026-12-16" from the calendar.
  // A booker sees only his own orders. The owner sees all the orders.
  Future<OrderPage> getPage(
      int page, {
        String? customerId,
        String search = '',
        String? fromDate,
        String? toDate,
      }) async {
    final role = await TokenStorage.readRole();
    final bookerId = await TokenStorage.readBookerID();

    final query = {
      'page': '$page',

      if (customerId != null && customerId.isNotEmpty)
        'customer_id': customerId,

      if (search.isNotEmpty)
        'search': search,

      // Date range filters
      if (fromDate != null && fromDate.isNotEmpty)
        'from_date': fromDate,

      if (toDate != null && toDate.isNotEmpty)
        'to_date': toDate,

      // Owner sees all orders; booker sees their own orders
      if (role != 'owner' && bookerId != null && bookerId.isNotEmpty)
        'booker_id': bookerId,
    };

    final url = Uri.parse(ApiConstants.orders)
        .replace(queryParameters: query)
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

  // Orders of one customer.
  // TODO: replace the sample list with the real API call when the API is ready
  Future<List<RecentOrder>> getCustomerOrders(String customerId) async {
    await Future.delayed(const Duration(milliseconds: 600)); // fake waiting

    return [
      RecentOrder(
        id: '1', invoiceNo: 'INV-1003', customerId: customerId,
        customerName: '', date: '2026-12-16',
        total: 350, paid: 0, remaining: 350,
      ),
      RecentOrder(
        id: '2', invoiceNo: 'INV-1002', customerId: customerId,
        customerName: '', date: '2026-12-10',
        total: 12500, paid: 5000, remaining: 7500,
      ),
      RecentOrder(
        id: '3', invoiceNo: 'INV-1001', customerId: customerId,
        customerName: '', date: '2026-12-02',
        total: 8400, paid: 8400, remaining: 0,
      ),
    ];
  }
}
