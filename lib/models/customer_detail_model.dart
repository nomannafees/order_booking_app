import '../core/utils/json_helpers.dart';
import '../core/constants/api_constants.dart';

class CustomerDetail {
  final String id;
  final String name;
  final String code;
  final String address;
  final String bookerName;

  final double openingBalance;
  final double paymentsReceived;
  final double totalSales;
  final double totalRemaining;
  final double totalBalance;
  final String area;
  final String phone;
  final String? imageUrl;

  const CustomerDetail({
    required this.id,
    required this.name,
    required this.code,
    required this.address,
    required this.bookerName,
    required this.openingBalance,
    required this.paymentsReceived,
    required this.totalSales,
    required this.totalRemaining,
    required this.totalBalance,
    this.area = '',
    this.phone = '',
    this.imageUrl,
  });

  // "json" is the "data" part of the API response
  factory CustomerDetail.fromJson(Map<String, dynamic> json) {
    final Map customer = json['customer'] is Map ? json['customer'] : {};
    final Map booker = json['booker'] is Map ? json['booker'] : {};
    final Map summary = json['summary'] is Map ? json['summary'] : {};
    final areaValue = customer['area'];
    return CustomerDetail(
      id: jsonText(customer['id']),
      name: jsonText(customer['name']),
      code: jsonText(customer['code']),
      address: jsonText(customer['address']),
      bookerName: jsonText(booker['name']),
      openingBalance: jsonDouble(summary['opening_balance']),
      paymentsReceived: jsonDouble(summary['total_payments_received']),
      totalSales: jsonDouble(summary['total_sales']),
      totalRemaining: jsonDouble(summary['total_remaining']),
      totalBalance: jsonDouble(summary['total_balance']),
      area: jsonText(areaValue is Map ? areaValue['name'] : areaValue),
      phone: jsonText(customer['phone']),
      imageUrl: ApiConstants.imageUrl(
        customer['image'] ?? customer['profile_picture'] ?? customer['image_url'],
      ),
    );
  }
}