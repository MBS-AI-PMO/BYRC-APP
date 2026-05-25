import 'package:flutter/material.dart';
import '../utils/app_colors.dart';
import '../utils/app_fonts.dart';
import '../utils/logout_helper.dart';
import 'notification_bell_button.dart';

class CustomGradientAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final bool showNotifications;
  final bool showAccountMenu;

  const CustomGradientAppBar({
    super.key,
    required this.title,
    this.showNotifications = true,
    this.showAccountMenu = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: AppColors.primaryGradient,
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
      ),
      child: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: showAccountMenu
            ? IconButton(
                icon: const Icon(Icons.menu, color: Colors.white),
                onPressed: () => LogoutHelper.showAccountMenu(context),
              )
            : const SizedBox(width: 8),
        title: Text(
          title,
          style: AppFonts.homeAppBarTitle,
        ),
        centerTitle: true,
        actions: [
          if (showNotifications)
            const Padding(
              padding: EdgeInsets.only(right: 8),
              child: NotificationBellButton(
                iconColor: Colors.white,
                backgroundColor: Color(0x33FFFFFF),
                borderColor: Color(0x55FFFFFF),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(70);
}
