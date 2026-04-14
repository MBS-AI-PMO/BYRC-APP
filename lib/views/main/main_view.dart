import 'package:flutter/material.dart';
import '../../utils/app_colors.dart';
import '../home/home_view.dart';
import '../services/services_view.dart';
import '../dashboard/dashboard_view.dart';
import '../booking/my_bookings_view.dart';
import '../profile/profile_view.dart';
import '../../widgets/custom_bottom_nav.dart';

class MainView extends StatefulWidget {
  const MainView({super.key});

  @override
  State<MainView> createState() => _MainViewState();
}

class _MainViewState extends State<MainView> {
  int _selectedIndex = 2; // Default to Dashboard as requested for logged-in users

  final List<Widget> _pages = [
    const HomeView(),
    const ServicesView(),
    const DashboardView(),
    const MyBookingsView(),
    const ProfileView(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _pages,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => setState(() => _selectedIndex = 2),
        backgroundColor: AppColors.primaryGreen,
        shape: const CircleBorder(),
        child: Icon(
          Icons.dashboard_outlined,
          color: _selectedIndex == 2 ? Colors.white : Colors.white70,
          size: 28,
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: CustomBottomNav(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
      ),
    );
  }
}
