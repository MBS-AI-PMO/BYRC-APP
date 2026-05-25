import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../utils/app_fonts.dart';
import '../../utils/auth_flow_helper.dart';
import '../../utils/network_helper.dart';
import '../../utils/app_sizes.dart';
import '../../utils/form_validators.dart';
import '../../utils/app_toast.dart';
import '../../providers/auth_provider.dart';
import '../main/main_view.dart';
import 'widgets/auth_layout.dart';
import 'widgets/auth_text_field.dart';
import 'widgets/auth_primary_button.dart';
import 'sign_up_view.dart';
import 'forgot_password_view.dart';

class SignInView extends StatefulWidget {
  const SignInView({super.key});

  @override
  State<SignInView> createState() => _SignInViewState();
}

class _SignInViewState extends State<SignInView> {
  bool _rememberMe = false;
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  String? _emailError;
  String? _passwordError;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _redirectIfLoggedIn();
    });
  }

  void _redirectIfLoggedIn() {
    if (!mounted) return;
    final authProvider = context.read<AuthProvider>();
    if (authProvider.isLoggedIn) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const MainView()),
        (route) => false,
      );
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleSignIn() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    setState(() {
      _emailError = FormValidators.email(email);
      _passwordError = password.isEmpty ? 'Password is required' : null;
    });

    if (_emailError != null || _passwordError != null) {
      HapticFeedback.mediumImpact();
      AppToast.error(context, 'Please enter your email and password.');
      return;
    }

    if (!await NetworkHelper.hasInternetConnection()) {
      if (!mounted) return;
      AppToast.error(context, 'No internet. Turn on Wi‑Fi or mobile data.');
      return;
    }

    try {
      await context.read<AuthProvider>().login(
            await AuthFlowHelper.loginPayload(
              email: email,
              password: password,
            ),
          );

      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const MainView()),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;
      AppToast.fromException(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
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
          AuthTextField(
            hintText: 'Email address',
            keyboardType: TextInputType.emailAddress,
            controller: _emailController,
            isError: _emailError != null,
            errorText: _emailError,
          ),
          const SizedBox(height: AppSizes.p20),
          AuthTextField(
            hintText: 'Password',
            isPassword: true,
            controller: _passwordController,
            isError: _passwordError != null,
            errorText: _passwordError,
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
          
          AuthPrimaryButton(
            label: 'Sign in',
            isLoading: authProvider.isLoading,
            onPressed: _handleSignIn,
          ),
        ],
      ),
    );
  }
}
