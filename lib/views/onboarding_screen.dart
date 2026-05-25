import 'package:flutter/material.dart';
import '../utils/app_colors.dart';
import '../utils/app_images.dart';
import '../utils/app_sizes.dart';
import '../utils/app_buttons.dart';
import '../utils/app_fonts.dart';
import '../core/services/app_state_service.dart';
import 'auth/sign_in_view.dart'; // To navigate to SignInView

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Background Overlay Pattern
          Positioned(
            top: 60,
            bottom: 0,
            left: 0,
            right: 0,
            child: Image.asset(
              AppImages.introOverlay,
              fit: BoxFit.contain,
              alignment: Alignment.centerLeft,
            ),
          ),

          // Main Content
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AppSizes.p24),
              child: Column(
                children: [
                  // Top Logos Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset(
                        AppImages.govLogo,
                        height: 70,
                      ),
                      const SizedBox(width: 50),
                      Image.asset(
                        AppImages.govBalochistanLogo,
                        height: 70,
                      ),
                    ],
                  ),

                  const Spacer(),

                  // Center Content
                  Column(
                    children: [
                      // BYRC Logo
                      Image.asset(
                        AppImages.logo,
                        width: MediaQuery.of(context).size.width * 0.4,
                      ),
                      const SizedBox(height: AppSizes.p32),

                      // Welcome Text
                      Text(
                        'WELCOME TO\nBALOCHISTAN YOUTH\nRESOURCE CENTER',
                        textAlign: TextAlign.center,
                        style: AppFonts.homeAppBarTitle.copyWith(
                          color: AppColors.primaryGreen,
                          fontSize: 14,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: AppSizes.p16),

                      // Description Text
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: AppSizes.p24),
                        child: Text(
                          'The Balochistan Youth Resource Center (BYRC) is a hub for youth development, providing resources, training and support to help young people in Balochistan achieve their full potential.',
                          textAlign: TextAlign.center,
                          style: AppFonts.welcomeLabel.copyWith(
                            color: Colors.black.withOpacity(0.7),
                            fontSize: 10,
                            height: 1.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const Spacer(),

                  // Get Started Button
                  ElevatedButton(
                    onPressed: () async {
                      await AppStateService.instance.setOnboardingDone(true);
                      if (!context.mounted) return;
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(
                          builder: (context) => const SignInView(),
                        ),
                      );
                    },
                    style: AppButtons.primaryElevated.copyWith(
                      minimumSize: WidgetStateProperty.all(const Size(150, 48)),
                      shape: WidgetStateProperty.all(
                        RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Get Start',
                          style: AppFonts.metricValue.copyWith(fontSize: 16, color: Colors.white),
                        ),
                        const SizedBox(width: AppSizes.p12),
                        const Icon(Icons.arrow_forward, size: 18, color: Colors.white),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSizes.p48),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
