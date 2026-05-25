import '../../core/network/api_client.dart';
import '../../core/network/api_endpoints.dart';

class PreferenceApiService {
  PreferenceApiService({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<Map<String, dynamic>> getEmailPreferences() async {
    final data = await _client.get(ApiEndpoints.emailPreferences, withAuth: true);
    return _asMap(data);
  }

  Future<Map<String, dynamic>> saveEmailPreferences(Map<String, dynamic> payload) async {
    final data = await _client.post(
      ApiEndpoints.saveEmailPreferences,
      body: payload,
      withAuth: true,
    );
    return _asMap(data);
  }

  Future<Map<String, dynamic>> getUserPermissions() async {
    final data = await _client.get(ApiEndpoints.userPermissions, withAuth: true);
    return _asMap(data);
  }

  Map<String, dynamic> _asMap(dynamic data) => (data as Map).cast<String, dynamic>();
}
