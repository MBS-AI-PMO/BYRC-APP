import 'package:flutter/material.dart';
import '../../utils/app_fonts.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_sizes.dart';
import 'widgets/auth_layout.dart';
import 'widgets/auth_text_field.dart';

class EmailVerificationView extends StatelessWidget {
  const EmailVerificationView({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      title: 'Email Verification',
      subTitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "We've sent an verification to",
            style: AppFonts.welcomeLabel,
          ),
          Text(
            "emailaddress@gmail.com to verify you email address and activate your account.",
            style: AppFonts.welcomeLabel.copyWith(color: AppColors.textSecondary, height: 1.4),
          ),
        ],
      ),
      child: Column(
        children: [
          const AuthTextField(
            hintText: 'Verification Code',
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: AppSizes.p40),
          
          ElevatedButton(
            onPressed: () {
              // For demonstration, navigate back to Sign In
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryGreen,
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 56),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Verify My Account',
                  style: AppFonts.metricValue,
                ),
                SizedBox(width: 12),
                Icon(Icons.arrow_forward, size: 20),
              ],
            ),
          ),
          
          const SizedBox(height: AppSizes.p24),
          
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                "Didn't receive any code? ",
                style: AppFonts.welcomeLabel,
              ),
              GestureDetector(
                onTap: () {},
                child: Text(
                  'Resends',
                  style: AppFonts.welcomeLabel.copyWith(
                    color: Colors.blue,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
