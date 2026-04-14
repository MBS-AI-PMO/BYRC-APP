import 'package:flutter/material.dart';
import '../../../../utils/app_sizes.dart';
import '../../../../utils/app_fonts.dart';
import '../../../../utils/app_colors.dart';

class GuidanceVideoCard extends StatelessWidget {
  final String title;
  final String description;
  final String views;
  final String timeAgo;

  const GuidanceVideoCard({
    super.key,
    required this.title,
    required this.description,
    required this.views,
    required this.timeAgo,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppSizes.p16, vertical: AppSizes.p8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Video Thumbnail Placeholder
          Container(
            height: 180,
            width: double.infinity,
            decoration: BoxDecoration(
              color: const Color(0xFF1E1E1E),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
            ),
            child: const Center(
              child: Icon(
                Icons.play_circle_fill,
                color: Colors.white,
                size: 60,
              ),
            ),
          ),
          
          Padding(
            padding: const EdgeInsets.all(AppSizes.p16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppFonts.sectionHeading,
                ),
                const SizedBox(height: 8),
                Text(
                  'Description:',
                  style: AppFonts.detailLabel.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: AppFonts.welcomeLabel.copyWith(
                    fontSize: 12,
                    height: 1.4,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Text(
                      views,
                        style: AppFonts.detailLabel,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      timeAgo,
                        style: AppFonts.detailLabel,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
