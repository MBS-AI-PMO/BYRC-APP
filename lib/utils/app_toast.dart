import 'package:flutter/material.dart';

import 'app_colors.dart';

enum AppToastType { info, success, error }

/// Styled floating messages — use instead of plain SnackBar alerts.
class AppToast {
  AppToast._();

  static void show(
    BuildContext context, {
    required String message,
    AppToastType type = AppToastType.info,
  }) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;

    messenger.clearSnackBars();

    final (Color bg, IconData icon) = switch (type) {
      AppToastType.success => (const Color(0xFF15803D), Icons.check_circle_outline),
      AppToastType.error => (const Color(0xFFB91C1C), Icons.error_outline_rounded),
      AppToastType.info => (AppColors.primaryGreen, Icons.info_outline_rounded),
    };

    messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: bg,
        elevation: 4,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 20),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        content: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: Colors.white, size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  height: 1.35,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        duration: Duration(seconds: type == AppToastType.error ? 4 : 3),
      ),
    );
  }

  static void success(BuildContext context, String message) =>
      show(context, message: message, type: AppToastType.success);

  static void error(BuildContext context, String message) =>
      show(context, message: message, type: AppToastType.error);

  static void info(BuildContext context, String message) =>
      show(context, message: message, type: AppToastType.info);

  static void fromException(BuildContext context, Object err) {
    var msg = err.toString().replaceFirst('Exception: ', '').trim();
    if (msg.isEmpty) msg = 'Something went wrong. Please try again.';
    AppToast.error(context, msg);
  }
}
