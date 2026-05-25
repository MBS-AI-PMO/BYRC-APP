import 'package:shared_preferences/shared_preferences.dart';

/// Same as website `localStorage.verification_email`.
class VerificationEmailStorage {
  static const _key = 'verification_email';

  static Future<void> save(String email) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, email.trim());
  }

  static Future<String?> read() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_key);
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
