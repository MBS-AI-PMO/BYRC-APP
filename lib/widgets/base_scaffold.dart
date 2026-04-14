import 'package:flutter/material.dart';
import '../utils/app_colors.dart';
import 'custom_bottom_nav.dart';

class BaseScaffold extends StatelessWidget {
  final Widget body;
  final PreferredSizeWidget? appBar;
  final Color backgroundColor;
  final int currentIndex;

  const BaseScaffold({
    super.key,
    required this.body,
    this.appBar,
    this.backgroundColor = Colors.white,
    this.currentIndex = 0, // Fallback, usually the calling view passes correct index
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: appBar,
      body: body,
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Navigating back to the MainView (root) where Dashboard is index 2
          Navigator.of(context).popUntil((route) => route.isFirst);
        },
        backgroundColor: AppColors.primaryGreen,
        shape: const CircleBorder(),
        child: const Icon(
          Icons.dashboard_outlined,
          color: Colors.white, // Active color because tapping it sends you to dashboard
          size: 28,
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: CustomBottomNav(
        currentIndex: currentIndex,
        onTap: (index) {
          // When a user taps a bottom tab inside a nested route, pop back to the root level.
          // Note: In an ideal scenario, Provider/Riverpod sets the global index before popping.
          Navigator.of(context).popUntil((route) => route.isFirst);
        },
      ),
    );
  }
}
