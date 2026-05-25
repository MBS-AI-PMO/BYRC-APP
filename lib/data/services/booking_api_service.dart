import '../../core/network/api_client.dart';
import '../../core/network/api_endpoints.dart';

class BookingApiService {
  BookingApiService({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<Map<String, dynamic>> getBookings() async {
    final data = await _client.get(ApiEndpoints.bookings, withAuth: true);
    return _asMap(data);
  }

  Future<Map<String, dynamic>> createBooking(Map<String, dynamic> payload) async {
    final data = await _client.post(ApiEndpoints.bookings, body: payload, withAuth: true);
    return _asMap(data);
  }

  Future<Map<String, dynamic>> updateBooking(String bookingId, Map<String, dynamic> payload) async {
    final data = await _client.put(
      ApiEndpoints.updateBooking(bookingId),
      body: payload,
      withAuth: true,
    );
    return _asMap(data);
  }

  Future<Map<String, dynamic>> cancelBooking(String bookingId) async {
    final data = await _client.patch(ApiEndpoints.cancelBooking(bookingId), withAuth: true);
    return _asMap(data);
  }

  Future<Map<String, dynamic>> getAllApplications() async {
    final data = await _client.get(ApiEndpoints.applicationsAll, withAuth: true);
    return _asMap(data);
  }

  Future<Map<String, dynamic>> getCounselorApplications(String counselorId) async {
    final data = await _client.get(
      ApiEndpoints.applicationsByCounselor(counselorId),
      withAuth: true,
    );
    return _asMap(data);
  }

  Future<Map<String, dynamic>> approveApplication(String id) async {
    final data = await _client.post(ApiEndpoints.approveApplication(id), withAuth: true);
    return _asMap(data);
  }

  Future<Map<String, dynamic>> rejectApplication(String id, Map<String, dynamic> payload) async {
    final data = await _client.post(
      ApiEndpoints.rejectApplication(id),
      body: payload,
      withAuth: true,
    );
    return _asMap(data);
  }

  Future<Map<String, dynamic>> doneApplication(String id) async {
    final data = await _client.post(ApiEndpoints.doneApplication(id), withAuth: true);
    return _asMap(data);
  }

  Future<Map<String, dynamic>> unlockFeedback(String bookingId) async {
    final data = await _client.post(ApiEndpoints.unlockFeedback(bookingId), withAuth: true);
    return _asMap(data);
  }

  Future<Map<String, dynamic>> submitStudentFeedback(String bookingId, Map<String, dynamic> payload) async {
    final data = await _client.post(
      ApiEndpoints.submitStudentFeedback(bookingId),
      body: payload,
      withAuth: true,
    );
    return _asMap(data);
  }

  Future<Map<String, dynamic>> completeSession(String bookingId) async {
    final data = await _client.post(ApiEndpoints.completeSession(bookingId), withAuth: true);
    return _asMap(data);
  }

  Future<Map<String, dynamic>> getBookedSlotsByCounselor({
    required String counselorId,
    required String date,
  }) async {
    final data = await _client.get(
      '${ApiEndpoints.publicBookedSlots}?counselor_id=$counselorId&date=$date',
      withAuth: true,
    );
    return _asMap(data);
  }

  Map<String, dynamic> _asMap(dynamic data) => (data as Map).cast<String, dynamic>();
}
