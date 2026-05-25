import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../config/app_api_config.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_endpoints.dart';
import '../../core/network/api_exception.dart';
import '../../core/storage/token_storage.dart';

class ProfileApiService {
  ProfileApiService({ApiClient? client, TokenStorage? tokenStorage})
      : _client = client ?? ApiClient(),
        _tokenStorage = tokenStorage ?? TokenStorage();

  final ApiClient _client;
  final TokenStorage _tokenStorage;

  Future<Map<String, dynamic>> checkProfileCompletion() async {
    final data = await _client.get(ApiEndpoints.publicCheckProfile, withAuth: true);
    return _asMap(data);
  }

  Future<Map<String, dynamic>> getStudentProfile() async {
    final data = await _client.get(ApiEndpoints.studentProfile, withAuth: true);
    return _asMap(data);
  }

  Future<Map<String, dynamic>> updateStudentProfile(Map<String, dynamic> payload) async {
    final data = await _client.post(
      ApiEndpoints.studentProfile,
      body: payload,
      withAuth: true,
    );
    return _asMap(data);
  }

  /// JSON update when no image; multipart when profile image is selected.
  Future<Map<String, dynamic>> saveStudentProfile({
    required Map<String, dynamic> payload,
    String? profileImagePath,
  }) async {
    final hasImage = profileImagePath != null && profileImagePath.isNotEmpty;
    if (hasImage) {
      return updateStudentProfileMultipart(
        payload: payload,
        profileImagePath: profileImagePath,
      );
    }
    return updateStudentProfile(payload);
  }

  Future<Map<String, dynamic>> updateStudentProfileMultipart({
    required Map<String, dynamic> payload,
    String? profileImagePath,
  }) async {
    final token = await _tokenStorage.getToken();
    final uri = Uri.parse('${AppApiConfig.baseUrl}${ApiEndpoints.studentProfile}');

    final request = http.MultipartRequest('POST', uri)
      ..headers['Accept'] = 'application/json';

    if (AppApiConfig.appId.isNotEmpty) {
      request.headers['X-App-Id'] = AppApiConfig.appId;
    }
    if (AppApiConfig.appKey.isNotEmpty) {
      request.headers['X-App-Key'] = AppApiConfig.appKey;
    }
    if (token != null && token.isNotEmpty) {
      request.headers['Authorization'] = 'Bearer $token';
    }

    payload.forEach((key, value) {
      if (value != null) {
        request.fields[key] = value.toString();
      }
    });

    if (profileImagePath != null && profileImagePath.isNotEmpty) {
      request.files.add(await http.MultipartFile.fromPath('profile_image', profileImagePath));
    }

    final streamedResponse = await request.send();
    final responseBody = await streamedResponse.stream.bytesToString();
    final parsed = _parseJsonMap(responseBody);

    if (streamedResponse.statusCode < 200 || streamedResponse.statusCode >= 300) {
      throw ApiException(
        _messageFromResponse(parsed, fallback: 'Profile update failed'),
        statusCode: streamedResponse.statusCode,
      );
    }

    if (parsed['success'] == false) {
      throw ApiException(
        _messageFromResponse(parsed, fallback: 'Profile update failed'),
        statusCode: streamedResponse.statusCode,
      );
    }

    return parsed;
  }

  Future<Map<String, dynamic>> uploadStudentDocument(Map<String, dynamic> payload) async {
    final data = await _client.post(
      ApiEndpoints.studentUploadDocument,
      body: payload,
      withAuth: true,
    );
    return _asMap(data);
  }

  Future<Map<String, dynamic>> deleteStudentDocument(String documentId) async {
    final data = await _client.delete(
      ApiEndpoints.studentDeleteDocument(documentId),
      withAuth: true,
    );
    return _asMap(data);
  }

  Future<Map<String, dynamic>> updateGeneralProfile(Map<String, dynamic> payload) async {
    final data = await _client.post(
      ApiEndpoints.updateProfile,
      body: payload,
      withAuth: true,
    );
    return _asMap(data);
  }

  Future<Map<String, dynamic>> uploadStudentDocumentFile({
    required String filePath,
    required String type,
    String? title,
  }) async {
    final token = await _tokenStorage.getToken();
    final uri = Uri.parse('${AppApiConfig.baseUrl}${ApiEndpoints.studentUploadDocument}');

    final request = http.MultipartRequest('POST', uri)
      ..headers['Accept'] = 'application/json'
      ..fields['type'] = type
      ..fields['title'] = title ?? type;

    if (AppApiConfig.appId.isNotEmpty) {
      request.headers['X-App-Id'] = AppApiConfig.appId;
    }
    if (AppApiConfig.appKey.isNotEmpty) {
      request.headers['X-App-Key'] = AppApiConfig.appKey;
    }
    if (token != null && token.isNotEmpty) {
      request.headers['Authorization'] = 'Bearer $token';
    }

    request.files.add(await http.MultipartFile.fromPath('document', filePath));

    final streamedResponse = await request.send();
    final responseBody = await streamedResponse.stream.bytesToString();
    final parsed = _parseJsonMap(responseBody);

    if (streamedResponse.statusCode < 200 || streamedResponse.statusCode >= 300) {
      throw ApiException(
        _messageFromResponse(parsed, fallback: 'Document upload failed'),
        statusCode: streamedResponse.statusCode,
      );
    }

    return parsed;
  }

  Map<String, dynamic> _asMap(dynamic data) => (data as Map).cast<String, dynamic>();

  Map<String, dynamic> _parseJsonMap(String body) {
    if (body.isEmpty) return <String, dynamic>{};
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) return decoded;
      if (decoded is Map) return decoded.map((k, v) => MapEntry(k.toString(), v));
    } catch (_) {
      return <String, dynamic>{'message': body.length > 200 ? '${body.substring(0, 200)}...' : body};
    }
    return <String, dynamic>{};
  }

  static String _messageFromResponse(
    Map<String, dynamic> parsed, {
    required String fallback,
  }) {
    final errors = parsed['errors'];
    if (errors is Map) {
      for (final entry in errors.entries) {
        final value = entry.value;
        if (value is List && value.isNotEmpty) {
          return value.first.toString();
        }
        if (value != null && value.toString().trim().isNotEmpty) {
          return value.toString();
        }
      }
    }

    final message = parsed['message']?.toString().trim();
    if (message != null && message.isNotEmpty) {
      return message;
    }

    return fallback;
  }
}
