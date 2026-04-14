import 'package:flutter/material.dart';
import '../../../widgets/document_upload_card.dart';
import '../../../utils/app_colors.dart';
import '../../../utils/app_fonts.dart';

class DocumentsSection extends StatelessWidget {
  const DocumentsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header & Progress
        Text(
          'DOCUMENTS & CERTIFICATIONS',
          style: AppFonts.sectionHeading.copyWith(fontSize: 12, letterSpacing: 0.5),
        ),
        const SizedBox(height: 4),
        Text(
          'Documents Progress',
          style: AppFonts.detailLabel.copyWith(fontSize: 10),
        ),
        const SizedBox(height: 8),
        Text(
          '60%',
          style: AppFonts.sectionHeading.copyWith(color: AppColors.primaryGreen, fontSize: 13),
        ),
        const SizedBox(height: 4),
        LinearProgressIndicator(
          value: 0.6,
          backgroundColor: AppColors.cardBorder,
          valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primaryGreen),
          minHeight: 6,
          borderRadius: BorderRadius.circular(3),
        ),
        const SizedBox(height: 24),

        // Section Title
        Text(
          'Mandatory Documents',
          style: AppFonts.sectionHeading.copyWith(fontSize: 13),
        ),
        const SizedBox(height: 16),
        
        DocumentUploadCard(
          title: 'CNIC (Front)',
          isRequired: true,
          icon: Icons.credit_card_outlined,
          onUploadPressed: () {},
        ),
        const SizedBox(height: 12),
        DocumentUploadCard(
          title: 'CNIC (Back)',
          isRequired: true,
          icon: Icons.credit_card_outlined,
          onUploadPressed: () {},
        ),
        const SizedBox(height: 12),
        DocumentUploadCard(
          title: 'Passport',
          isRequired: true,
          icon: Icons.contact_page_outlined,
          onUploadPressed: () {},
        ),
        const SizedBox(height: 12),
        DocumentUploadCard(
          title: 'Resume / CV',
          isRequired: true,
          icon: Icons.work_outline,
          onUploadPressed: () {},
        ),

        const SizedBox(height: 8),
        const Divider(),
        const SizedBox(height: 16),
        
        Text(
          'Academic Documents',
          style: AppFonts.sectionHeading.copyWith(fontSize: 13),
        ),
        const SizedBox(height: 16),
        
        DocumentUploadCard(
          title: 'Degree Certificate',
          icon: Icons.school_outlined,
          onUploadPressed: () {},
        ),
        const SizedBox(height: 12),
        DocumentUploadCard(
          title: 'IELTS / TOEFL Certificate',
          icon: Icons.g_translate_outlined,
          onUploadPressed: () {},
        ),
        const SizedBox(height: 12),
        DocumentUploadCard(
          title: 'Recommendation Letters',
          icon: Icons.badge_outlined,
          onUploadPressed: () {},
        ),
        const SizedBox(height: 12),
        DocumentUploadCard(
          title: 'Experience Certificates',
          icon: Icons.verified_outlined,
          onUploadPressed: () {},
        ),
        const SizedBox(height: 12),
        DocumentUploadCard(
          title: 'Other Certifications',
          icon: Icons.workspace_premium_outlined,
          onUploadPressed: () {},
        ),

        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: OutlinedButton(
            onPressed: () {},
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: AppColors.cardBorder),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: Text(
              'Add New Document',
              style: AppFonts.metricValue.copyWith(fontSize: 13, color: AppColors.textPrimary),
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryGreen,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              elevation: 0,
            ),
            child: Text(
              'Save Personal Information',
              style: AppFonts.metricValue.copyWith(color: Colors.white, fontSize: 13),
            ),
          ),
        ),
      ],
    );
  }
}
