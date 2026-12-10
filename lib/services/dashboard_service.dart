import '../models/dashboard_model.dart';

class DashboardService {
  // SAMPLE DATA. Replace with the real API call when it is ready, for example:
  // final body = await ApiClient().get(ApiConstants.dashboard);
  // return DashboardData.fromJson(body['data']);
  Future<DashboardData> getDashboard() async {
    await Future.delayed(const Duration(milliseconds: 800));

    return const DashboardData(
      todaySales: 48250,
      salesChange: 12.5,
      todayOrders: 14,
      customers: 126,
      categories: 18,
      weeklySales: [32000, 41000, 28500, 52000, 47000, 61000, 48250],
    );
  }
}