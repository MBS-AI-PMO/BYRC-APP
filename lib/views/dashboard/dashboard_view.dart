import 'package:flutter/material.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_sizes.dart';
import '../../utils/app_fonts.dart';
import '../../utils/app_images.dart';

class DashboardView extends StatelessWidget {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundGrey,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSizes.p20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const CircleAvatar(
                        radius: 24,
                        backgroundImage: NetworkImage(AppImages.mockUserAvatar),
                      ),
                      const SizedBox(width: AppSizes.p12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Welcome back,',
                            style: AppFonts.welcomeLabel,
                          ),
                          const Text(
                            'Obaid',
                            style: AppFonts.userName,
                          ),
                        ],
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.borderGrey),
                    ),
                    child: const Icon(Icons.notifications_none_outlined, color: AppColors.textPrimary),
                  ),
                ],
              ),

              const SizedBox(height: AppSizes.p32),

              // Title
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

              // Stats Cards
              Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      icon: Icons.calendar_today_outlined,
                      iconColor: Colors.teal,
                      badge: ' +1 new',
                      label: 'Booked Sessions',
                      value: '3 Upcoming',
                    ),
                  ),
                  const SizedBox(width: AppSizes.p16),
                  Expanded(
                    child: _buildStatCard(
                      icon: Icons.person_outline,
                      iconColor: Colors.teal,
                      badge: '+5%',
                      label: 'Profile Strength',
                      value: '75%',
                      showProgress: true,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: AppSizes.p24),

              // Career Matches Card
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
                        const Icon(Icons.lightbulb_outline, color: Colors.white, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          'Top Career Matches',
                          style: AppFonts.metricValue.copyWith(color: Colors.white),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _buildMatchChip('Data Science'),
                        _buildMatchChip('UX Design'),
                        _buildMatchChip('Product Management'),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Based on your recent assessment and skill profile.',
                      style: AppFonts.infoNotice.copyWith(color: Colors.white70, fontSize: 11),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppSizes.p24),

              // Recent Feedback
              const Text(
                'Recent Feedback',
                style: AppFonts.sectionHeading,
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(AppSizes.p16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey.shade100),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const CircleAvatar(
                      radius: 20,
                      backgroundImage: NetworkImage('https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?q=80&w=150'),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            '"Great progress on the resume workshop, Obaid! Let\'s refine your portfolio next week..."',
                            style: AppFonts.feedbackQuote,
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            '— Sarah Jenkins, Senior Counsellor',
                            style: AppFonts.feedbackAuthor,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppSizes.p32),

              // Quick Actions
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
                  _buildQuickAction(Icons.calendar_today_outlined, 'Book Counsellor'),
                  _buildQuickAction(Icons.edit_note_outlined, 'Complete Profile'),
                  _buildQuickAction(Icons.description_outlined, 'View Reports'),
                ],
              ),
              const SizedBox(height: 40),
            ],
          ),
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
                    child: const LinearProgressIndicator(
                      value: 0.75,
                      backgroundColor: Color(0xFFF1F4F8),
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.teal),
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

  Widget _buildMatchChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: AppFonts.welcomeLabel.copyWith(color: Colors.white, fontWeight: FontWeight.w500, fontSize: 12),
      ),
    );
  }

  Widget _buildQuickAction(IconData icon, String label) {
    return Column(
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
    );
  }
}
