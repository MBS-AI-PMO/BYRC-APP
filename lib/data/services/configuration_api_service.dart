import '../../core/network/api_client.dart';
import '../../core/network/api_endpoints.dart';

class ConfigurationApiService {
  ConfigurationApiService({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<Map<String, dynamic>> getEmailConfig() async => _asMap(await _client.get(ApiEndpoints.emailConfig, withAuth: true));
  Future<Map<String, dynamic>> saveEmailConfig(Map<String, dynamic> payload) async => _asMap(await _client.post(ApiEndpoints.saveEmailConfig, body: payload, withAuth: true));
  Future<Map<String, dynamic>> testEmailConfig(Map<String, dynamic> payload) async => _asMap(await _client.post(ApiEndpoints.testEmailConfig, body: payload, withAuth: true));

  Future<Map<String, dynamic>> getDocumentWatermark() async => _asMap(await _client.get(ApiEndpoints.documentWatermark, withAuth: true));
  Future<Map<String, dynamic>> saveDocumentWatermark(Map<String, dynamic> payload) async => _asMap(await _client.post(ApiEndpoints.saveDocumentWatermark, body: payload, withAuth: true));

  Future<Map<String, dynamic>> getContactInfo() async => _asMap(await _client.get(ApiEndpoints.contactInfo, withAuth: true));
  Future<Map<String, dynamic>> saveContactInfo(Map<String, dynamic> payload) async => _asMap(await _client.post(ApiEndpoints.saveContactInfo, body: payload, withAuth: true));

  Future<Map<String, dynamic>> getSuccessStories() async => _asMap(await _client.get(ApiEndpoints.successStories, withAuth: true));
  Future<Map<String, dynamic>> createSuccessStory(Map<String, dynamic> payload) async => _asMap(await _client.post(ApiEndpoints.successStories, body: payload, withAuth: true));
  Future<Map<String, dynamic>> updateSuccessStory(String id, Map<String, dynamic> payload) async => _asMap(await _client.put(ApiEndpoints.updateSuccessStory(id), body: payload, withAuth: true));
  Future<Map<String, dynamic>> deleteSuccessStory(String id) async => _asMap(await _client.delete(ApiEndpoints.deleteSuccessStory(id), withAuth: true));

  Future<Map<String, dynamic>> getFeedbacks() async => _asMap(await _client.get(ApiEndpoints.feedbacks, withAuth: true));
  Future<Map<String, dynamic>> updateFeedback(String id, Map<String, dynamic> payload) async => _asMap(await _client.put(ApiEndpoints.updateFeedback(id), body: payload, withAuth: true));
  Future<Map<String, dynamic>> deleteFeedback(String id) async => _asMap(await _client.delete(ApiEndpoints.deleteFeedback(id), withAuth: true));
  Future<Map<String, dynamic>> updateFeedbackStatus(String id, Map<String, dynamic> payload) async => _asMap(await _client.patch(ApiEndpoints.updateFeedbackStatus(id), body: payload, withAuth: true));

  Future<Map<String, dynamic>> getFilters() async => _asMap(await _client.get(ApiEndpoints.filters, withAuth: true));
  Future<Map<String, dynamic>> createFilter(Map<String, dynamic> payload) async => _asMap(await _client.post(ApiEndpoints.filters, body: payload, withAuth: true));
  Future<Map<String, dynamic>> updateFilter(String id, Map<String, dynamic> payload) async => _asMap(await _client.put(ApiEndpoints.filterDetails(id), body: payload, withAuth: true));
  Future<Map<String, dynamic>> deleteFilter(String id) async => _asMap(await _client.delete(ApiEndpoints.filterDetails(id), withAuth: true));

  Map<String, dynamic> _asMap(dynamic data) => (data as Map).cast<String, dynamic>();
}
