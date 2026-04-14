import 'package:flutter/material.dart';
import '../utils/app_colors.dart';
import '../utils/app_fonts.dart';

class DocumentUploadCard extends StatelessWidget {
  final String title;
  final bool isRequired;
  final String subText;
  final VoidCallback onUploadPressed;
  final IconData icon;

  const DocumentUploadCard({
    super.key,
    required this.title,
    this.isRequired = false,
    this.subText = 'PDF or JPEG, max 5MB',
    required this.onUploadPressed,
    this.icon = Icons.badge_outlined,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 20, color: AppColors.primaryGreen),
            const SizedBox(width: 8),
            Text(
              title,
              style: AppFonts.sectionHeading.copyWith(fontSize: 14),
            ),
            if (isRequired)
              Text(
                ' *',
                style: AppFonts.sectionHeading.copyWith(fontSize: 14, color: Colors.red),
              ),
          ],
        ),
        const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.only(left: 28),
          child: Text(
            subText,
            style: AppFonts.detailLabel.copyWith(fontSize: 10),
          ),
        ),
        const SizedBox(height: 12),
        // Upload Box
        GestureDetector(
          onTap: onUploadPressed,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.cardBorder, width: 1),
            ),
            child: Column(
              children: [
                Icon(Icons.file_upload_outlined, color: Colors.grey.shade600, size: 28),
                const SizedBox(height: 8),
                Text(
                  'Drag & drop or click to upload',
                  style: AppFonts.detailLabel.copyWith(fontSize: 11),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          height: 44,
          child: OutlinedButton(
            onPressed: onUploadPressed,
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: AppColors.cardBorder),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: Text(
              'Upload',
              style: AppFonts.metricValue.copyWith(fontSize: 13, color: AppColors.textPrimary),
            ),
          ),
        ),
      ],
    );
  }
}
