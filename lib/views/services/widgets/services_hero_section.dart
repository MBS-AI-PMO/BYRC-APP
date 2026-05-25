import 'package:flutter/material.dart';
import '../../../utils/app_colors.dart';
import '../../../utils/app_fonts.dart';
import '../../../utils/app_sizes.dart';

class ServicesHeroSection extends StatelessWidget {
  final VoidCallback? onBookSessionTap;
  final VoidCallback? onScholarshipsTap;
  final List<String> serviceTypeChips;
  final String selectedServiceType;
  final ValueChanged<String>? onServiceTypeSelected;
  final TextEditingController? searchController;
  final VoidCallback? onSearch;

  const ServicesHeroSection({
    super.key,
    this.onBookSessionTap,
    this.onScholarshipsTap,
    this.serviceTypeChips = const ['All Services'],
    this.selectedServiceType = 'All Services',
    this.onServiceTypeSelected,
    this.searchController,
    this.onSearch,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // ── Main Hero Banner ──
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: const LinearGradient(
              colors: [Color(0xFF012E18), Color(0xFF014D27), Color(0xFF028A43)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF014D27).withOpacity(0.4),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Stack(
            children: [
              // Decorative bg circles
              Positioned(
                top: -40,
                right: -40,
                child: Container(
                  width: 160,
                  height: 160,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.05),
                  ),
                ),
              ),
              Positioned(
                bottom: -30,
                left: 20,
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.05),
                  ),
                ),
              ),
              Positioned(
                top: 60,
                right: 60,
                child: Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.primaryYellow.withOpacity(0.12),
                  ),
                ),
              ),

              // Main Content
              Padding(
                padding: const EdgeInsets.all(AppSizes.p20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Badge
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                      decoration: BoxDecoration(
                        color: AppColors.primaryYellow.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppColors.primaryYellow.withOpacity(0.5),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.verified, color: AppColors.primaryYellow, size: 12),
                          const SizedBox(width: 5),
                          Text(
                            'BYRC — Official Services',
                            style: AppFonts.detailLabel.copyWith(
                              color: AppColors.primaryYellow,
                              fontWeight: FontWeight.bold,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 14),

                    // Title
                    Text(
                      'Unlock Your',
                      style: AppFonts.heroTitle.copyWith(fontSize: 26),
                    ),
                    Row(
                      children: [
                        Text(
                          'Full ',
                          style: AppFonts.heroTitle.copyWith(fontSize: 26),
                        ),
                        Text(
                          'Potential',
                          style: AppFonts.heroTitle.copyWith(
                            fontSize: 26,
                            color: AppColors.primaryYellow,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    Text(
                      'Scholarships, counselling, visa guidance,\nand career support — all in one place.',
                      style: AppFonts.heroSubtitle.copyWith(
                        fontSize: 12,
                        height: 1.6,
                        color: Colors.white70,
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Stats Row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildStat('50+', 'Scholarships', Icons.school_outlined),
                        _buildStatDivider(),
                        _buildStat('20+', 'Experts', Icons.people_outline),
                        _buildStatDivider(),
                        _buildStat('500+', 'Students', Icons.emoji_events_outlined),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // Search Bar
                    Container(
                      height: 48,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.08),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          const SizedBox(width: 14),
                          const Icon(Icons.search, color: AppColors.textMuted, size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: searchController,
                              onSubmitted: onSearch == null ? null : (_) => onSearch!(),
                              textInputAction: TextInputAction.search,
                              style: AppFonts.detailLabel.copyWith(
                                color: AppColors.textPrimary,
                                fontSize: 13,
                              ),
                              decoration: InputDecoration(
                                hintText: 'Search by service title...',
                                hintStyle: AppFonts.detailLabel.copyWith(
                                  color: AppColors.textMuted,
                                  fontSize: 13,
                                ),
                                border: InputBorder.none,
                                isDense: true,
                                contentPadding: EdgeInsets.zero,
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: onSearch,
                            child: Container(
                              margin: const EdgeInsets.all(6),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primaryGreen,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                'Search',
                                style: AppFonts.detailLabel.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // CTA Buttons Row
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: onBookSessionTap,
                            icon: const Icon(Icons.calendar_today_outlined,
                                size: 15, color: Colors.white),
                            label: Text(
                              'Book Session',
                              style: AppFonts.detailLabel.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white.withOpacity(0.15),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              elevation: 0,
                              side: BorderSide(
                                color: Colors.white.withOpacity(0.4),
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: onScholarshipsTap,
                            icon: const Icon(Icons.school_outlined,
                                size: 15, color: Color(0xFF014D27)),
                            label: Text(
                              'Scholarships',
                              style: AppFonts.detailLabel.copyWith(
                                color: const Color(0xFF014D27),
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primaryYellow,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // ── Quick Category Chips ──
        SizedBox(
          height: 38,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.p4),
            children: serviceTypeChips
                .map(
                  (chip) => _CategoryChip(
                    label: chip,
                    isSelected: chip == selectedServiceType,
                    onTap: onServiceTypeSelected == null ? null : () => onServiceTypeSelected!(chip),
                  ),
                )
                .toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildStat(String value, String label, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: AppColors.primaryYellow, size: 18),
        const SizedBox(height: 4),
        Text(
          value,
          style: AppFonts.metricValue.copyWith(
            color: Colors.white,
            fontSize: 15,
          ),
        ),
        Text(
          label,
          style: AppFonts.heroSubtitle.copyWith(fontSize: 9),
        ),
      ],
    );
  }

  Widget _buildStatDivider() {
    return Container(
      height: 40,
      width: 1,
      color: Colors.white.withOpacity(0.2),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback? onTap;

  const _CategoryChip({
    required this.label,
    this.isSelected = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final icon = _iconForLabel(label);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryGreen : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.primaryGreen : AppColors.cardBorder,
          ),
          boxShadow: [
            if (!isSelected)
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 14,
              color: isSelected ? Colors.white : AppColors.textSecondary,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: AppFonts.detailLabel.copyWith(
                color: isSelected ? Colors.white : AppColors.textSecondary,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _iconForLabel(String rawLabel) {
    final label = rawLabel.toLowerCase().trim();
    if (label == 'all services') return Icons.grid_view_rounded;
    if (label.contains('counsel')) return Icons.support_agent_outlined;
    if (label.contains('scholar')) return Icons.school_outlined;
    if (label.contains('job')) return Icons.work_outline_rounded;
    if (label.contains('business')) return Icons.business_center_outlined;
    return Icons.category_outlined;
  }
}
