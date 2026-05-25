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
import 'sign_in_view.dart';
import 'widgets/auth_layout.dart';
import 'widgets/auth_text_field.dart';
import 'widgets/auth_primary_button.dart';

/// Reset password — same as website `Reset1.jsx` (`POST /reset-password`, email + 6-digit code).
class ResetPasswordView extends StatefulWidget {
  final String? email;

  const ResetPasswordView({super.key, this.email});

  @override
  State<ResetPasswordView> createState() => _ResetPasswordViewState();
}

class _ResetPasswordViewState extends State<ResetPasswordView> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _codeController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  String? _emailError;
  String? _codeError;
  String? _passwordError;
  String? _confirmPasswordError;

  @override
  void initState() {
    super.initState();
    _emailController.text = widget.email ?? '';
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
    _codeController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleReset() async {
    final email = _emailController.text.trim();
    final code = _codeController.text.trim();
    final password = _passwordController.text;
    final confirmPassword = _confirmPasswordController.text;

    setState(() {
      _emailError = FormValidators.email(email);
      _codeError = code.isEmpty
          ? 'Enter the 6-digit code from your email'
          : (code.length != 6 ? 'Reset code must be 6 digits' : null);
      _passwordError = FormValidators.password(password);
      _confirmPasswordError = FormValidators.confirmPassword(password, confirmPassword);
    });

    if (_emailError != null ||
        _codeError != null ||
        _passwordError != null ||
        _confirmPasswordError != null) {
      HapticFeedback.mediumImpact();
      AppToast.error(context, 'Please fix the highlighted fields below.');
      return;
    }

    if (!await NetworkHelper.hasInternetConnection()) {
      if (!mounted) return;
      AppToast.error(context, 'No internet. Turn on Wi‑Fi or mobile data.');
      return;
    }

    try {
      final response = await context.read<AuthProvider>().resetPassword(
            await AuthFlowHelper.resetPasswordPayload(
              email: email,
              code: code,
              password: password,
              passwordConfirmation: confirmPassword,
            ),
          );
      if (!mounted) return;

      final message = AuthFlowHelper.messageFromResponse(response);
      AppToast.success(
        context,
        message.isNotEmpty ? message : 'Password updated. You can sign in now.',
      );
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const SignInView()),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;
      AppToast.fromException(context, e);
    }
  }

  Future<void> _handleResendCode() async {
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
      final response = await context.read<AuthProvider>().resendResetCode(
            await AuthFlowHelper.resendResetCodePayload(email),
          );
      if (!mounted) return;
      final message = AuthFlowHelper.messageFromResponse(response);
      AppToast.success(
        context,
        message.isNotEmpty ? message : 'A new code has been sent to your email.',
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
      title: 'Reset Password',
      subTitle: Text(
        'Enter the reset code sent to your email and your new password.',
        style: AppFonts.welcomeLabel.copyWith(
          color: AppColors.textSecondary,
          fontSize: 13,
          height: 1.4,
        ),
      ),
      child: Column(
        children: [
          AuthTextField(
            hintText: 'Email Address',
            keyboardType: TextInputType.emailAddress,
            controller: _emailController,
            prefixIcon: Icons.email_outlined,
            isError: _emailError != null,
            errorText: _emailError,
          ),
          const SizedBox(height: AppSizes.p20),
          AuthTextField(
            hintText: 'Reset Code (6 digits)',
            keyboardType: TextInputType.number,
            controller: _codeController,
            prefixIcon: Icons.pin_outlined,
            maxLength: 6,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            isError: _codeError != null,
            errorText: _codeError,
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: GestureDetector(
              onTap: authProvider.isLoading ? null : _handleResendCode,
              child: Text(
                "Didn't receive code? Resend",
                style: AppFonts.welcomeLabel.copyWith(
                  color: Colors.blue,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSizes.p20),
          AuthTextField(
            hintText: 'New Password',
            isPassword: true,
            controller: _passwordController,
            isError: _passwordError != null,
            errorText: _passwordError,
          ),
          const SizedBox(height: AppSizes.p20),
          AuthTextField(
            hintText: 'Confirm Password',
            isPassword: true,
            controller: _confirmPasswordController,
            isError: _confirmPasswordError != null,
            errorText: _confirmPasswordError,
          ),
          const SizedBox(height: AppSizes.p40),
          AuthPrimaryButton(
            label: 'Reset password',
            isLoading: authProvider.isLoading,
            onPressed: _handleReset,
          ),
        ],
      ),
    );
  }
}
