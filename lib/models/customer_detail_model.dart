import '../core/utils/json_helpers.dart';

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
  final double creditSales;
  final double creditRemaining;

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
    required this.creditSales,
    required this.creditRemaining,
  });

  // "json" is the "data" part of the API response
  factory CustomerDetail.fromJson(Map<String, dynamic> json) {
    final Map customer = json['customer'] is Map ? json['customer'] : {};
    final Map booker = json['booker'] is Map ? json['booker'] : {};
    final Map summary = json['summary'] is Map ? json['summary'] : {};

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
      creditSales: jsonDouble(summary['total_credit_sales']),
      creditRemaining: jsonDouble(summary['credit_remaining']),
    );
  }
}