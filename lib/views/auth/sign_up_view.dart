import 'package:flutter/material.dart';
import '../../utils/app_fonts.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_sizes.dart';
import 'widgets/auth_layout.dart';
import 'widgets/auth_text_field.dart';
import 'email_verification_view.dart';
import 'sign_in_view.dart';

class SignUpView extends StatefulWidget {
  const SignUpView({super.key});

  @override
  State<SignUpView> createState() => _SignUpViewState();
}

class _SignUpViewState extends State<SignUpView> {
  bool _agreeToTerms = false;
  final _cnicController = TextEditingController();
  final _phoneController = TextEditingController();

  void _handleSignUp() {
    final cnic = _cnicController.text.trim();
    
    // Balochistan CNIC validation (typically starts with '5')
    if (cnic.isEmpty || !cnic.startsWith('5')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Registration is only open to Balochistan residents (CNIC must start with 5).'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (!_agreeToTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please agree to the Terms of Services.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const EmailVerificationView()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      title: 'Create account',
      subTitle: Row(
        children: [
          const Text(
            "Already have account? ",
            style: AppFonts.welcomeLabel,
          ),
          GestureDetector(
            onTap: () {
              Navigator.pop(context);
            },
            child: Text(
              'Log In',
              style: AppFonts.welcomeLabel.copyWith(
                color: AppColors.primaryBlue,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      child: Column(
        children: [
          const AuthTextField(hintText: 'Full Name'),
          const SizedBox(height: AppSizes.p20),
          const AuthTextField(hintText: 'Username'),
          const SizedBox(height: AppSizes.p20),
          AuthTextField(
            hintText: 'CNIC (Starts with 5)',
            controller: _cnicController,
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: AppSizes.p20),
          AuthTextField(
            hintText: 'Phone Number',
            controller: _phoneController,
            keyboardType: TextInputType.phone,
          ),
          const SizedBox(height: AppSizes.p20),
          const AuthTextField(
            hintText: 'Email address',
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: AppSizes.p20),
          const AuthTextField(
            hintText: 'Password',
            isPassword: true,
          ),
          const SizedBox(height: AppSizes.p20),
          const AuthTextField(
            hintText: 'Confirm Password',
            isPassword: true,
          ),
          const SizedBox(height: AppSizes.p20),
          
          // Terms & Conditions
          Row(
            children: [
              SizedBox(
                height: 24,
                width: 24,
                child: Checkbox(
                  value: _agreeToTerms,
                  onChanged: (val) {
                    setState(() {
                      _agreeToTerms = val ?? false;
                    });
                  },
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: RichText(
                  text: TextSpan(
                    style: AppFonts.welcomeLabel.copyWith(fontSize: 12),
                    children: [
                      const TextSpan(text: "I've read and agree with your "),
                      TextSpan(
                        text: 'Terms of Services',
                        style: AppFonts.welcomeLabel.copyWith(
                          color: AppColors.primaryBlue,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: AppSizes.p40),
          
          // Sign Up Button
          ElevatedButton(
            onPressed: _handleSignUp,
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
                  'Sign Up',
                  style: AppFonts.metricValue,
                ),
                SizedBox(width: 12),
                Icon(Icons.arrow_forward, size: 20),
              ],
            ),
          ),
          
          const SizedBox(height: AppSizes.p24),
          
          // Bottom Sign In Link
          Center(
            child: Column(
              children: [
                const Text('or', style: AppFonts.welcomeLabel),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      "Already have an account? Please ",
                      style: AppFonts.welcomeLabel,
                    ),
                    GestureDetector(
                      onTap: () {
                        Navigator.pop(context);
                      },
                      child: Text(
                        'Sign In',
                        style: AppFonts.welcomeLabel.copyWith(
                          color: AppColors.primaryBlue,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
