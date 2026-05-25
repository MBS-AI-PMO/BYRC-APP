import 'package:flutter/foundation.dart';

import '../core/storage/token_storage.dart';
import '../data/services/auth_api_service.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider({
    AuthApiService? authApiService,
    TokenStorage? tokenStorage,
  })  : _authApiService = authApiService ?? AuthApiService(),
        _tokenStorage = tokenStorage ?? TokenStorage();

  final AuthApiService _authApiService;
  final TokenStorage _tokenStorage;

  bool _isLoading = false;
  bool get isLoading => _isLoading;
  bool _isInitialized = false;
  bool get isInitialized => _isInitialized;

  String? _token;
  String? get token => _token;
  bool get isLoggedIn => _token != null && _token!.isNotEmpty;

  Future<void> init() async {
    _token = await _tokenStorage.getToken();
    _isInitialized = true;
    notifyListeners();
  }

  Future<Map<String, dynamic>> login(Map<String, dynamic> payload) async {
    _setLoading(true);
    try {
      final response = await _authApiService.loginMobile(payload);
      final maybeToken = response['token']?.toString();
      if (maybeToken != null && maybeToken.isNotEmpty) {
        _token = maybeToken;
        await _tokenStorage.saveToken(maybeToken);
      }
      return response;
    } finally {
      _setLoading(false);
    }
  }

  Future<Map<String, dynamic>> register(Map<String, dynamic> payload) async {
    _setLoading(true);
    try {
      return await _authApiService.registerMobile(payload);
    } finally {
      _setLoading(false);
    }
  }

  Future<Map<String, dynamic>> resendVerificationCode(Map<String, dynamic> payload) async {
    _setLoading(true);
    try {
      return await _authApiService.resendVerificationCode(payload);
    } finally {
      _setLoading(false);
    }
  }

  Future<Map<String, dynamic>> verifyCode(Map<String, dynamic> payload) async {
    _setLoading(true);
    try {
      return await _authApiService.verifyCode(payload);
    } finally {
      _setLoading(false);
    }
  }

  Future<Map<String, dynamic>> forgotPassword(Map<String, dynamic> payload) async {
    _setLoading(true);
    try {
      return await _authApiService.forgotPassword(payload);
    } finally {
      _setLoading(false);
    }
  }

  Future<Map<String, dynamic>> resetPassword(Map<String, dynamic> payload) async {
    _setLoading(true);
    try {
      return await _authApiService.resetPassword(payload);
    } finally {
      _setLoading(false);
    }
  }

  Future<Map<String, dynamic>> resendResetCode(Map<String, dynamic> payload) async {
    _setLoading(true);
    try {
      return await _authApiService.resendResetCode(payload);
    } finally {
      _setLoading(false);
    }
  }

  Future<void> logout() async {
    _setLoading(true);
    try {
      await _authApiService.logout();
    } catch (_) {
      // Ignore API errors and clear local auth anyway.
    } finally {
      _token = null;
      await _tokenStorage.clearToken();
      _setLoading(false);
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
