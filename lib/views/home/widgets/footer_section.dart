import 'package:flutter/material.dart';
import '../../../utils/app_colors.dart';
import '../../../utils/app_sizes.dart';
import '../../../utils/app_fonts.dart';

class FooterSection extends StatelessWidget {
  const FooterSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // About Section
        Container(
          width: double.infinity,
          margin: const EdgeInsets.all(AppSizes.p16),
          padding: const EdgeInsets.all(AppSizes.p20),
          decoration: BoxDecoration(
            color: AppColors.lightGray,
            borderRadius: BorderRadius.circular(15),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'About BYRC',
                style: AppFonts.sectionHeadingLarge,
              ),
              const SizedBox(height: AppSizes.p12),
              Text(
                'BYRC is dedicated to empowering youth through comprehensive career development tools. We bridge the gap between academic education and professional success by providing data-driven insights and personalized mentorship.',
                style: AppFonts.welcomeLabel.copyWith(fontSize: 14, height: 1.5),
              ),
            ],
          ),
        ),

        const SizedBox(height: AppSizes.p24),

        // Footer Logo & Links
        Text(
          'BYRC',
          style: AppFonts.homeAppBarTitle.copyWith(color: AppColors.primaryGreen),
        ),
        const SizedBox(height: AppSizes.p16),

        // Social Icons
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildSocialIcon(Icons.email_outlined),
            const SizedBox(width: AppSizes.p20),
            _buildSocialIcon(Icons.phone_outlined),
            const SizedBox(width: AppSizes.p20),
            _buildSocialIcon(Icons.language_outlined),
          ],
        ),
        const SizedBox(height: AppSizes.p20),

        // Legal Links
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildFooterLink('Privacy Policy'),
            _buildDot(),
            _buildFooterLink('Terms of Service'),
            _buildDot(),
            _buildFooterLink('Help Center'),
          ],
        ),
        const SizedBox(height: AppSizes.p24),

        // Copyright
        Text(
          '© 2024 BYRC Career Platform. All rights reserved.',
          style: AppFonts.detailLabel.copyWith(color: AppColors.textMuted),
        ),
        const SizedBox(height: AppSizes.p32),
      ],
    );
  }

  Widget _buildSocialIcon(IconData icon) {
    return Icon(
      icon,
      color: AppColors.textSecondary,
      size: 24,
    );
  }

  Widget _buildFooterLink(String text) {
    return Text(
      text,
      style: AppFonts.welcomeLabel.copyWith(fontSize: 12),
    );
  }

  Widget _buildDot() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: Text(
        '•',
        style: AppFonts.welcomeLabel.copyWith(color: AppColors.borderGrey),
      ),
    );
  }
}
