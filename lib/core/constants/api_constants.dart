class ApiConstants {
  ApiConstants._();

  static const String baseUrl = 'https://sms-sas.hexalogicx.com/api';

  // Address images are served from (no /api at the end)
  static const String siteUrl = 'https://sms-sas.hexalogicx.com';

  // Turns an image path from the API into a full URL
  static String? imageUrl(dynamic path) {
    final value = path?.toString();
    if (value == null || value.isEmpty) return null;
    if (value.startsWith('http')) return value; // already a full URL

    var clean = value.startsWith('/') ? value.substring(1) : value;

    // Files are served from /storage. Some paths already include it
    if (!clean.startsWith('storage/')) clean = 'storage/$clean';

    return '$siteUrl/$clean';
  }

  static const String login = '$baseUrl/auth/login';
  static const String register = '$baseUrl/auth/register';
  static const String updateProfilePicture  = '$baseUrl/auth/update-profile-picture';
  static const String user  = '$baseUrl/auth/user';
  static const String category  = '$baseUrl/categories';
  static const String customers  = '$baseUrl/customers';
  static const String products  = '$baseUrl/products';
  static const String orderBooking = '$baseUrl/order-booking';
  static const String dashboard = '$baseUrl/dashboard';
  static String categoryProducts(String categoryId) =>
      '$baseUrl/category/$categoryId/products';
  static const String orders = '$baseUrl/orders';
  static const String bookers = '$baseUrl/bookers';
  // Customer detail. The booker id is added only when we have one.
  static String customerDetail(String customerId, {String? bookerId}) {
    final url = '$baseUrl/customers/$customerId/detail';
    if (bookerId == null || bookerId.isEmpty) return url;
    return '$url?booker_id=$bookerId';
  }
  // Debit / credit transactions of one customer.
  // If your API uses other names, change page / per_page / date / type here only.
  static String customerTransactions(
      String customerId, {
        String? bookerId,
        int page = 1,
        int perPage = 15,
        String? fromDate,
        String? toDate,
        String? type,
      }) {
      final query = <String, String>{
        'page': page.toString(),
        'per_page': perPage.toString(),
      };

      if (bookerId != null && bookerId.isNotEmpty) {
        query['booker_id'] = bookerId;
      }

      if (fromDate != null) {
        query['from_date'] = fromDate;
      }

      if (toDate != null) {
        query['to_date'] = toDate;
      }

      if (type != null) {
        query['type'] = type;
      }
      return Uri.parse('$baseUrl/customers/$customerId/transactions')
        .replace(queryParameters: query.isEmpty ? null : query)
        .toString();
  }
  static const String receivePayment = '$baseUrl/receive-payment';
}