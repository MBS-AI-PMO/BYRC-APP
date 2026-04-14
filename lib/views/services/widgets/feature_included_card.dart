import 'package:flutter/material.dart';
import '../../../../utils/app_colors.dart';
import '../../../../utils/app_sizes.dart';
import '../../../../utils/app_fonts.dart';

class FeatureIncludedCard extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;

  const FeatureIncludedCard({
    super.key,
    required this.title,
    required this.description,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.p16),
      decoration: BoxDecoration(
        color: AppColors.backgroundGrey,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primaryGreen.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              color: AppColors.primaryGreen,
              size: 20,
            ),
          ),
          const SizedBox(height: AppSizes.p12),
          Text(
            title,
            style: AppFonts.sectionHeading.copyWith(fontSize: 14),
          ),
          const SizedBox(height: 4),
          Text(
            description,
            style: AppFonts.welcomeLabel.copyWith(fontSize: 11, height: 1.4),
          ),
        ],
      ),
    );
  }
}
