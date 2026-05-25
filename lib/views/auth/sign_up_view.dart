import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../utils/app_fonts.dart';
import '../../core/storage/verification_email_storage.dart';
import '../../utils/auth_flow_helper.dart';
import '../../utils/network_helper.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_sizes.dart';
import '../../utils/form_validators.dart';
import '../../utils/app_toast.dart';
import '../../providers/auth_provider.dart';
import '../main/main_view.dart';
import 'widgets/auth_layout.dart';
import 'widgets/auth_text_field.dart';
import 'widgets/auth_primary_button.dart';
import 'widgets/validation_hint_banner.dart';
import 'email_verification_view.dart';

class SignUpView extends StatefulWidget {
  const SignUpView({super.key});

  @override
  State<SignUpView> createState() => _SignUpViewState();
}

class _SignUpViewState extends State<SignUpView> {
  bool _agreeToTerms = false;
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _cnicController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  String? _nameError;
  String? _emailError;
  String? _cnicError;
  String? _phoneError;
  String? _passwordError;
  String? _confirmPasswordError;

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
    _nameController.dispose();
    _emailController.dispose();
    _cnicController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  bool _validateForm() {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final cnic = _cnicController.text.trim();
    final contact = _phoneController.text.trim();
    final password = _passwordController.text;
    final confirmPassword = _confirmPasswordController.text;

    setState(() {
      _nameError = FormValidators.required(name, fieldName: 'Full name');
      _emailError = FormValidators.email(email);
      _cnicError = FormValidators.balochistanCnic(cnic);
      _phoneError = FormValidators.pakistanPhone(contact);
      _passwordError = FormValidators.password(password);
      _confirmPasswordError = FormValidators.confirmPassword(password, confirmPassword);
    });

    return _nameError == null &&
        _emailError == null &&
        _cnicError == null &&
        _phoneError == null &&
        _passwordError == null &&
        _confirmPasswordError == null;
  }

  Future<void> _handleSignUp() async {
    if (!_validateForm()) {
      HapticFeedback.mediumImpact();
      AppToast.error(context, 'Please fix the highlighted fields below.');
      return;
    }

    if (!_agreeToTerms) {
      HapticFeedback.mediumImpact();
      AppToast.error(context, 'Please agree to the Terms of Service to continue.');
      return;
    }

    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final cnic = FormValidators.digitsOnly(_cnicController.text);
    final normalizedContact = _phoneController.text.trim().replaceAll(RegExp(r'\s+'), '');
    final password = _passwordController.text;
    final confirmPassword = _confirmPasswordController.text;

    if (!await NetworkHelper.hasInternetConnection()) {
      if (!mounted) return;
      AppToast.error(context, 'No internet. Turn on Wi‑Fi or mobile data.');
      return;
    }

    try {
      final response = await context.read<AuthProvider>().register(
            await AuthFlowHelper.registerPayload(
              name: name,
              email: email,
              cnic: cnic,
              contact: normalizedContact,
              password: password,
              passwordConfirmation: confirmPassword,
            ),
          );

      if (!mounted) return;

      await VerificationEmailStorage.save(email);

      final message = AuthFlowHelper.messageFromResponse(response);
      AppToast.success(
        context,
        message.isNotEmpty ? message : AuthFlowHelper.registerSuccessMessage,
      );

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => EmailVerificationView(email: email),
        ),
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
      title: 'Create account',
      subTitle: Row(
        children: [
          const Text('Already have account? ', style: AppFonts.welcomeLabel),
          GestureDetector(
            onTap: () => Navigator.pop(context),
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
          const ValidationHintBanner(
            message:
                'Use your Balochistan CNIC (13 digits, starts with 5) and a Pakistani mobile number.',
          ),
          const SizedBox(height: AppSizes.p20),
          AuthTextField(
            hintText: 'Full Name',
            controller: _nameController,
            isError: _nameError != null,
            errorText: _nameError,
          ),
          const SizedBox(height: AppSizes.p20),
          AuthTextField(
            hintText: 'CNIC number',
            controller: _cnicController,
            keyboardType: TextInputType.number,
            maxLength: 13,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(13),
            ],
            isError: _cnicError != null,
            errorText: _cnicError,
            helperText: 'Example: 5123456789012',
          ),
          const SizedBox(height: AppSizes.p20),
          AuthTextField(
            hintText: 'Phone number',
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            isError: _phoneError != null,
            errorText: _phoneError,
            helperText: '03XXXXXXXXX or +923XXXXXXXXX',
          ),
          const SizedBox(height: AppSizes.p20),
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
            helperText: 'Min 8 characters with upper, lower, number & symbol',
          ),
          const SizedBox(height: AppSizes.p20),
          AuthTextField(
            hintText: 'Confirm password',
            isPassword: true,
            controller: _confirmPasswordController,
            isError: _confirmPasswordError != null,
            errorText: _confirmPasswordError,
          ),
          const SizedBox(height: AppSizes.p20),
          Row(
            children: [
              SizedBox(
                height: 24,
                width: 24,
                child: Checkbox(
                  value: _agreeToTerms,
                  activeColor: AppColors.primaryGreen,
                  onChanged: (val) => setState(() => _agreeToTerms = val ?? false),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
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
                        text: 'Terms of Service',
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
          AuthPrimaryButton(
            label: 'Create account',
            isLoading: authProvider.isLoading,
            onPressed: _handleSignUp,
          ),
          const SizedBox(height: AppSizes.p24),
          Center(
            child: Column(
              children: [
                const Text('or', style: AppFonts.welcomeLabel),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('Already have an account? ', style: AppFonts.welcomeLabel),
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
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
