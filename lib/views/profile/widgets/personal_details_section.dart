import 'package:flutter/material.dart';
import '../../../widgets/custom_input_field.dart';
import '../../../widgets/custom_dropdown_field.dart';
import '../../../utils/app_colors.dart';
import '../../../utils/app_sizes.dart';
import '../../../utils/app_fonts.dart';

class PersonalDetailsSection extends StatelessWidget {
  const PersonalDetailsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header & Progress
        Text(
          'PERSONAL DETAILS',
          style: AppFonts.sectionHeading.copyWith(fontSize: 12, letterSpacing: 0.5),
        ),
        const SizedBox(height: 4),
        Text(
          'Personal Information Progress',
          style: AppFonts.detailLabel.copyWith(fontSize: 10),
        ),
        const SizedBox(height: 8),
        Text(
          '90%',
          style: AppFonts.sectionHeading.copyWith(color: AppColors.primaryGreen, fontSize: 13),
        ),
        const SizedBox(height: 4),
        LinearProgressIndicator(
          value: 0.9,
          backgroundColor: AppColors.cardBorder,
          valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primaryGreen),
          minHeight: 6,
          borderRadius: BorderRadius.circular(3),
        ),
        const SizedBox(height: 24),
        
        // Form Fields
        const CustomInputField(
          label: 'Full Name',
          hintText: 'Ahmad',
          isRequired: true,
        ),
        const SizedBox(height: 16),
        const CustomInputField(
          label: 'CNIC Number',
          hintText: '12345-1234567-1',
          isRequired: true,
        ),
        const SizedBox(height: 16),
        const CustomInputField(
          label: 'Email Address',
          hintText: 'ahmad@gmail.com',
          isRequired: true,
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 16),
        const CustomInputField(
          label: 'Phone Number',
          hintText: '+92 300 1234567',
          isRequired: true,
          keyboardType: TextInputType.phone,
        ),
        const SizedBox(height: 16),
        const CustomInputField(
          label: 'Date of Birth',
          hintText: '1998-05-15',
          isRequired: true,
          keyboardType: TextInputType.datetime,
        ),
        const SizedBox(height: 16),
        const CustomDropdownField(
          label: 'Gender',
          hintText: 'Select Gender',
          isRequired: true,
          items: ['Male', 'Female', 'Other'],
        ),
        const SizedBox(height: 16),
        const CustomInputField(
          label: 'Permanent Address',
          hintText: 'House # Street, Area, City',
          isRequired: true,
        ),
        const SizedBox(height: 16),
        const CustomInputField(
          label: 'Temporary Address',
          hintText: 'House # Street, Area, City',
        ),
        const SizedBox(height: 16),
        const CustomDropdownField(
          label: 'Province',
          hintText: 'Select Province',
          isRequired: true,
          items: ['Balochistan', 'Punjab', 'Sindh', 'KPK', 'Gilgit Baltistan', 'AJK', 'Federal'],
        ),
        const SizedBox(height: 16),
        const CustomDropdownField(
          label: 'District',
          hintText: 'Select District',
          isRequired: true,
          items: ['Quetta', 'Gwadar', 'Khuzdar', 'Turbat'],
        ),
        const SizedBox(height: 16),
        const CustomDropdownField(
          label: 'Nationality',
          hintText: 'Select Nationality',
          isRequired: true,
          items: ['Pakistani', 'Other'],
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
      ],
    );
  }
}
