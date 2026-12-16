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
  // Future<void> placeOrderOLD(OrderModel order, {String? bookerId}) async {
  //
  //   if (bookerId == null) {
  //     final user = await ProfileService().getProfile();
  //     bookerId = user.bookerId;
  //   }
  //   if (bookerId.isEmpty) {
  //     throw const ApiException('Could not find your booker id. Please log in again.');
  //   }
  //
  //   final body = order.toApiJson(bookerId: bookerId);
  //   debugPrint('Order body: $body');
  //
  //   await ApiClient().post(ApiConstants.orderBooking, body: body);
  // }

  Future<void> placeOrder(OrderModel order, {String? bookerId}) async {

    // First read booker ID from secure storage
    bookerId ??= await TokenStorage.readBookerID();

    if (bookerId == null || bookerId.isEmpty) {
      throw const ApiException(
        'Booker ID not found. Please login again.',
      );
    }

    // Create order body
    final body = order.toApiJson(bookerId: bookerId);

    debugPrint('Booker ID: $bookerId');
    debugPrint('Order body: $body');

    // Send order to API
    await ApiClient().post(
      ApiConstants.orderBooking,
      body: body,
    );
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