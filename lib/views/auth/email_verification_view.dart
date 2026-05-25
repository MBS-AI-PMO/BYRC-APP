import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/storage/verification_email_storage.dart';
import '../../utils/app_fonts.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_sizes.dart';
import '../../utils/form_validators.dart';
import '../../utils/auth_flow_helper.dart';
import '../../utils/app_toast.dart';
import '../../providers/auth_provider.dart';
import '../main/main_view.dart';
import 'sign_in_view.dart';
import 'widgets/auth_layout.dart';
import 'widgets/auth_primary_button.dart';
import 'widgets/validation_hint_banner.dart';
import 'widgets/verification_code_input.dart';

/// Same flow as website `VerifyEmail.jsx` — `POST /verify-code`, `POST /resend-verification-code`.
class EmailVerificationView extends StatefulWidget {
  final String email;

  const EmailVerificationView({super.key, required this.email});

  @override
  State<EmailVerificationView> createState() => _EmailVerificationViewState();
}

class _EmailVerificationViewState extends State<EmailVerificationView> {
  final GlobalKey<VerificationCodeInputState> _codeInputKey = GlobalKey();
  String _code = '';
  String? _codeError;
  bool _resending = false;
  late String _email;

  @override
  void initState() {
    super.initState();
    _email = widget.email.trim();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      if (context.read<AuthProvider>().isLoggedIn) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const MainView()),
          (route) => false,
        );
        return;
      }
      if (_email.isEmpty) {
        final stored = await VerificationEmailStorage.read();
        if (stored != null && stored.isNotEmpty && mounted) {
          setState(() => _email = stored);
        } else if (mounted) {
          AppToast.error(context, 'Please register first or sign in.');
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const SignInView()),
          );
        }
      }
    });
  }

  Future<void> _handleVerify() async {
    final error = FormValidators.verificationCode(_code);
    setState(() => _codeError = error);

    if (error != null) {
      HapticFeedback.mediumImpact();
      AppToast.error(context, error);
      return;
    }

    if (_email.isEmpty) {
      AppToast.error(context, 'Email address is missing. Please register again.');
      return;
    }

    try {
      final response = await context.read<AuthProvider>().verifyCode({
        'email': _email,
        'code': _code,
      });
      if (!mounted) return;

      if (response['verified'] != true) return;

      final message = AuthFlowHelper.messageFromResponse(response);
      await VerificationEmailStorage.clear();
      if (!mounted) return;
      AppToast.success(
        context,
        message.isNotEmpty
            ? message
            : 'Your email has been verified. You can now log in.',
      );
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const SignInView()),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;
      AppToast.fromException(context, e);
      setState(() {
        _code = '';
        _codeError = null;
      });
      _codeInputKey.currentState?.clear();
    }
  }

  Future<void> _handleResend() async {
    if (_email.isEmpty) {
      AppToast.error(context, 'Email address is missing.');
      return;
    }

    setState(() => _resending = true);
    try {
      final response = await context.read<AuthProvider>().resendVerificationCode({
        'email': _email,
      });
      if (!mounted) return;
      final message = AuthFlowHelper.messageFromResponse(response);
      AppToast.success(
        context,
        message.isNotEmpty ? message : AuthFlowHelper.verificationResentMessage,
      );
      setState(() {
        _code = '';
        _codeError = null;
      });
      _codeInputKey.currentState?.clear();
    } catch (e) {
      if (!mounted) return;
      AppToast.fromException(context, e);
    } finally {
      if (mounted) setState(() => _resending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final busy = authProvider.isLoading || _resending;

    return AuthLayout(
      title: 'Account verification',
      subTitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Enter the 6-digit code sent to',
            style: AppFonts.welcomeLabel,
          ),
          const SizedBox(height: 4),
          Text(
            _email.isNotEmpty ? _email : 'your email',
            style: AppFonts.welcomeLabel.copyWith(
              color: AppColors.primaryGreen,
              fontWeight: FontWeight.w600,
              height: 1.4,
            ),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const ValidationHintBanner(
            message:
                'Check your inbox and spam folder. The code was sent when you registered — tap Resend if you need a new one.',
            icon: Icons.mark_email_read_outlined,
          ),
          const SizedBox(height: AppSizes.p24),
          Text(
            'Verification code',
            style: AppFonts.welcomeLabel.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          VerificationCodeInput(
            key: _codeInputKey,
            enabled: !busy,
            onChanged: (value) => setState(() {
              _code = value;
              _codeError = null;
            }),
          ),
          if (_codeError != null) ...[
            const SizedBox(height: 8),
            Text(
              _codeError!,
              style: AppFonts.welcomeLabel.copyWith(
                color: const Color(0xFFB91C1C),
                fontSize: 12,
              ),
            ),
          ],
          const SizedBox(height: AppSizes.p32),
          AuthPrimaryButton(
            label: authProvider.isLoading ? 'Verifying...' : 'Verify account',
            isLoading: authProvider.isLoading,
            onPressed: busy ? null : _handleVerify,
          ),
          const SizedBox(height: AppSizes.p24),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text("Didn't receive the code? ", style: AppFonts.welcomeLabel),
              GestureDetector(
                onTap: busy ? null : _handleResend,
                child: Text(
                  _resending ? 'Sending...' : 'Resend code',
                  style: AppFonts.welcomeLabel.copyWith(
                    color: AppColors.primaryBlue,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.p16),
          TextButton(
            onPressed: busy
                ? null
                : () {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (_) => const SignInView()),
                      (route) => false,
                    );
                  },
            child: const Text('Go to sign in'),
          ),
        ],
      ),
    );
  }
}
