import '../../core/network/api_client.dart';
import '../../core/network/api_endpoints.dart';

class ContentApiService {
  ContentApiService({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<Map<String, dynamic>> getMobileServices() async {
    final data = await _client.get(ApiEndpoints.mobileServices);
    return _asMap(data);
  }

  Future<Map<String, dynamic>> getMobileServiceDetails(String identifier) async {
    final data = await _client.get(ApiEndpoints.mobileServiceDetails(identifier));
    return _asMap(data);
  }

  Future<Map<String, dynamic>> getAllPosts() async => _asMap(await _client.get(ApiEndpoints.allPosts));
  Future<Map<String, dynamic>> getPostDetails(String slug) async => _asMap(await _client.get(ApiEndpoints.showPost(slug)));
  Future<Map<String, dynamic>> getPublicServices() async =>
      _asMap(await _client.get('${ApiEndpoints.services}?status=1&per_page=100'));
  Future<Map<String, dynamic>> getPublicServiceDetails(String identifier) async => _asMap(await _client.get(ApiEndpoints.serviceDetails(identifier)));
  Future<Map<String, dynamic>> getServiceLinks(String serviceId) async => _asMap(await _client.get(ApiEndpoints.serviceLinks(serviceId)));
  Future<Map<String, dynamic>> getServiceVideos(String serviceId) async => _asMap(await _client.get(ApiEndpoints.serviceVideos(serviceId)));
  Future<Map<String, dynamic>> getSocialLinks() async => _asMap(await _client.get(ApiEndpoints.socialLinks));
  Future<Map<String, dynamic>> getSuccessStories() async => _asMap(await _client.get(ApiEndpoints.publicSuccessStories));
  Future<Map<String, dynamic>> getPublicFeedbacks() async => _asMap(await _client.get(ApiEndpoints.publicFeedbacks));
  Future<Map<String, dynamic>> getPublicComments(String identifier) async => _asMap(await _client.get(ApiEndpoints.publicComments(identifier)));
  Future<Map<String, dynamic>> getContactInfo() async => _asMap(await _client.get(ApiEndpoints.publicContactInfo));
  Future<Map<String, dynamic>> getCounselors() async => _asMap(await _client.get(ApiEndpoints.publicCounselors));
  Future<Map<String, dynamic>> getProvinces() async => _asMap(await _client.get(ApiEndpoints.provinces));
  Future<Map<String, dynamic>> getDistrictsByProvince(String provinceId) async => _asMap(await _client.get(ApiEndpoints.districtsByProvince(provinceId)));
  Future<Map<String, dynamic>> getBookedSlots() async =>
      _asMap(await _client.get(ApiEndpoints.publicBookedSlots, withAuth: true));
  Future<Map<String, dynamic>> getBookedSlotsByCounselor({
    required String counselorId,
    required String date,
  }) async =>
      _asMap(await _client.get(
        '${ApiEndpoints.publicBookedSlots}?counselor_id=$counselorId&date=$date',
        withAuth: true,
      ));
  Future<Map<String, dynamic>> getActiveFilters() async => _asMap(await _client.get(ApiEndpoints.publicActiveFilters));

  Future<Map<String, dynamic>> submitContactForm(Map<String, dynamic> payload) async {
    final data = await _client.post(ApiEndpoints.contactForm, body: payload);
    return _asMap(data);
  }

  Future<Map<String, dynamic>> submitComment(Map<String, dynamic> payload) async {
    final data = await _client.post(ApiEndpoints.comments, body: payload, withAuth: true);
    return _asMap(data);
  }

  Map<String, dynamic> _asMap(dynamic data) => (data as Map).cast<String, dynamic>();
}
