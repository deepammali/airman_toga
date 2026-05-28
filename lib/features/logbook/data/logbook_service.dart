import '../../../core/models/api_response.dart';
import '../../../core/network/dio_client.dart';
import '../models/logbook_entry.dart';

/// GET /toga/logbook/summary
class LogbookService {
  final _dio = DioClient.instance;

  Future<ApiResponse<LogbookSummary>> getSummary() async {
    try {
      final resp = await _dio.get('/toga/logbook/summary');
      final summary = LogbookSummary.fromJson(resp.data as Map<String, dynamic>);
      return ApiResponse.ok(summary);
    } catch (e) {
      return ApiResponse.err('Failed to load logbook. Please try again.');
    }
  }
}
