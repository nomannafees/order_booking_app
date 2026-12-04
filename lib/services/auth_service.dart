import '../core/network/api_exception.dart';

class AuthService {
  Future<void> login({
    required String email,
    required String password,
  }) async {
    await Future.delayed(const Duration(seconds: 2)); // fake network delay

    // Fake 422: field error, same shape your real API will return
    if (email.trim() != 'admin@test.com') {
      throw ApiException.fromResponse(422, {
        'message': 'The given data was invalid.',
        'errors': {
          'email': ['The selected email is invalid.'],
        },
      });
    }

    // Fake 401: general error, not tied to a field
    if (password != '123456') {
      throw const ApiException(
        'Incorrect password. Please try again.',
        statusCode: 401,
      );
    }
  }
}