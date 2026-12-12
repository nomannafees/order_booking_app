import '../core/constants/api_constants.dart';
import '../core/network/api_client.dart';
import '../core/network/api_exception.dart';
import '../models/dashboard_model.dart';

class DashboardService {
  Future<DashboardData> getDashboard() async {
    final body = await ApiClient().get(ApiConstants.dashboard);

    final data = body['data'];
    if (data is! Map<String, dynamic>) {
      throw const ApiException('The dashboard response was not understood.');
    }
    return DashboardData.fromJson(data);
  }
}