import 'package:flutter/material.dart';

import '../models/notification_model.dart';

class NotificationDisplay {
  NotificationDisplay._();

  static String formatMessage(NotificationModel notification) {
    var text = notification.message.trim();
    if (text.isEmpty) return notification.title;

    text = text
        .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'<[^>]*>'), ' ')
        .replaceAll('&nbsp;', ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

    return text;
  }

  static String typeLabel(String type) {
    final t = type.toLowerCase();
    if (t.contains('alert') || t.contains('rejected') || t.contains('error')) {
      return 'Alert';
    }
    if (t.contains('success') ||
        t.contains('approved') ||
        t.contains('completed') ||
        t.contains('task')) {
      return 'Task Update';
    }
    if (t.contains('system') || t.contains('info')) {
      return 'System';
    }
    return 'Info';
  }

  static IconData typeIcon(String type) {
    final t = type.toLowerCase();
    if (t.contains('alert') || t.contains('rejected') || t.contains('error')) {
      return Icons.warning_amber_rounded;
    }
    if (t.contains('success') ||
        t.contains('approved') ||
        t.contains('completed') ||
        t.contains('task')) {
      return Icons.check_circle_outline;
    }
    if (t.contains('system')) {
      return Icons.settings_outlined;
    }
    return Icons.info_outline;
  }

  static Color typeColor(String type) {
    final t = type.toLowerCase();
    if (t.contains('alert') || t.contains('rejected') || t.contains('error')) {
      return const Color(0xFFDC2626);
    }
    if (t.contains('success') ||
        t.contains('approved') ||
        t.contains('completed') ||
        t.contains('task')) {
      return const Color(0xFF16A34A);
    }
    if (t.contains('system')) {
      return const Color(0xFF4B5563);
    }
    return const Color(0xFF2563EB);
  }

  static String formatDate(DateTime? date) {
    if (date == null) return '';
    final d = date.toLocal();
    final day = d.day.toString().padLeft(2, '0');
    final month = d.month.toString().padLeft(2, '0');
    return '$day/$month/${d.year}';
  }

  static String formatTime(DateTime? date) {
    if (date == null) return '';
    final d = date.toLocal();
    final hour = d.hour % 12 == 0 ? 12 : d.hour % 12;
    final minute = d.minute.toString().padLeft(2, '0');
    final period = d.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $period';
  }
}
