import '../../core/network/api_client.dart';
import '../../core/network/api_endpoints.dart';

class AuthApiService {
  AuthApiService({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<Map<String, dynamic>> loginMobile(Map<String, dynamic> payload) async {
    final data = await _client.post(ApiEndpoints.mobileLogin, body: payload);
    return _asMap(data);
  }

  /// Same endpoint as website (`POST /register`).
  Future<Map<String, dynamic>> registerMobile(Map<String, dynamic> payload) async {
    final data = await _client.post(ApiEndpoints.register, body: payload);
    return _asMap(data);
  }

  Future<Map<String, dynamic>> resendVerificationCode(Map<String, dynamic> payload) async {
    final data = await _client.post(ApiEndpoints.resendVerificationCode, body: payload);
    return _asMap(data);
  }

  Future<Map<String, dynamic>> verifyCode(Map<String, dynamic> payload) async {
    final data = await _client.post(ApiEndpoints.verifyCode, body: payload);
    return _asMap(data);
  }

  Future<Map<String, dynamic>> forgotPassword(Map<String, dynamic> payload) async {
    final data = await _client.post(ApiEndpoints.forgotPassword, body: payload);
    return _asMap(data);
  }

  Future<Map<String, dynamic>> resetPassword(Map<String, dynamic> payload) async {
    final data = await _client.post(ApiEndpoints.resetPassword, body: payload);
    return _asMap(data);
  }

  Future<Map<String, dynamic>> resendResetCode(Map<String, dynamic> payload) async {
    final data = await _client.post(ApiEndpoints.resendResetCode, body: payload);
    return _asMap(data);
  }

  Future<Map<String, dynamic>> logout() async {
    final data = await _client.post(ApiEndpoints.logout, withAuth: true);
    return _asMap(data);
  }

  Future<Map<String, dynamic>> changePassword(Map<String, dynamic> payload) async {
    final data = await _client.post(
      ApiEndpoints.changePassword,
      body: payload,
      withAuth: true,
    );
    return _asMap(data);
  }

  Map<String, dynamic> _asMap(dynamic data) => (data as Map).cast<String, dynamic>();
}
