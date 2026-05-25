import '../../core/network/api_client.dart';
import '../../core/network/api_endpoints.dart';

class NotificationApiService {
  NotificationApiService({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<Map<String, dynamic>> getNotifications({int perPage = 20}) async {
    final data = await _client.get(
      '${ApiEndpoints.notifications}?per_page=$perPage',
      withAuth: true,
    );
    return _asMap(data);
  }

  Future<Map<String, dynamic>> getUnreadCount() async {
    final data = await _client.get(ApiEndpoints.unreadNotificationCount, withAuth: true);
    return _asMap(data);
  }

  Future<Map<String, dynamic>> markAsRead(String id) async {
    final data = await _client.post(ApiEndpoints.markNotificationRead(id), withAuth: true);
    return _asMap(data);
  }

  Future<Map<String, dynamic>> markAllAsRead() async {
    final data = await _client.post(ApiEndpoints.markAllNotificationsRead, withAuth: true);
    return _asMap(data);
  }

  Future<Map<String, dynamic>> deleteNotification(String id) async {
    final data = await _client.delete(ApiEndpoints.deleteNotification(id), withAuth: true);
    return _asMap(data);
  }

  Map<String, dynamic> _asMap(dynamic data) => (data as Map).cast<String, dynamic>();
}
