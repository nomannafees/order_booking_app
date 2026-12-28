import '../core/constants/api_constants.dart';
import '../core/network/api_client.dart';
import '../core/network/api_exception.dart';
import '../core/storage/token_storage.dart';
import '../core/storage/user_storage.dart';
import 'package:flutter/foundation.dart';

class AuthService {
  final _api = ApiClient();

  Future<void> login({required String email, required String password}) async {
    final body = await _api.post(
      ApiConstants.login,
      body: {'email': email, 'password': password},
      withToken: false,
    );

    // The user object of the login response ("data", or "data.user")
    Map<String, dynamic>? _findUser(Map<String, dynamic> body) {
      final data = body['data'];
      if (data is! Map) return null;

      final user = data['user'];
      return Map<String, dynamic>.from(user is Map ? user : data);
    }

    final token = _findToken(body);
    if (token == null) {
      throw const ApiException('Login worked but no token was returned.');
    }

    // Save Token
    await TokenStorage.save(token);

    // Save Role
    final role = _findRole(body);
    debugPrint('Role from login: $role');
    await TokenStorage.saveRole(role);

    // Save Booker ID
    final bookerID = _findBookerID(body);
    if (bookerID != null) {
      await TokenStorage.saveBookerID(bookerID);
    }
    debugPrint('Role: $role');
    debugPrint('Booker ID: $bookerID');

    // Save Customer ID (customer logins only)
    final customerID = _findCustomerID(body);
    if (role == 'customer') {
      if (customerID == null) {
        await TokenStorage.clear(); // do not stay half logged in
        throw const ApiException('This customer account has no customer id.');
      }
      await TokenStorage.saveCustomerID(customerID);
    }

    // Save the complete user information
    final user = _findUser(body);
    if (user != null) await UserStorage.save(user);

  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    await _api.post(
      ApiConstants.register,
      body: {
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': password, // some backends require this
      },
      withToken: false,
    );
  }

  Future<void> logout() async {
    await TokenStorage.clear();
    await UserStorage.clear();
  }

  // Looks for the token in the most common places of the response
  String? _findToken(Map<String, dynamic> body) {
    final data = body['data'];
    final token =
        body['token'] ??
        body['access_token'] ??
        (data is Map ? (data['token'] ?? data['access_token']) : null);
    return token?.toString();
  }

  String? _findBookerID(Map<String, dynamic> body) {
    final data = body['data'];

    if (data is Map) {
      final id = data['booker_id'];
      return id?.toString();
    }

    return null;
  }

  // Looks for "role_get" in the login response (lowercase, so "Owner" == "owner")
  String _findRole(Map<String, dynamic> body) {
    final data = body['data'];
    final places = <Map>[body];
    if (data is Map) {
      places.add(data);
      if (data['user'] is Map) places.add(data['user'] as Map);
    }
    if (body['user'] is Map) places.add(body['user'] as Map);

    for (final place in places) {
      final role = place['role_get'];
      if (role == null) continue;
      // The role can be a text, or an object that has a name
      final text = role is Map ? (role['name'] ?? '') : role;
      return text.toString().trim().toLowerCase();
    }
    return '';
  }
  // Looks for the customer id in the common places of the response
  String? _findCustomerID(Map<String, dynamic> body) {
    final data = body['data'];
    if (data is! Map) return null;

    final user = data['user'];
    final customer = data['customer'];
    final id = data['customer_id'] ??
        (customer is Map ? customer['id'] : null) ??
        (user is Map ? user['customer_id'] : null);
    return id?.toString();
  }
}
