import 'package:flutter/material.dart';
import '../../../widgets/custom_input_field.dart';
import '../../../widgets/custom_dropdown_field.dart';
import '../../../utils/app_colors.dart';
import '../../../utils/app_fonts.dart';

class EducationInformationSection extends StatelessWidget {
  const EducationInformationSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header & Progress
        Text(
          'EDUCATION INFORMATION',
          style: AppFonts.sectionHeading.copyWith(fontSize: 12, letterSpacing: 0.5),
        ),
        const SizedBox(height: 4),
        Text(
          'Education Progress',
          style: AppFonts.detailLabel.copyWith(fontSize: 10),
        ),
        const SizedBox(height: 8),
        Text(
          '80%',
          style: AppFonts.sectionHeading.copyWith(color: AppColors.primaryGreen, fontSize: 13),
        ),
        const SizedBox(height: 4),
        LinearProgressIndicator(
          value: 0.8,
          backgroundColor: AppColors.cardBorder,
          valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primaryGreen),
          minHeight: 6,
          borderRadius: BorderRadius.circular(3),
        ),
        const SizedBox(height: 24),
        
        // Form Fields
        const CustomDropdownField(
          label: 'Education Level',
          hintText: 'Select Education Level',
          isRequired: true,
          items: ['High School', 'Bachelors', 'Masters', 'PhD'],
        ),
        const SizedBox(height: 16),
        const CustomInputField(
          label: 'Field of Study',
          hintText: 'e.g., Computer Science',
          isRequired: true,
        ),
        const SizedBox(height: 16),
        const CustomInputField(
          label: 'Institute / University Name',
          hintText: 'e.g., University of Balochistan',
          isRequired: true,
        ),
        const SizedBox(height: 16),
        const CustomDropdownField(
          label: 'Country',
          hintText: 'Select Country',
          isRequired: true,
          items: ['Pakistan', 'UK', 'USA', 'Australia'],
        ),
        const SizedBox(height: 16),
        const CustomInputField(
          label: 'City',
          hintText: 'e.g., Quetta',
        ),
        const SizedBox(height: 16),
        const CustomDropdownField(
          label: 'Year of Completion',
          hintText: 'Select Year',
          isRequired: true,
          items: ['2023', '2024', '2025', '2026'],
        ),
        const SizedBox(height: 16),
        const CustomInputField(
          label: 'GPA / Percentage',
          hintText: 'e.g., 3.8 or 85%',
          isRequired: true,
        ),
        const SizedBox(height: 24),
        
        // Save Button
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
        const SizedBox(height: 12),
        // Cancel Button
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
              'Cancel',
              style: AppFonts.metricValue.copyWith(fontSize: 13, color: AppColors.textPrimary),
            ),
          ),
        ),
      ],
    );
  }
}
