import 'package:flutter/material.dart';
import '../../../../utils/app_colors.dart';
import '../../../../utils/app_fonts.dart';
import '../../../../utils/app_sizes.dart';
import '../../../../utils/scholarship_filters.dart';
import '../../../../models/scholarship_model.dart';
import '../scholarship_detail_view.dart';

class ScholarshipListItem extends StatelessWidget {
  final Map<String, dynamic> card;
  final String? serviceTitle;

  const ScholarshipListItem({
    super.key,
    required this.card,
    this.serviceTitle,
  });

  @override
  Widget build(BuildContext context) {
    final title = (card['title'] ?? '').toString();
    final description = ScholarshipFilters.getCardDescription(card);
    final initial = ScholarshipFilters.getTitleAvatarInitial(title);

    return GestureDetector(
      onTap: () {
        final scholarship = ScholarshipModel.fromFilterCard(
          card,
          parentServiceTitle: serviceTitle,
        );
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ScholarshipDetailView(scholarship: scholarship),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSizes.p12),
        padding: const EdgeInsets.all(AppSizes.p16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: const Color(0xFFEDE9FE),
                  child: Text(
                    initial,
                    style: const TextStyle(
                      color: Color(0xFF4B3BC8),
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                const SizedBox(width: AppSizes.p12),
                Expanded(
                  child: Text(
                    title,
                    softWrap: true,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: AppFonts.welcomeLabel.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                      height: 1.35,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(Icons.chevron_right, color: AppColors.textMuted, size: 22),
              ],
            ),
            if (description.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                description,
                softWrap: true,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: AppFonts.welcomeLabel.copyWith(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                  height: 1.5,
                ),
              ),
            ],
            const SizedBox(height: 10),
            Text(
              'Learn More',
              style: AppFonts.badgeText.copyWith(
                fontSize: 12,
                color: AppColors.primaryGreen,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
