import 'dart:convert';

class NotificationModel {  final String id;
  final String title;
  final String message;
  final String type;
  final bool isRead;
  final DateTime? createdAt;
  final Map<String, dynamic>? data;

  NotificationModel({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.isRead,
    this.createdAt,
    this.data,
  });

  static Map<String, dynamic>? _parseDataField(dynamic rawData) {
    if (rawData is Map<String, dynamic>) return rawData;
    if (rawData is Map) return rawData.map((k, v) => MapEntry(k.toString(), v));
    if (rawData is String && rawData.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(rawData);
        if (decoded is Map) {
          return decoded.map((k, v) => MapEntry(k.toString(), v));
        }
      } catch (_) {}
    }
    return null;
  }

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    final parsedData = _parseDataField(json['data']);
    DateTime? created;
    final rawCreated = json['created_at']?.toString();
    if (rawCreated != null && rawCreated.isNotEmpty) {
      created = DateTime.tryParse(rawCreated);
    }

    final isReadRaw = json['is_read'];
    final isRead = isReadRaw == true ||
        isReadRaw == 1 ||
        isReadRaw?.toString() == '1' ||
        isReadRaw?.toString().toLowerCase() == 'true';

    return NotificationModel(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? 'Notification',
      message: json['message']?.toString() ?? '',
      type: json['type']?.toString() ?? 'info',
      isRead: isRead,
      createdAt: created,
      data: parsedData,
    );
  }
}
