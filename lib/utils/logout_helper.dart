import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/notification_provider.dart';
import '../providers/profile_provider.dart';
import '../utils/app_colors.dart';
import '../utils/app_fonts.dart';
import '../views/auth/sign_in_view.dart';

/// Logout flow aligned with website (`Navbar.jsx` / `Setting.jsx`): clear session → sign in.
class LogoutHelper {
  LogoutHelper._();

  static Future<void> confirmAndLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Logout', style: AppFonts.sectionHeading),
        content: Text(
          'Are you sure you want to logout?',
          style: AppFonts.detailLabel.copyWith(color: AppColors.textPrimary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;
    await performLogout(context);
  }

  static Future<void> performLogout(BuildContext context) async {
    await context.read<AuthProvider>().logout();
    if (!context.mounted) return;

    context.read<ProfileProvider>().reset();
    context.read<NotificationProvider>().reset();

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const SignInView()),
      (_) => false,
    );
  }

  static void showAccountMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      useRootNavigator: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: AppColors.cardBorder,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.red.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.logout_rounded, color: Colors.red),
                  ),
                  title: Text(
                    'Logout',
                    style: AppFonts.sectionHeading.copyWith(
                      fontSize: 15,
                      color: Colors.red,
                    ),
                  ),
                  subtitle: Text(
                    'Sign out of your account',
                    style: AppFonts.detailLabel.copyWith(fontSize: 12),
                  ),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    confirmAndLogout(context);
                  },
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        );
      },
    );
  }
}
