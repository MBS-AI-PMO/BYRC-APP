import 'package:flutter/material.dart';
import '../../utils/app_fonts.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_sizes.dart';
import '../main/main_view.dart';
import 'widgets/auth_layout.dart';
import 'widgets/auth_text_field.dart';
import 'sign_up_view.dart';
import 'forgot_password_view.dart';

class SignInView extends StatefulWidget {
  const SignInView({super.key});

  @override
  State<SignInView> createState() => _SignInViewState();
}

class _SignInViewState extends State<SignInView> {
  bool _rememberMe = false;

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      title: 'Sign in',
      subTitle: Row(
        children: [
          const Text(
            "Don't have account? ",
            style: AppFonts.welcomeLabel,
          ),
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SignUpView()),
              );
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
      child: Column(
        children: [
          const AuthTextField(
            hintText: 'Email address',
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: AppSizes.p20),
          const AuthTextField(
            hintText: 'Password',
            isPassword: true,
          ),
          const SizedBox(height: AppSizes.p16),
          
          // Remember Me & Forgot Password
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  SizedBox(
                    height: 24,
                    width: 24,
                    child: Checkbox(
                      value: _rememberMe,
                      onChanged: (val) {
                        setState(() {
                          _rememberMe = val ?? false;
                        });
                      },
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Remember Me',
                    style: AppFonts.welcomeLabel,
                  ),
                ],
              ),
              GestureDetector(
                onTap: () {
                   Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const ForgotPasswordView()),
                  );
                },
                child: Text(
                  'Forget password',
                  style: AppFonts.welcomeLabel.copyWith(color: Colors.blue),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: AppSizes.p40),
          
          // Sign In Button
          ElevatedButton(
            onPressed: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const MainView()),
                (route) => false,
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
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Sign In',
                  style: AppFonts.metricValue.copyWith(color: Colors.white),
                ),
                const SizedBox(width: 12),
                const Icon(Icons.arrow_forward, size: 20),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
