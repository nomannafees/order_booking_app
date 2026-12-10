class DashboardData {
  final double todaySales;
  final double salesChange; // percent compared with yesterday
  final int todayOrders;
  final int customers;
  final int categories;
  final List<double> weeklySales; // Monday to Sunday

  const DashboardData({
    required this.todaySales,
    required this.salesChange,
    required this.todayOrders,
    required this.customers,
    required this.categories,
    required this.weeklySales,
  });

  double get averageOrder => todayOrders == 0 ? 0 : todaySales / todayOrders;

  double get weekTotal =>
      weeklySales.fold<double>(0, (sum, value) => sum + value);

  // Used when the API sends the dashboard (rename the keys to match your API)
  factory DashboardData.fromJson(Map<String, dynamic> json) {
    double toDouble(dynamic value) => double.tryParse('$value') ?? 0;

    return DashboardData(
      todaySales: toDouble(json['today_sales']),
      salesChange: toDouble(json['sales_change']),
      todayOrders: int.tryParse('${json['today_orders']}') ?? 0,
      customers: int.tryParse('${json['customers']}') ?? 0,
      categories: int.tryParse('${json['categories']}') ?? 0,
      weeklySales: ((json['weekly_sales'] as List?) ?? []).map(toDouble).toList(),
    );
  }
}