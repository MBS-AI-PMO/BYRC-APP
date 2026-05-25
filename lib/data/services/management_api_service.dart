import '../../core/network/api_client.dart';
import '../../core/network/api_endpoints.dart';

class ManagementApiService {
  ManagementApiService({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  // Roles & permissions
  Future<Map<String, dynamic>> getRolePermissions() async => _asMap(await _client.get(ApiEndpoints.rolePermissions, withAuth: true));
  Future<Map<String, dynamic>> getRolePermissionsAll() async => _asMap(await _client.get(ApiEndpoints.rolePermissionsGetAll, withAuth: true));
  Future<Map<String, dynamic>> createRolePermission(Map<String, dynamic> payload) async => _asMap(await _client.post(ApiEndpoints.rolePermissions, body: payload, withAuth: true));
  Future<Map<String, dynamic>> updateRolePermission(String id, Map<String, dynamic> payload) async => _asMap(await _client.put(ApiEndpoints.rolePermissionDetails(id), body: payload, withAuth: true));
  Future<Map<String, dynamic>> deleteRolePermission(String id) async => _asMap(await _client.delete(ApiEndpoints.rolePermissionDetails(id), withAuth: true));

  // Provinces & districts management
  Future<Map<String, dynamic>> getProvincesDistricts() async => _asMap(await _client.get(ApiEndpoints.provincesDistricts, withAuth: true));
  Future<Map<String, dynamic>> getProvinceDetails(String id) async => _asMap(await _client.get(ApiEndpoints.provinceManagementDetails(id), withAuth: true));
  Future<Map<String, dynamic>> createProvince(Map<String, dynamic> payload) async => _asMap(await _client.post(ApiEndpoints.createProvince, body: payload, withAuth: true));
  Future<Map<String, dynamic>> updateProvince(String id, Map<String, dynamic> payload) async => _asMap(await _client.put(ApiEndpoints.updateProvince(id), body: payload, withAuth: true));
  Future<Map<String, dynamic>> deleteProvince(String id) async => _asMap(await _client.delete(ApiEndpoints.deleteProvince(id), withAuth: true));
  Future<Map<String, dynamic>> createDistrict(Map<String, dynamic> payload) async => _asMap(await _client.post(ApiEndpoints.createDistrict, body: payload, withAuth: true));
  Future<Map<String, dynamic>> updateDistrict(String id, Map<String, dynamic> payload) async => _asMap(await _client.put(ApiEndpoints.updateDistrict(id), body: payload, withAuth: true));
  Future<Map<String, dynamic>> deleteDistrict(String id) async => _asMap(await _client.delete(ApiEndpoints.deleteDistrict(id), withAuth: true));

  Map<String, dynamic> _asMap(dynamic data) => (data as Map).cast<String, dynamic>();
}
