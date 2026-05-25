import 'package:flutter/foundation.dart';

import '../data/services/notification_api_service.dart';
import '../models/notification_model.dart';

class NotificationProvider extends ChangeNotifier {
  NotificationProvider({NotificationApiService? notificationApiService})
      : _notificationApiService = notificationApiService ?? NotificationApiService();

  final NotificationApiService _notificationApiService;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  List<NotificationModel> _notifications = [];
  List<NotificationModel> get notifications => _notifications;

  int _unreadCount = 0;
  int get unreadCount => _unreadCount;

  Future<void> loadNotifications({int perPage = 5}) async {
    _isLoading = true;
    notifyListeners();
    try {
      final response =
          await _notificationApiService.getNotifications(perPage: perPage);
      _notifications = _parseNotificationsList(response);
      final count = response['unread_count'];
      if (count is int) {
        _unreadCount = count;
      } else {
        _unreadCount = int.tryParse('$count') ?? _unreadCount;
      }
    } catch (_) {
      _notifications = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadUnreadCount() async {
    try {
      final response = await _notificationApiService.getUnreadCount();
      final count = response['unread_count'] ?? response['data'];
      if (count is int) {
        _unreadCount = count;
      } else {
        _unreadCount = int.tryParse('$count') ?? 0;
      }
      notifyListeners();
    } catch (_) {}
  }

  Future<void> markAsRead(String id) async {
    if (id.isEmpty) return;
    try {
      await _notificationApiService.markAsRead(id);
      _notifications = _notifications.map((n) {
        if (n.id == id) {
          return NotificationModel(
            id: n.id,
            title: n.title,
            message: n.message,
            type: n.type,
            isRead: true,
            createdAt: n.createdAt,
            data: n.data,
          );
        }
        return n;
      }).toList();
      if (_unreadCount > 0) _unreadCount--;
      notifyListeners();
    } catch (_) {}
  }

  Future<void> markAllAsRead() async {
    try {
      await _notificationApiService.markAllAsRead();
      _notifications = _notifications
          .map(
            (n) => NotificationModel(
              id: n.id,
              title: n.title,
              message: n.message,
              type: n.type,
              isRead: true,
              createdAt: n.createdAt,
              data: n.data,
            ),
          )
          .toList();
      _unreadCount = 0;
      notifyListeners();
    } catch (_) {}
  }

  Future<void> refreshPanel() async {
    await Future.wait([
      loadNotifications(perPage: 5),
      loadUnreadCount(),
    ]);
  }

  List<NotificationModel> _parseNotificationsList(Map<String, dynamic> response) {
    dynamic raw = response['notifications'];
    final data = response['data'];
    if (raw is! List && data is Map) {
      raw = data['notifications'] ?? data['data'];
    }
    if (raw is! List && data is List) {
      raw = data;
    }
    if (raw is! List) return [];
    return raw
        .whereType<Map>()
        .map((e) => NotificationModel.fromJson(Map<String, dynamic>.from(e)))
        .where((n) => n.id.isNotEmpty)
        .toList();
  }

  void reset() {
    _notifications = [];
    _unreadCount = 0;
    _isLoading = false;
    notifyListeners();
  }
}