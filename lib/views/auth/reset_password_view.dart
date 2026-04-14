import 'package:flutter/material.dart';
import '../../utils/app_fonts.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_sizes.dart';
import 'widgets/auth_layout.dart';
import 'widgets/auth_text_field.dart';

class ResetPasswordView extends StatelessWidget {
  const ResetPasswordView({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      title: 'Reset Password',
      subTitle: const Text(
        "Please create your new Password",
        style: AppFonts.welcomeLabel,
      ),
      child: Column(
        children: [
          const AuthTextField(
            hintText: 'New Password',
            isPassword: true,
          ),
          const SizedBox(height: AppSizes.p20),
          const AuthTextField(
            hintText: 'Confirm Password',
            isPassword: true,
          ),
          const SizedBox(height: AppSizes.p40),
          
          ElevatedButton(
            onPressed: () {
              // Navigate back to Sign In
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
                  'Reset Password',
                  style: AppFonts.metricValue,
                ),
                SizedBox(width: 12),
                Icon(Icons.arrow_forward, size: 20),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
