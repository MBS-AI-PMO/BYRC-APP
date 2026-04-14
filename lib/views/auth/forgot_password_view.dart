import 'package:flutter/material.dart';
import '../../utils/app_fonts.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_sizes.dart';
import 'widgets/auth_layout.dart';
import 'widgets/auth_text_field.dart';
import 'reset_password_view.dart';

class ForgotPasswordView extends StatelessWidget {
  const ForgotPasswordView({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      title: 'Forget Password',
      subTitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                "Go back to ",
                style: AppFonts.welcomeLabel,
              ),
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Text(
                  'Sign In',
                  style: AppFonts.welcomeLabel.copyWith(
                    color: Colors.blue,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              const Text(
                "Don't have account? ",
                style: AppFonts.welcomeLabel,
              ),
              GestureDetector(
                onTap: () {
                  // Navigate to SignUp or similar
                },
                child: Text(
                  'Create Account',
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
      child: Column(
        children: [
          const AuthTextField(
            hintText: 'Email address',
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: AppSizes.p40),
          
          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ResetPasswordView()),
              );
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
          
          const SizedBox(height: AppSizes.p48),
          const Center(child: Text('or', style: AppFonts.welcomeLabel)),
        ],
      ),
    );
  }
}
