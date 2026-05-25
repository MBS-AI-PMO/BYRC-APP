import 'package:flutter/material.dart';
import '../../../utils/app_colors.dart';
import '../../../utils/app_images.dart';
import '../../../utils/app_sizes.dart';
import '../../../utils/app_fonts.dart';

class HeroSection extends StatelessWidget {
  final VoidCallback? onGetStartedTap;

  const HeroSection({super.key, this.onGetStartedTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: AppSizes.p12),
      height: 230,
      width: MediaQuery.of(context).size.width * 0.9,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        image: DecorationImage(
          image: AssetImage(AppImages.homeHero),
          fit: BoxFit.cover,
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.transparent,
              Colors.black.withOpacity(0.7),
            ],
          ),
        ),
        padding: const EdgeInsets.all(AppSizes.p20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Spacer(),
            const Text(
              'Explore Your Future',
              style: AppFonts.heroTitle,
            ),
            const SizedBox(height: AppSizes.p12),
            const Text(
              'Take the first step towards your dream\ncareer with expert guidance.',
              style: AppFonts.heroSubtitle,
            ),
            const SizedBox(height: AppSizes.p20),
            SizedBox(
              width: MediaQuery.of(context).size.width * 0.35,
              child: ElevatedButton(
                onPressed: onGetStartedTap,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryGreen,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  elevation: 0,
                  shape: const StadiumBorder(),
                ),
                child: Text(
                  'Get Started',
                  style: AppFonts.metricValue.copyWith(fontSize: 14, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
