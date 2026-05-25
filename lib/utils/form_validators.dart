/// Friendly validation messages for forms (no raw API / regex jargon).
class FormValidators {
  FormValidators._();

  static String digitsOnly(String value) => value.replaceAll(RegExp(r'\D'), '');

  static String? required(String? value, {String fieldName = 'This field'}) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  static String? email(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Email is required';
    if (!v.contains('@') || !v.contains('.') || v.length < 5) {
      return 'Enter a valid email address';
    }
    return null;
  }

  /// Balochistan CNIC: 13 digits, starts with 5 (matches backend).
  static String? balochistanCnic(String? value) {
    final c = digitsOnly(value ?? '');
    if (c.isEmpty) return 'CNIC is required';
    if (c.length != 13) return 'CNIC must be exactly 13 digits';
    if (!c.startsWith('5')) {
      return 'Enter a valid Balochistan CNIC (13 digits starting with 5)';
    }
    return null;
  }

  static String? pakistanPhone(String? value) {
    final contact = (value ?? '').replaceAll(RegExp(r'\s+'), '');
    if (contact.isEmpty) return 'Phone number is required';
    final pattern = RegExp(r'^(\+92\d{10}|0\d{10})$');
    if (!pattern.hasMatch(contact)) {
      return 'Use format 03XX XXXXXXX or +92 3XX XXXXXXX';
    }
    return null;
  }

  static String? password(String? value) {
    final p = value ?? '';
    if (p.isEmpty) return 'Password is required';
    if (p.length < 8) return 'Password must be at least 8 characters';
    if (!RegExp(r'[a-z]').hasMatch(p)) return 'Add at least one lowercase letter';
    if (!RegExp(r'[A-Z]').hasMatch(p)) return 'Add at least one uppercase letter';
    if (!RegExp(r'\d').hasMatch(p)) return 'Add at least one number';
    if (!RegExp(r'[^A-Za-z0-9]').hasMatch(p)) {
      return 'Add at least one special character (!@#\$ etc.)';
    }
    return null;
  }

  static String? confirmPassword(String? password, String? confirm) {
    if (confirm == null || confirm.isEmpty) return 'Please confirm your password';
    if (password != confirm) return 'Passwords do not match';
    return null;
  }

  static String? verificationCode(String? value) {
    final c = digitsOnly(value ?? '');
    if (c.isEmpty) return 'Enter the 6-digit code from your email';
    if (c.length != 6) return 'Verification code must be 6 digits';
    return null;
  }
}
