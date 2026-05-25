import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../utils/media_url_resolver.dart';
import '../../core/services/app_state_service.dart';
import '../../data/services/booking_api_service.dart';
import '../../models/user_booking_model.dart';
import '../../providers/profile_provider.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_sizes.dart';
import '../../utils/app_fonts.dart';
import '../../widgets/user_avatar.dart';
import '../../widgets/notification_bell_button.dart';
import '../../providers/notification_provider.dart';
import '../main/main_view.dart';

class DashboardView extends StatefulWidget {
  const DashboardView({super.key});

  @override
  State<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<DashboardView> {
  final BookingApiService _bookingApiService = BookingApiService();
  Stream<_DashboardData> _dashboardStream = const Stream.empty();
  Timer? _notificationPollTimer;

  Future<void> _goToMainTab(int tabIndex) async {
    await AppStateService.instance.saveMainTabIndex(tabIndex);
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const MainView()),
      (route) => false,
    );
  }

  @override
  void initState() {
    super.initState();
    _dashboardStream = _dashboardDataStream();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadNotifications();
      _notificationPollTimer = Timer.periodic(
        const Duration(seconds: 30),
        (_) {
          if (mounted) context.read<NotificationProvider>().loadUnreadCount();
        },
      );
    });
  }

  @override
  void dispose() {
    _notificationPollTimer?.cancel();
    super.dispose();
  }

  void _loadNotifications() {
    final provider = context.read<NotificationProvider>();
    provider.loadUnreadCount();
    provider.loadNotifications(perPage: 5);
  }

  List<Map<String, dynamic>> _extractList(dynamic response, List<String> keys) {
    if (response is! Map<String, dynamic>) return const [];
    final data = response['data'];

    dynamic raw;
    for (final key in keys) {
      if (response[key] is List) {
        raw = response[key];
        break;
      }
      if (data is Map<String, dynamic> && data[key] is List) {
        raw = data[key];
        break;
      }
    }
    raw ??= data is List ? data : null;
    if (raw is! List) return const [];
    return raw.whereType<Map>().map((e) => e.cast<String, dynamic>()).toList();
  }

  Future<_DashboardData> _loadDashboardData(ProfileProvider profileProvider) async {
    await profileProvider.reload();

    var totalBookings = 0;
    var upcomingCount = 0;
    var completedCount = 0;
    try {
      final bookingsResponse = await _bookingApiService.getBookings();
      final bookingList = _extractList(bookingsResponse, const ['bookings', 'data']);
      final models = bookingList.map((e) => UserBookingModel.fromApi(e, sourceType: 'booking')).toList();
      totalBookings = models.length;
      upcomingCount = models.where((m) => const {'approved', 'upcoming', 'in_progress'}.contains(m.statusKey)).length;
      completedCount = models.where((m) => m.statusKey == 'completed').length;
    } catch (_) {}

    final profileStrength = profileProvider.overallCompletion.clamp(0, 100);
    final name = profileProvider.displayName.trim().isEmpty ? 'User' : profileProvider.displayName.trim();
    final imageUrl = MediaUrlResolver.getProfileAvatarUrl(profileProvider.profileImagePath);

    return _DashboardData(
      userName: name,
      userImageUrl: imageUrl,
      totalBookings: totalBookings,
      upcomingBookings: upcomingCount,
      completedBookings: completedCount,
      profileStrength: profileStrength,
    );
  }

  Stream<_DashboardData> _dashboardDataStream() async* {
    final profileProvider = context.read<ProfileProvider>();
    yield await _loadDashboardData(profileProvider);
    while (mounted) {
      await Future.delayed(const Duration(seconds: 8));
      if (!mounted) break;
      yield await _loadDashboardData(profileProvider);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundGrey,
      body: SafeArea(
        child: StreamBuilder<_DashboardData>(
          stream: _dashboardStream,
          builder: (context, snapshot) {
            final data = snapshot.data;
            if (data == null) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.primaryGreen),
              );
            }
            final nextMilestone = data.profileStrength == 100 ? 'Completed' : '${100 - data.profileStrength}% left';
            return SingleChildScrollView(
              padding: const EdgeInsets.all(AppSizes.p20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Consumer<ProfileProvider>(
                        builder: (context, profile, _) {
                          final name = profile.displayName.trim().isEmpty
                              ? data.userName
                              : profile.displayName.trim();
                          final imageUrl = MediaUrlResolver.getProfileAvatarUrl(
                            profile.profileImagePath,
                          );
                          return Row(
                            children: [
                              UserAvatar(
                                name: name,
                                imageUrl: imageUrl.isEmpty ? null : imageUrl,
                                size: 48,
                              ),
                              const SizedBox(width: AppSizes.p12),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Welcome back,', style: AppFonts.welcomeLabel),
                                  Text(name, style: AppFonts.userName),
                                ],
                              ),
                            ],
                          );
                        },
                      ),
                      const NotificationBellButton(),
                    ],
                  ),
                  const SizedBox(height: AppSizes.p32),
                  const Text(
                    'Build Your Right Career with\nConfidence',
                    style: AppFonts.dashboardHeading,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Your personalized path to professional success starts here.',
                    style: AppFonts.welcomeLabel,
                  ),
                  const SizedBox(height: AppSizes.p32),
                  Row(
                    children: [
                      Expanded(
                        child: _buildStatCard(
                          icon: Icons.calendar_today_outlined,
                          iconColor: Colors.teal,
                          badge: '${data.totalBookings} Total',
                          label: 'Booked Sessions',
                          value: '${data.upcomingBookings} Upcoming',
                        ),
                      ),
                      const SizedBox(width: AppSizes.p16),
                      Expanded(
                        child: _buildStatCard(
                          icon: Icons.person_outline,
                          iconColor: Colors.teal,
                          badge: nextMilestone,
                          label: 'Profile Strength',
                          value: '${data.profileStrength}%',
                          showProgress: true,
                          progressValue: data.profileStrength / 100,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSizes.p24),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppSizes.p20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF014D27), Color(0xFF028A43)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.query_stats_outlined, color: Colors.white, size: 20),
                            const SizedBox(width: 8),
                            Text(
                              'Session Overview',
                              style: AppFonts.metricValue.copyWith(color: Colors.white),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Upcoming: ${data.upcomingBookings}   Completed: ${data.completedBookings}',
                          style: AppFonts.infoNotice.copyWith(color: Colors.white, fontSize: 12),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          data.totalBookings == 0
                              ? 'Start by booking your first session with a counsellor.'
                              : 'Keep tracking sessions and complete your profile for better recommendations.',
                          style: AppFonts.infoNotice.copyWith(color: Colors.white70, fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSizes.p32),
                  Text(
                    'QUICK ACTIONS',
                    style: AppFonts.sectionHeading.copyWith(
                      color: AppColors.textMuted,
                      fontSize: 12,
                      letterSpacing: 1.0,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildQuickAction(
                        icon: Icons.calendar_today_outlined,
                        label: data.upcomingBookings > 0 ? 'My Bookings' : 'Book Session',
                        onTap: () {
                          _goToMainTab(data.upcomingBookings > 0 ? 3 : 1);
                        },
                      ),
                      _buildQuickAction(
                        icon: Icons.edit_note_outlined,
                        label: data.profileStrength == 100 ? 'View Profile' : 'Complete Profile',
                        onTap: () {
                          _goToMainTab(4);
                        },
                      ),
                      _buildQuickAction(
                        icon: Icons.support_agent_outlined,
                        label: 'Explore Services',
                        onTap: () {
                          _goToMainTab(1);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required Color iconColor,
    required String badge,
    required String label,
    required String value,
    bool showProgress = false,
    double progressValue = 0.0,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.p16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.teal.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: iconColor, size: 20),
              ),
              Text(
                badge,
                style: AppFonts.badgeText,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(label, style: AppFonts.metricLabel),
          const SizedBox(height: 4),
          Row(
            children: [
              Text(
                value,
                style: AppFonts.metricValue,
              ),
              if (showProgress) ...[
                const SizedBox(width: 8),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: progressValue.clamp(0.0, 1.0),
                      backgroundColor: Color(0xFFF1F4F8),
                      valueColor: const AlwaysStoppedAnimation<Color>(Colors.teal),
                      minHeight: 4,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickAction({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade100),
            ),
            child: Icon(icon, color: AppColors.primaryGreen),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: AppFonts.quickActionLabel,
          ),
        ],
      ),
    );
  }
}

class _DashboardData {
  final String userName;
  final String userImageUrl;
  final int totalBookings;
  final int upcomingBookings;
  final int completedBookings;
  final int profileStrength;

  const _DashboardData({
    required this.userName,
    required this.userImageUrl,
    required this.totalBookings,
    required this.upcomingBookings,
    required this.completedBookings,
    required this.profileStrength,
  });
}
