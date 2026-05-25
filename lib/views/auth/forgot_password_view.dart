import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../utils/app_fonts.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_sizes.dart';
import '../../utils/auth_flow_helper.dart';
import '../../utils/form_validators.dart';
import '../../utils/app_toast.dart';
import '../../utils/network_helper.dart';
import '../../providers/auth_provider.dart';
import '../main/main_view.dart';
import 'widgets/auth_layout.dart';
import 'widgets/auth_text_field.dart';
import 'widgets/auth_primary_button.dart';
import 'sign_up_view.dart';
import 'reset_password_view.dart';

/// Forgot password — same as website `Forget1.jsx` (`POST /forgot-password` with email).
class ForgotPasswordView extends StatefulWidget {
  const ForgotPasswordView({super.key});

  @override
  State<ForgotPasswordView> createState() => _ForgotPasswordViewState();
}

class _ForgotPasswordViewState extends State<ForgotPasswordView> {
  final TextEditingController _emailController = TextEditingController();
  String? _emailError;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (context.read<AuthProvider>().isLoggedIn) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const MainView()),
          (route) => false,
        );
      }
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _handleForgotPassword() async {
    final email = _emailController.text.trim();
    final error = FormValidators.email(email);
    setState(() => _emailError = error);

    if (error != null) {
      HapticFeedback.mediumImpact();
      return;
    }

    if (!await NetworkHelper.hasInternetConnection()) {
      if (!mounted) return;
      AppToast.error(context, 'No internet. Turn on Wi‑Fi or mobile data.');
      return;
    }

    try {
      final response = await context.read<AuthProvider>().forgotPassword(
            await AuthFlowHelper.forgotPasswordPayload(email),
          );
      if (!mounted) return;

      final message = AuthFlowHelper.messageFromResponse(response);
      AppToast.success(
        context,
        message.isNotEmpty ? message : AuthFlowHelper.resetCodeSentMessage,
      );

      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => ResetPasswordView(email: email)),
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
      title: 'Forget Password',
      subTitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Enter your registered email address. A 6-digit reset code will be sent to your email (not SMS).',
            style: AppFonts.welcomeLabel.copyWith(
              color: AppColors.textSecondary,
              fontSize: 13,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Text('Go back to ', style: AppFonts.welcomeLabel),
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
              const Text("Don't have account? ", style: AppFonts.welcomeLabel),
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SignUpView()),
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
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AuthTextField(
            hintText: 'Email Address',
            keyboardType: TextInputType.emailAddress,
            controller: _emailController,
            prefixIcon: Icons.email_outlined,
            isError: _emailError != null,
            errorText: _emailError,
          ),
          const SizedBox(height: AppSizes.p40),
          AuthPrimaryButton(
            label: 'Send reset code',
            isLoading: authProvider.isLoading,
            onPressed: _handleForgotPassword,
          ),
        ],
      ),
    );
  }
}
