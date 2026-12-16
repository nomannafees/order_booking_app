import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenStorage {
  TokenStorage._();

  static const _storage = FlutterSecureStorage();
  static const _key = 'auth_token';
  static const _roleKey = 'user_role';

  static Future<void> save(String token) =>
      _storage.write(key: _key, value: token);

  static Future<String?> read() => _storage.read(key: _key);

  static Future<void> saveRole(String role) =>
      _storage.write(key: _roleKey, value: role);

  static Future<String?> readRole() => _storage.read(key: _roleKey);

  // Logout: remove the token and the role
  static Future<void> clear() async {
    await _storage.delete(key: _key);
    await _storage.delete(key: _roleKey);
  }
}