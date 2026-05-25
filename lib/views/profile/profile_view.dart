import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../utils/media_url_resolver.dart';
import '../../widgets/user_avatar.dart';
import '../../providers/profile_provider.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_fonts.dart';
import '../../utils/app_sizes.dart';
import '../../widgets/custom_gradient_appbar.dart';
import '../../utils/logout_helper.dart';
import 'widgets/personal_details_section.dart';
import 'widgets/education_information_section.dart';
import 'widgets/documents_section.dart';

class ProfileView extends StatefulWidget {
  const ProfileView({super.key});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProfileProvider>().loadAll();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.select<ProfileProvider, bool>((p) => p.isLoading);
    final hasProfileData = context.select<ProfileProvider, bool>((p) => p.profile != null);
    final errorMessage = context.select<ProfileProvider, String?>((p) => p.errorMessage);

    if (!isLoading && !hasProfileData && errorMessage != null) {
      return Scaffold(
        backgroundColor: AppColors.backgroundGrey,
        appBar: const CustomGradientAppBar(title: 'MY PROFILE'),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Failed to load profile data',
                style: AppFonts.sectionHeading.copyWith(fontSize: 14),
              ),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: () => context.read<ProfileProvider>().reload(),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    final showInitialLoader = isLoading && !hasProfileData;

    return Scaffold(
          backgroundColor: AppColors.backgroundGrey,
          appBar: const CustomGradientAppBar(title: 'MY PROFILE'),
          body: Stack(
            fit: StackFit.expand,
            children: [
              NestedScrollView(
            headerSliverBuilder: (context, innerBoxIsScrolled) {
              return [
                const SliverToBoxAdapter(
                  child: _ProfileHeader(),
                ),
                const SliverToBoxAdapter(
                  child: _ProfileCompletionCard(),
                ),
                const SliverToBoxAdapter(
                  child: _ProfileLogoutSection(),
                ),
                SliverPersistentHeader(
                  pinned: true,
                  delegate: _StickyTabBarDelegate(
                    TabBar(
                      controller: _tabController,
                      labelColor: AppColors.primaryGreen,
                      unselectedLabelColor: AppColors.textSecondary,
                      indicatorColor: AppColors.primaryGreen,
                      indicatorWeight: 2.5,
                      labelStyle: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                      tabs: const [
                        Tab(text: 'Personal'),
                        Tab(text: 'Education'),
                        Tab(text: 'Documents'),
                      ],
                    ),
                  ),
                ),
              ];
            },
            body: TabBarView(
              controller: _tabController,
              children: [
                _buildTabContent(
                  Selector<ProfileProvider, int>(
                    selector: (_, provider) => provider.personalCompletion,
                    builder: (_, personalProgress, __) => PersonalDetailsSection(
                      key: const ValueKey<String>('profile_personal_form'),
                      personalProgress: personalProgress,
                    ),
                  ),
                ),
                _buildTabContent(
                  Selector<ProfileProvider, int>(
                    selector: (_, provider) => provider.educationalCompletion,
                    builder: (_, educationProgress, __) => EducationInformationSection(
                      key: const ValueKey<String>('profile_education_form'),
                      educationProgress: educationProgress,
                    ),
                  ),
                ),
                _buildTabContent(
                  Selector<ProfileProvider, _DocumentsTabData>(
                    selector: (_, provider) => _DocumentsTabData(
                      progress: provider.documentsCompletion,
                      documents: provider.documents,
                    ),
                    builder: (_, data, __) => DocumentsSection(
                      key: const ValueKey<String>('profile_documents'),
                      documentsProgress: data.progress,
                      documents: data.documents,
                    ),
                  ),
                ),
              ],
            ),
          ),
              if (showInitialLoader)
                const ColoredBox(
                  color: AppColors.backgroundGrey,
                  child: Center(
                    child: CircularProgressIndicator(color: AppColors.primaryGreen),
                  ),
                ),
            ],
          ),
        );
  }

  Widget _buildTabContent(Widget child) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSizes.p16),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSizes.p20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: child,
      ),
    );
  }

}

class _DocumentsTabData {
  const _DocumentsTabData({required this.progress, required this.documents});

  final int progress;
  final List<Map<String, dynamic>> documents;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is _DocumentsTabData &&
        other.progress == progress &&
        other.documents.length == documents.length;
  }

  @override
  int get hashCode => Object.hash(progress, documents.length);
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader();

  @override
  Widget build(BuildContext context) {
    final displayName = context.select<ProfileProvider, String>((p) {
      final name = p.displayName.trim();
      return name.isEmpty ? 'User' : name;
    });
    final imagePath = context.select<ProfileProvider, String>((p) => p.profileImagePath);
    final imageUrl = MediaUrlResolver.getProfileAvatarUrl(imagePath);

    return Container(
      width: double.infinity,
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        children: [
          Stack(
            children: [
              UserAvatar(
                name: displayName,
                imageUrl: imageUrl.isEmpty ? null : imageUrl,
                size: 100,
                fontSize: 36,
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(
                    color: Colors.lightBlue,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.edit, color: Colors.white, size: 14),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            displayName,
            style: AppFonts.metricValue.copyWith(fontSize: 20),
          ),
          const SizedBox(height: 4),
          Text(
            'Youth Profile',
            style: AppFonts.detailLabel,
          ),
        ],
      ),
    );
  }
}

class _ProfileLogoutSection extends StatelessWidget {
  const _ProfileLogoutSection();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSizes.p16, 0, AppSizes.p16, AppSizes.p8),
      child: OutlinedButton.icon(
        onPressed: () => LogoutHelper.confirmAndLogout(context),
        icon: const Icon(Icons.logout_rounded, size: 20),
        label: const Text('Logout'),
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.red,
          side: const BorderSide(color: Colors.red),
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }
}

class _ProfileCompletionCard extends StatelessWidget {
  const _ProfileCompletionCard();

  Color _completionColor(int value) {
    if (value == 100) return const Color(0xFF10B981);
    if (value >= 75) return const Color(0xFF3B82F6);
    if (value >= 50) return const Color(0xFFF59E0B);
    if (value >= 25) return const Color(0xFFF97316);
    return const Color(0xFFEF4444);
  }

  Widget _completionLegend(String label, int value) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: _completionColor(value),
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text('$label: ', style: AppFonts.detailLabel.copyWith(fontSize: 11, color: AppColors.textPrimary)),
        Text('$value%', style: AppFonts.detailLabel.copyWith(fontSize: 11, color: AppColors.textPrimary)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final overall = context.select<ProfileProvider, int>((p) => p.overallCompletion);
    final personal = context.select<ProfileProvider, int>((p) => p.personalCompletion);
    final educational = context.select<ProfileProvider, int>((p) => p.educationalCompletion);
    final documents = context.select<ProfileProvider, int>((p) => p.documentsCompletion);
    final overallPercent = (overall.clamp(0, 100) / 100).toDouble();

    return Container(
      margin: const EdgeInsets.all(AppSizes.p16),
      padding: const EdgeInsets.all(AppSizes.p16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Profile Completion',
                style: AppFonts.sectionHeading.copyWith(fontSize: 13),
              ),
              Text(
                '$overall%',
                style: AppFonts.sectionHeading.copyWith(
                  color: AppColors.primaryGreen,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: overallPercent,
            backgroundColor: AppColors.cardBorder,
            valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primaryGreen),
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 14,
            runSpacing: 6,
            children: [
              _completionLegend('Personal Info', personal),
              _completionLegend('Education', educational),
              _completionLegend('Documents', documents),
            ],
          ),
        ],
      ),
    );
  }
}

// Sticky tab bar delegate for NestedScrollView
class _StickyTabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;

  _StickyTabBarDelegate(this.tabBar);

  @override
  double get minExtent => tabBar.preferredSize.height;

  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: Colors.white,
      child: tabBar,
    );
  }

  @override
  bool shouldRebuild(_StickyTabBarDelegate oldDelegate) => false;
}
