class CustomerModel {
  final String id;
  final String code;
  final String name;
  final String phone;
  final String area;
  final String address;
  final String openingBalance;

  const CustomerModel({
    required this.id,
    required this.code,
    required this.name,
    required this.phone,
    required this.area,
    required this.address,
    required this.openingBalance,
  });
// Balance as a number, used by the "With balance" filter
  double get balance => double.tryParse(openingBalance) ?? 0;
  factory CustomerModel.fromJson(Map<String, dynamic> json) {
    // "area" can be null, a text, or an object with a name
    final area = json['area'];
    final areaName = area is Map
        ? (area['name']?.toString() ?? '')
        : (area?.toString() ?? '');

    return CustomerModel(
      id: json['id']?.toString() ?? '',
      code: json['code']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      area: areaName,
      address: json['address']?.toString() ?? '',
      openingBalance: (double.tryParse(
        json['opening_balance']?.toString() ?? '0',
      ) ?? 0).toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), ''),
    );
  }
}