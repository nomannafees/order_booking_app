import '../core/constants/api_constants.dart';
import '../core/network/api_client.dart';
import '../core/network/api_exception.dart';
import '../core/storage/token_storage.dart';

class AuthService {
  final _api = ApiClient();

  Future<void> login({
    required String email,
    required String password,
  }) async {
    final body = await _api.post(
      ApiConstants.login,
      body: {'email': email, 'password': password},
      withToken: false,
    );

    final token = _findToken(body);
    if (token == null) {
      throw const ApiException('Login worked but no token was returned.');
    }

    await TokenStorage.save(token); // saved for the next app opens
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

  Future<void> logout() => TokenStorage.clear();

  // Looks for the token in the most common places of the response
  String? _findToken(Map<String, dynamic> body) {
    final data = body['data'];
    final token = body['token'] ??
        body['access_token'] ??
        (data is Map ? (data['token'] ?? data['access_token']) : null);
    return token?.toString();
  }
}