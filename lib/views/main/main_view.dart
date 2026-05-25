import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../utils/app_colors.dart';
import '../../core/services/app_state_service.dart';
import '../../providers/notification_provider.dart';
import '../home/home_view.dart';
import '../services/services_view.dart';
import '../dashboard/dashboard_view.dart';
import '../booking/my_bookings_view.dart';
import '../profile/profile_view.dart';
import '../../widgets/custom_bottom_nav.dart';

class MainView extends StatefulWidget {
  const MainView({super.key});

  static MainViewState? stateOf(BuildContext context) {
    return context.findAncestorStateOfType<MainViewState>();
  }

  @override
  State<MainView> createState() => MainViewState();
}

class MainViewState extends State<MainView> {
  int _selectedIndex = 2; // Default to Dashboard as requested for logged-in users
  final GlobalKey<ServicesViewState> _servicesViewKey = GlobalKey<ServicesViewState>();

  late final List<Widget> _pages = [
    const HomeView(),
    ServicesView(key: _servicesViewKey),
    const DashboardView(),
    const MyBookingsView(),
    const ProfileView(),
  ];

  /// Switch to Services tab and keep bottom navigation visible.
  Future<void> openServicesTab({bool scrollToAllServices = false}) async {
    await _setTab(1);
    if (!scrollToAllServices) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _servicesViewKey.currentState?.scrollToAllServicesSection();
    });
  }

  @override
  void initState() {
    super.initState();
    _restoreSelectedTab();
    WidgetsBinding.instance.addPostFrameCallback((_) => _bootstrapNotifications());
  }

  void _bootstrapNotifications() {
    if (!mounted) return;
    final provider = context.read<NotificationProvider>();
    provider.loadUnreadCount();
    provider.loadNotifications(perPage: 20);
  }

  Future<void> _restoreSelectedTab() async {
    final savedIndex = await AppStateService.instance.getMainTabIndex();
    if (!mounted) return;
    setState(() {
      _selectedIndex = savedIndex;
    });
  }

  Future<void> _setTab(int index) async {
    setState(() {
      _selectedIndex = index;
    });
    await AppStateService.instance.saveMainTabIndex(index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _pages,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _setTab(2),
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
        onTap: _setTab,
      ),
    );
  }
}
