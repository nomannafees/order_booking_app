import 'package:flutter/foundation.dart';
import '../core/constants/api_constants.dart';
import '../core/network/api_client.dart';
import '../core/network/api_exception.dart';
import '../models/order_model.dart';
import 'profile_service.dart';

class OrderService {
  // Sends one order to the backend. Throws an ApiException if it fails.
  Future<void> placeOrder(OrderModel order) async {
    // The logged-in user is the booker
    final user = await ProfileService().getProfile();
    if (user.id.isEmpty) {
      throw const ApiException('Could not find your booker id. Please log in again.');
    }

    final body = order.toApiJson(bookerId: user.id);
    debugPrint('Order body: $body'); // check this in the debug console

    await ApiClient().post(ApiConstants.orderBooking, body: body);
  }
}