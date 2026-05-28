import '../../../core/models/api_response.dart';
import '../../../core/network/dio_client.dart';
import '../models/notification_item.dart';

/// GET /toga/notifications
/// PATCH /toga/notifications/{id}/read
class NotificationService {
  final _dio = DioClient.instance;

  Future<ApiResponse<List<NotificationItem>>> getNotifications() async {
    try {
      final resp = await _dio.get('/toga/notifications');
      final list = (resp.data as List<dynamic>)
          .map((e) => NotificationItem.fromJson(e as Map<String, dynamic>))
          .toList();
      return ApiResponse.ok(list);
    } catch (e) {
      return ApiResponse.err('Failed to load notifications.');
    }
  }

  /// PATCH /toga/notifications/{id}/read
  /// Returns updated notification
  Future<ApiResponse<NotificationItem>> markAsRead(NotificationItem notification) async {
    try {
      // Simulate API call
      await Future.delayed(const Duration(milliseconds: 300));
      // In production: await _dio.patch('/toga/notifications/${notification.id}/read');
      return ApiResponse.ok(notification.copyWith(isRead: true));
    } catch (e) {
      return ApiResponse.err('Failed to mark notification as read.');
    }
  }
}
