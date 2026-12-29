import '../core/utils/formatters.dart';
import '../core/utils/json_helpers.dart';
import '../core/constants/api_constants.dart';
import '../core/constants/api_constants.dart';

class OrderItem {
  final String name;
  final double quantity;
  final double price;
  final double total;
  final String? imageUrl;

  const OrderItem({
    required this.name,
    required this.quantity,
    required this.price,
    required this.total,
    this.imageUrl,

  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    final product = json['product'];
    final name = firstValue(json, ['product_name', 'name']) ??
        (product is Map ? product['name'] : null);

    final quantity = jsonDouble(firstValue(json, ['quantity', 'qty']));
    final price = jsonDouble(firstValue(json, ['price', 'unit_price', 'sale_price']));
    final lineTotal = firstValue(json, ['total', 'subtotal', 'line_total', 'amount']);
    final image = firstValue(json, ['product_image', 'image', 'image_url']) ??
        (product is Map ? (product['image'] ?? product['image_url']) : null);

    return OrderItem(
      name: jsonText(name),
      quantity: quantity,
      price: price,
      imageUrl: ApiConstants.imageUrl(image),
      // If the API sends no line total, work it out
      total: lineTotal != null ? jsonDouble(lineTotal) : quantity * price,
    );
  }
}

class OrderDetail {
  final String id;
  final String invoiceNo;
  final String date;
  final String customerId;
  final String customerName;
  final String customerPhone;
  final String customerAddress;
  final double total;
  final double paid;
  final double remaining;
  final List<OrderItem> items;
  final String time;
  final String customerCode;
  final String? customerImageUrl;

  const OrderDetail({
    required this.id,
    required this.invoiceNo,
    required this.date,
    required this.customerId,
    required this.customerName,
    required this.customerPhone,
    required this.customerAddress,
    required this.total,
    required this.paid,
    required this.remaining,
    required this.items,
    this.time = '',
    this.customerCode = '',
    this.customerImageUrl,
  });

  factory OrderDetail.fromJson(Map<String, dynamic> json) {
    final customer = json['customer'] is Map ? json['customer'] as Map : const {};
    final rawItems = firstValue(json, ['items', 'sale_items', 'order_items', 'details', 'products']);

    // Keep only "2026-12-12" if the API sends a full date and time
    final rawDate = jsonText(firstValue(json, ['sale_date', 'date', 'created_at']));

    return OrderDetail(
      id: jsonText(json['id']),
      invoiceNo: jsonText(json['invoice_no']),
      date: rawDate.length >= 10 ? rawDate.substring(0, 10) : rawDate,
      customerId: jsonText(json['customer_id']),
      customerName: jsonText(json['customer_name'] ?? customer['name']),
      customerPhone: jsonText(json['customer_phone'] ?? customer['phone']),
      customerAddress: jsonText(json['customer_address'] ?? customer['address']),
      total: jsonDouble(firstValue(json, ['grand_total', 'total'])),
      paid: jsonDouble(firstValue(json, ['pay', 'paid'])),
      remaining: jsonDouble(json['remaining']),
      time: apiTimeText(
        firstValue(json, ['created_at', 'sale_datetime', 'sale_time', 'time']) ?? rawDate,
      ),
      customerCode: jsonText(json['customer_code'] ?? customer['code']),
      customerImageUrl: ApiConstants.imageUrl(
        json['customer_image'] ??
            customer['image'] ??
            customer['profile_picture'] ??
            customer['image_url'] ??
            (customer['user'] is Map ? customer['user']['profile_picture'] : null),
      ),
      items: rawItems is List
          ? rawItems
          .whereType<Map<String, dynamic>>()
          .map(OrderItem.fromJson)
          .toList()
          : [],
    );
  }

  String get customerTitle =>
      customerName.isNotEmpty ? customerName : 'Customer #$customerId';

  String get paymentStatus {
    if (remaining <= 0) return 'Paid';
    if (paid > 0) return 'Partial';
    return 'Unpaid';
  }

  String get dateText => longDateText(date);
  String get dateTimeLabel => time.isEmpty ? dateText : '$dateText • $time';
}