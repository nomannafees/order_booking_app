class ApiException implements Exception {
  final String message;
  final int? statusCode;

  /// Field-level errors, e.g. {'email': 'The selected email is invalid.'}
  final Map<String, String> fieldErrors;

  const ApiException(
      this.message, {
        this.statusCode,
        this.fieldErrors = const {},
      });

  factory ApiException.fromResponse(int statusCode, Map<String, dynamic> body) {
    final fieldErrors = <String, String>{};
    final errors = body['errors'];

    if (errors is Map) {
      errors.forEach((key, value) {
        if (value is List && value.isNotEmpty) {
          fieldErrors[key.toString()] = value.first.toString();
        } else if (value is String) {
          fieldErrors[key.toString()] = value;
        }
      });
    }

    return ApiException(
      body['message']?.toString() ?? 'Something went wrong. Please try again.',
      statusCode: statusCode,
      fieldErrors: fieldErrors,
    );
  }

  @override
  String toString() => message;
}