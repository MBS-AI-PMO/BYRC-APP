import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/notification_model.dart';
import '../../providers/notification_provider.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_fonts.dart';
import '../../utils/notification_display.dart';

class NotificationsView extends StatefulWidget {
  const NotificationsView({super.key});

  @override
  State<NotificationsView> createState() => _NotificationsViewState();
}

class _NotificationsViewState extends State<NotificationsView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NotificationProvider>().loadNotifications(perPage: 50);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundGrey,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Notifications', style: AppFonts.appBarTitle),
        actions: [
          TextButton(
            onPressed: () => context.read<NotificationProvider>().markAllAsRead(),
            child: Text(
              'Read all',
              style: AppFonts.badgeText.copyWith(color: AppColors.primaryGreen),
            ),
          ),
        ],
      ),
      body: Consumer<NotificationProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primaryGreen),
            );
          }
          if (provider.notifications.isEmpty) {
            return Center(
              child: Text(
                'No notifications',
                style: AppFonts.welcomeLabel.copyWith(color: AppColors.textSecondary),
              ),
            );
          }
          return RefreshIndicator(
            color: AppColors.primaryGreen,
            onRefresh: () => provider.loadNotifications(perPage: 50),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: provider.notifications.length,
              itemBuilder: (context, index) {
                final item = provider.notifications[index];
                return _FullNotificationTile(notification: item);
              },
            ),
          );
        },
      ),
    );
  }
}

class _FullNotificationTile extends StatelessWidget {
  final NotificationModel notification;

  const _FullNotificationTile({required this.notification});

  @override
  Widget build(BuildContext context) {
    final typeColor = NotificationDisplay.typeColor(notification.type);
    final message = NotificationDisplay.formatMessage(notification);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(NotificationDisplay.typeIcon(notification.type), color: typeColor),
              const SizedBox(width: 8),
              Text(
                NotificationDisplay.typeLabel(notification.type),
                style: TextStyle(color: typeColor, fontWeight: FontWeight.w600, fontSize: 12),
              ),
              const Spacer(),
              if (!notification.isRead)
                TextButton(
                  onPressed: () =>
                      context.read<NotificationProvider>().markAsRead(notification.id),
                  child: const Text('Mark read'),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            notification.title,
            style: AppFonts.sectionHeading.copyWith(fontSize: 15),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            softWrap: true,
            style: AppFonts.welcomeLabel.copyWith(
              fontSize: 13,
              height: 1.5,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${NotificationDisplay.formatDate(notification.createdAt)} · ${NotificationDisplay.formatTime(notification.createdAt)}',
            style: AppFonts.welcomeLabel.copyWith(fontSize: 11, color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}
