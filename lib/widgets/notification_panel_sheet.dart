import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/notification_model.dart';
import '../providers/notification_provider.dart';
import '../utils/app_colors.dart';
import '../utils/app_fonts.dart';
import '../utils/notification_display.dart';
import '../views/notifications/notifications_view.dart';

class NotificationPanelSheet extends StatefulWidget {
  const NotificationPanelSheet({super.key});

  @override
  State<NotificationPanelSheet> createState() => _NotificationPanelSheetState();
}

class _NotificationPanelSheetState extends State<NotificationPanelSheet> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NotificationProvider>().refreshPanel();
    });
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.72,
      minChildSize: 0.45,
      maxChildSize: 0.92,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 10),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.cardBorder,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 8, 8),
                child: Row(
                  children: [
                    Consumer<NotificationProvider>(
                      builder: (context, provider, _) {
                        return Text(
                          provider.unreadCount > 0
                              ? 'Notifications (${provider.unreadCount})'
                              : 'Notifications',
                          style: AppFonts.sectionHeading,
                        );
                      },
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Consumer<NotificationProvider>(
                  builder: (context, provider, _) {
                    if (provider.isLoading) {
                      return const Center(
                        child: CircularProgressIndicator(color: AppColors.primaryGreen),
                      );
                    }
                    if (provider.notifications.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.notifications_none_outlined,
                              size: 48,
                              color: AppColors.textMuted.withValues(alpha: 0.6),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'No notifications yet',
                              style: AppFonts.welcomeLabel.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextButton(
                              onPressed: () => provider.refreshPanel(),
                              child: const Text('Refresh'),
                            ),
                          ],
                        ),
                      );
                    }
                    return ListView.builder(
                      controller: scrollController,
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                      itemCount: provider.notifications.length,
                      itemBuilder: (context, index) {
                        final item = provider.notifications[index];
                        return _NotificationCard(
                          notification: item,
                          onOpen: () async {
                            if (!item.isRead) {
                              await provider.markAsRead(item.id);
                            }
                          },
                        );
                      },
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                child: SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const NotificationsView(),
                        ),
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primaryGreen,
                      side: const BorderSide(color: AppColors.primaryGreen),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: const Text('Show All'),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _NotificationCard extends StatelessWidget {
  final NotificationModel notification;
  final VoidCallback onOpen;

  const _NotificationCard({
    required this.notification,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final typeColor = NotificationDisplay.typeColor(notification.type);
    final message = NotificationDisplay.formatMessage(notification);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: notification.isRead ? Colors.white : const Color(0xFFF0FDF4),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(NotificationDisplay.typeIcon(notification.type), color: typeColor, size: 22),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: typeColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  NotificationDisplay.typeLabel(notification.type),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: typeColor,
                  ),
                ),
              ),
              const Spacer(),
              if (!notification.isRead)
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: AppColors.primaryGreen,
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          if (notification.title.isNotEmpty &&
              notification.title.toLowerCase() != 'notification')
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                notification.title,
                style: AppFonts.welcomeLabel.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          Text(
            message,
            softWrap: true,
            style: AppFonts.welcomeLabel.copyWith(
              fontSize: 13,
              height: 1.45,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            NotificationDisplay.formatDate(notification.createdAt),
            style: AppFonts.welcomeLabel.copyWith(
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            NotificationDisplay.formatTime(notification.createdAt),
            style: AppFonts.welcomeLabel.copyWith(fontSize: 11, color: AppColors.textMuted),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: onOpen,
              child: Text(
                notification.isRead ? 'Viewed' : 'Mark as read',
                style: AppFonts.badgeText.copyWith(color: AppColors.primaryGreen),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
