import 'package:flutter/material.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_sizes.dart';
import '../../utils/app_fonts.dart';
import '../../models/counsellor_model.dart';
import '../../widgets/base_scaffold.dart';
import 'book_session_view.dart';

class BookCounsellorView extends StatelessWidget {
  const BookCounsellorView({super.key});

  @override
  Widget build(BuildContext context) {
    return BaseScaffold(
      currentIndex: 1, // Services Index
      backgroundColor: AppColors.backgroundGrey, // Light grey background like screenshot
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Book a Counsellor',
          style: AppFonts.appBarTitle,
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none_outlined, color: AppColors.textPrimary),
            onPressed: () {},
          ),
          const SizedBox(width: AppSizes.p8),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(AppSizes.p16),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Search expertise (e.g., Study Abroad)',
                  hintStyle: AppFonts.welcomeLabel.copyWith(color: AppColors.textMuted, fontSize: 13),
                  prefixIcon: const Icon(Icons.search, color: Colors.grey),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 15),
                ),
              ),
            ),
          ),

          // Filters
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.p16),
            child: Row(
              children: [
                _buildFilterChip('All Expertise', true),
                _buildFilterChip('Career Change', false, hasDropdown: true),
                _buildFilterChip('Study Abroad', false),
                _buildFilterChip('Interview Prep', false),
              ],
            ),
          ),

          const SizedBox(height: AppSizes.p16),

          // Counsellor List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: AppSizes.p16),
              itemCount: sampleCounsellors.length,
              itemBuilder: (context, index) {
                return _CounsellorCard(counsellor: sampleCounsellors[index]);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, bool isSelected, {bool hasDropdown = false}) {
    return Container(
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: isSelected ? const Color(0xFFE3F2FD) : Colors.white,
        borderRadius: BorderRadius.circular(25),
        border: Border.all(
          color: isSelected ? Colors.transparent : AppColors.cardBorder,
        ),
      ),
      child: Row(
        children: [
          Text(
            label,
            style: AppFonts.welcomeLabel.copyWith(
              color: isSelected ? AppColors.primaryBlue : AppColors.textSecondary,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              fontSize: 13,
            ),
          ),
          if (hasDropdown) ...[
            const SizedBox(width: 4),
            Icon(Icons.keyboard_arrow_down, size: 16, color: Colors.grey.shade600),
          ],
        ],
      ),
    );
  }
}

class _CounsellorCard extends StatelessWidget {
  final CounsellorModel counsellor;

  const _CounsellorCard({required this.counsellor});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(AppSizes.p16),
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
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Profile Image
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  counsellor.imageUrl,
                  width: 80,
                  height: 80,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    width: 80,
                    height: 80,
                    color: AppColors.cardBorder,
                    child: const Icon(Icons.person, color: AppColors.textSecondary, size: 40),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              
              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          counsellor.name,
                          style: AppFonts.counsellorName,
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.orange.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.star, color: Colors.orange, size: 14),
                              const SizedBox(width: 4),
                              Text(
                                counsellor.rating.toString(),
                                style: AppFonts.badgeText.copyWith(color: Colors.orange),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      counsellor.title,
                      style: AppFonts.expertiseTag,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${counsellor.reviews} reviews',
                      style: AppFonts.detailLabel,
                    ),
                    const SizedBox(height: 12),
                    
                    // Expertise Chips
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: counsellor.expertise.map((exp) => Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.cardBorder,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          exp,
                          style: AppFonts.expertiseTag,
                        ),
                      )).toList(),
                    ),
                  ],
                ),
              ),
            ],
          ),
          
          const SizedBox(height: AppSizes.p20),
          
          // Book Now Button
          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => BookSessionView(counsellor: counsellor),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF014D27), // BYRC Dark Green
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 52),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              elevation: 0,
            ),
            child: Text(
              'Book Now',
              style: AppFonts.metricValue.copyWith(color: Colors.white, fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }
}
