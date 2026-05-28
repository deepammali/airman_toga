import '../../../core/models/api_response.dart';
import '../../../core/network/dio_client.dart';
import '../models/dashboard_data.dart';

/// GET /toga/cadet/dashboard
class DashboardService {
  final _dio = DioClient.instance;

  Future<ApiResponse<DashboardData>> getDashboard() async {
    try {
      final resp = await _dio.get('/toga/cadet/dashboard');
      final dashboard = DashboardData.fromJson(resp.data as Map<String, dynamic>);
      return ApiResponse.ok(dashboard);
    } catch (e) {
      return ApiResponse.err('Failed to load dashboard. Please try again.');
    }
  }
}
