import '../core/utils/formatters.dart';
import '../core/utils/json_helpers.dart';

double _toDouble(dynamic value) => double.tryParse('$value') ?? 0;
int _toInt(dynamic value) => int.tryParse('$value') ?? 0;

class RecentOrder {
  final String id;
  final String invoiceNo;
  final String customerId;
  final String customerName; // empty when the API does not send it
  final String date; // "2026-12-12"
  final double total;
  final double paid;
  final double remaining;
  final int itemsCount;
  final String time;

  const RecentOrder({
    required this.id,
    required this.invoiceNo,
    required this.customerId,
    required this.customerName,
    required this.date,
    required this.total,
    required this.paid,
    required this.remaining,
    this.itemsCount = 0,
    this.time = '',
  });

  factory RecentOrder.fromJson(Map<String, dynamic> json) {
    // The name can be "customer_name" or inside a "customer" object
    final customer = json['customer'];
    final name = json['customer_name'] ?? (customer is Map ? customer['name'] : null);

    return RecentOrder(
      id: json['id']?.toString() ?? '',
      invoiceNo: json['invoice_no']?.toString() ?? '',
      customerId: json['customer_id']?.toString() ?? '',
      customerName: name?.toString() ?? '',
      date: json['sale_date']?.toString() ?? '',
      time: apiTimeText(firstValue(json, ['created_at'])),
      total: _toDouble(json['grand_total']),
      paid: _toDouble(json['pay']),
      remaining: _toDouble(json['remaining']),
      itemsCount: _toInt(json['total_items']),
    );
  }

  // The name if we have it, otherwise the customer number
  String get customerTitle =>
      customerName.isNotEmpty ? customerName : 'Customer #$customerId';

  // Paid, Partial or Unpaid, worked out from the amounts
  String get paymentStatus {
    if (remaining <= 0) return 'Paid';
    if (paid > 0) return 'Partial';
    return 'Unpaid';
  }
}

class TopProduct {
  final String name;
  final double soldQty;
  final double totalAmount;

  const TopProduct({
    required this.name,
    required this.soldQty,
    required this.totalAmount,
  });

  factory TopProduct.fromJson(Map<String, dynamic> json) {
    return TopProduct(
      name: json['name']?.toString() ?? '',
      soldQty: _toDouble(json['sold_qty']),
      totalAmount: _toDouble(json['total_amount']),
    );
  }
}

class DailySales {
  final String date; // "2026-12-12"
  final int orders;
  final double sales;

  const DailySales({
    required this.date,
    required this.orders,
    required this.sales,
  });

  factory DailySales.fromJson(Map<String, dynamic> json) {
    return DailySales(
      date: json['date']?.toString() ?? '',
      orders: _toInt(json['total_orders']),
      sales: _toDouble(json['total_sales']),
    );
  }
}

class MonthlySales {
  final String month; // "2026-03"
  final int orders;
  final double sales;

  const MonthlySales({
    required this.month,
    required this.orders,
    required this.sales,
  });

  factory MonthlySales.fromJson(Map<String, dynamic> json) {
    return MonthlySales(
      month: json['month']?.toString() ?? '',
      orders: _toInt(json['total_orders']),
      sales: _toDouble(json['total_sales']),
    );
  }
}

// One bar of the sales chart
class ChartPoint {
  final String label; // text under the bar
  final double value;
  final bool isCurrent; // today, or the current month

  const ChartPoint({
    required this.label,
    required this.value,
    required this.isCurrent,
  });
}

class DashboardData {
  final String month; // "2026-12"
  final int totalOrders;
  final double totalSales;
  final int totalCustomers;
  final List<RecentOrder> recentOrders;
  final List<TopProduct> topProducts;
  final List<DailySales> dailyReport;
  final List<MonthlySales> monthlyReport; // empty until the API sends it

  const DashboardData({
    required this.month,
    required this.totalOrders,
    required this.totalSales,
    required this.totalCustomers,
    required this.recentOrders,
    required this.topProducts,
    required this.dailyReport,
    this.monthlyReport = const [],
  });

  factory DashboardData.fromJson(Map<String, dynamic> json) {
    final summary = json['summary'] is Map ? json['summary'] as Map : const {};

    // Turns a JSON list into a list of objects
    List<T> parse<T>(dynamic list, T Function(Map<String, dynamic>) build) {
      if (list is! List) return [];
      return list.whereType<Map<String, dynamic>>().map(build).toList();
    }

    return DashboardData(
      month: json['month']?.toString() ?? '',
      totalOrders: _toInt(summary['total_booked_orders']),
      totalSales: _toDouble(summary['total_sales']),
      totalCustomers: _toInt(summary['total_customers']),
      recentOrders: parse(json['recent_orders'], RecentOrder.fromJson),
      topProducts: parse(json['top_selling_products'], TopProduct.fromJson),
      dailyReport: parse(json['daily_report'], DailySales.fromJson),
      monthlyReport: parse(json['monthly_report'], MonthlySales.fromJson),
    );
  }

  String get monthLabel => monthYearText(month);

  double get averageOrder => totalOrders == 0 ? 0 : totalSales / totalOrders;

  // Today's row in the daily report (null if today is not in this report)
  DailySales? get today {
    final key = dateKey(DateTime.now());
    for (final day in dailyReport) {
      if (day.date == key) return day;
    }
    return null;
  }

  // Sales of this week, Monday to Sunday (0 for days not in the report)
  List<double> get thisWeekSales {
    final now = DateTime.now();
    final monday = DateTime(now.year, now.month, now.day - (now.weekday - 1));

    return List.generate(7, (i) {
      final key = dateKey(DateTime(monday.year, monday.month, monday.day + i));
      for (final day in dailyReport) {
        if (day.date == key) return day.sales;
      }
      return 0.0;
    });
  }

  double get thisWeekTotal =>
      thisWeekSales.fold<double>(0, (sum, value) => sum + value);

  // ---------------- Bars for the sales chart ----------------

  // This week: Monday to Sunday
  List<ChartPoint> get weekPoints {
    final now = DateTime.now();
    final todayKey = dateKey(now);
    final monday = DateTime(now.year, now.month, now.day - (now.weekday - 1));

    return List.generate(7, (i) {
      final key = dateKey(DateTime(monday.year, monday.month, monday.day + i));

      var sales = 0.0;
      for (final day in dailyReport) {
        if (day.date == key) sales = day.sales;
      }
      return ChartPoint(
        label: weekdayLabels[i],
        value: sales,
        isCurrent: key == todayKey,
      );
    });
  }

  // This month: every day of the report
  List<ChartPoint> get monthPoints {
    final todayKey = dateKey(DateTime.now());

    return dailyReport.map((day) {
      final dayNumber = int.tryParse(day.date.split('-').last);
      return ChartPoint(
        label: '${dayNumber ?? ''}',
        value: day.sales,
        isCurrent: day.date == todayKey,
      );
    }).toList();
  }

  // This year: from the monthly report (empty until the API sends it)
  List<ChartPoint> get yearPoints {
    final thisMonth = dateKey(DateTime.now()).substring(0, 7); // "2026-12"

    return monthlyReport.map((m) {
      return ChartPoint(
        label: shortMonthLabel(m.month),
        value: m.sales,
        isCurrent: m.month == thisMonth,
      );
    }).toList();
  }
}