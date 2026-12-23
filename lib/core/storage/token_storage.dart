import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenStorage {
  TokenStorage._();

  static const _storage = FlutterSecureStorage();
  static const _key = 'auth_token';
  static const _roleKey = 'user_role';
  static const _bookerKey = 'booker_id';
  static const _customerKey = 'customer_id';
  // Token
  static Future<void> save(String token) => _storage.write(key: _key, value: token);
  static Future<String?> read() => _storage.read(key: _key);

  // Role
  static Future<void> saveRole(String role) => _storage.write(key: _roleKey, value: role);
  static Future<String?> readRole() => _storage.read(key: _roleKey);

  // Booker ID
  static Future<void> saveBookerID(String id) => _storage.write(key: _bookerKey, value: id);
  static Future<String?> readBookerID() => _storage.read(key: _bookerKey);

  // Customer ID (only for customer logins)
  static Future<void> saveCustomerID(String id) => _storage.write(key: _customerKey, value: id);
  static Future<String?> readCustomerID() => _storage.read(key: _customerKey);

  // Logout: remove the token and the role
  static Future<void> clear() async {
    await _storage.delete(key: _key);
    await _storage.delete(key: _roleKey);
    await _storage.delete(key: _bookerKey);
    await _storage.delete(key: _customerKey);
  }
}