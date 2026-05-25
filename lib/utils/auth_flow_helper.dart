import '../services/recaptcha_v3_service.dart';

/// Payload helpers aligned with website auth (`Sign.jsx`, `Forget1.jsx`, `Reset1.jsx`).
class AuthFlowHelper {
  AuthFlowHelper._();

  static const String resetCodeSentMessage =
      'Password reset code sent to your email. Please check your inbox.';

  static const String registerSuccessMessage =
      'Registration successful! Please check your email for the verification code to verify your account before logging in.';

  static const String verificationResentMessage =
      'Verification code sent. Please check your inbox.';

  static Future<String> _recaptchaToken(String action) {
    return RecaptchaV3Service.instance.getToken(action);
  }

  static Future<Map<String, dynamic>> loginPayload({
    required String email,
    required String password,
  }) async =>
      {
        'email': email.trim(),
        'password': password,
        'recaptcha_token': await _recaptchaToken('login'),
      };

  static Future<Map<String, dynamic>> registerPayload({
    required String name,
    required String email,
    required String cnic,
    required String contact,
    required String password,
    required String passwordConfirmation,
  }) async =>
      {
        'name': name,
        'email': email.trim(),
        'cnic': cnic,
        'contact': contact,
        'password': password,
        'password_confirmation': passwordConfirmation,
        'recaptcha_token': await _recaptchaToken('register'),
      };

  static Future<Map<String, dynamic>> forgotPasswordPayload(String email) async =>
      {
        'email': email.trim(),
        'recaptcha_token': await _recaptchaToken('forgot_password'),
      };

  static Future<Map<String, dynamic>> resendResetCodePayload(String email) async =>
      {
        'email': email.trim(),
        'recaptcha_token': await _recaptchaToken('resend_reset_code'),
      };

  static Future<Map<String, dynamic>> resetPasswordPayload({
    required String email,
    required String code,
    required String password,
    required String passwordConfirmation,
  }) async =>
      {
        'email': email.trim(),
        'code': code.trim(),
        'password': password,
        'password_confirmation': passwordConfirmation,
        'recaptcha_token': await _recaptchaToken('reset_password'),
      };

  static String messageFromResponse(Map<String, dynamic>? response) {
    if (response == null) return '';
    final message = response['message']?.toString().trim();
    if (message != null && message.isNotEmpty) return message;
    return '';
  }

  static bool isValidEmail(String email) {
    final value = email.trim();
    return value.contains('@') && value.contains('.') && value.length >= 5;
  }
}
