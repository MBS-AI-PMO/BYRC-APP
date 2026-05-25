import '../../core/network/api_client.dart';
import '../../core/network/api_endpoints.dart';

class AdminApiService {
  AdminApiService({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  // Positions
  Future<Map<String, dynamic>> getPositions() async => _asMap(await _client.get(ApiEndpoints.positions, withAuth: true));
  Future<Map<String, dynamic>> createPosition(Map<String, dynamic> payload) async => _asMap(await _client.post(ApiEndpoints.positions, body: payload, withAuth: true));
  Future<Map<String, dynamic>> getPosition(String id) async => _asMap(await _client.get(ApiEndpoints.positionDetails(id), withAuth: true));
  Future<Map<String, dynamic>> updatePosition(String id, Map<String, dynamic> payload) async => _asMap(await _client.put(ApiEndpoints.positionDetails(id), body: payload, withAuth: true));
  Future<Map<String, dynamic>> deletePosition(String id) async => _asMap(await _client.delete(ApiEndpoints.positionDetails(id), withAuth: true));

  // Users
  Future<Map<String, dynamic>> getUsers() async => _asMap(await _client.get(ApiEndpoints.users, withAuth: true));
  Future<Map<String, dynamic>> addUser(Map<String, dynamic> payload) async => _asMap(await _client.post(ApiEndpoints.addUser, body: payload, withAuth: true));
  Future<Map<String, dynamic>> updateUser(String id, Map<String, dynamic> payload) async => _asMap(await _client.put(ApiEndpoints.updateUser(id), body: payload, withAuth: true));
  Future<Map<String, dynamic>> deleteUser(String id) async => _asMap(await _client.delete(ApiEndpoints.destroyUser(id), withAuth: true));

  // Mobile app credentials
  Future<Map<String, dynamic>> getMobileAppCredentials() async => _asMap(await _client.get(ApiEndpoints.mobileAppCredentials, withAuth: true));
  Future<Map<String, dynamic>> generateMobileAppCredential(Map<String, dynamic> payload) async => _asMap(await _client.post(ApiEndpoints.generateMobileAppCredentials, body: payload, withAuth: true));
  Future<Map<String, dynamic>> toggleMobileAppCredential(String id) async => _asMap(await _client.patch(ApiEndpoints.toggleMobileAppCredential(id), withAuth: true));
  Future<Map<String, dynamic>> deleteMobileAppCredential(String id) async => _asMap(await _client.delete(ApiEndpoints.deleteMobileAppCredential(id), withAuth: true));

  Map<String, dynamic> _asMap(dynamic data) => (data as Map).cast<String, dynamic>();
}
