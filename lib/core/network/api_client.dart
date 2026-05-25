import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../config/app_api_config.dart';
import '../storage/token_storage.dart';
import 'api_exception.dart';

class ApiClient {
  ApiClient({TokenStorage? tokenStorage})
      : _tokenStorage = tokenStorage ?? TokenStorage();

  final TokenStorage _tokenStorage;

  Uri _buildUri(String endpoint) => Uri.parse('${AppApiConfig.baseUrl}$endpoint');

  Future<Map<String, String>> _headers({bool withAuth = false}) async {
    final headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };

    if (AppApiConfig.appId.isNotEmpty) {
      headers['X-App-Id'] = AppApiConfig.appId;
    }
    if (AppApiConfig.appKey.isNotEmpty) {
      headers['X-App-Key'] = AppApiConfig.appKey;
    }

    if (withAuth) {
      final token = await _tokenStorage.getToken();
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }

    return headers;
  }

  Future<dynamic> get(String endpoint, {bool withAuth = false}) async {
    final response = await http.get(
      _buildUri(endpoint),
      headers: await _headers(withAuth: withAuth),
    );
    return _decodeResponse(response);
  }

  Future<dynamic> post(
    String endpoint, {
    Map<String, dynamic>? body,
    bool withAuth = false,
  }) async {
    final response = await http.post(
      _buildUri(endpoint),
      headers: await _headers(withAuth: withAuth),
      body: jsonEncode(body ?? <String, dynamic>{}),
    );
    return _decodeResponse(response);
  }

  Future<dynamic> put(
    String endpoint, {
    Map<String, dynamic>? body,
    bool withAuth = false,
  }) async {
    final response = await http.put(
      _buildUri(endpoint),
      headers: await _headers(withAuth: withAuth),
      body: jsonEncode(body ?? <String, dynamic>{}),
    );
    return _decodeResponse(response);
  }

  Future<dynamic> patch(
    String endpoint, {
    Map<String, dynamic>? body,
    bool withAuth = false,
  }) async {
    final response = await http.patch(
      _buildUri(endpoint),
      headers: await _headers(withAuth: withAuth),
      body: jsonEncode(body ?? <String, dynamic>{}),
    );
    return _decodeResponse(response);
  }

  Future<dynamic> delete(String endpoint, {bool withAuth = false}) async {
    final response = await http.delete(
      _buildUri(endpoint),
      headers: await _headers(withAuth: withAuth),
    );
    return _decodeResponse(response);
  }

  dynamic _decodeResponse(http.Response response) {
    dynamic jsonBody;
    if (response.body.isNotEmpty) {
      try {
        jsonBody = jsonDecode(response.body);
      } catch (_) {
        jsonBody = response.body;
      }
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      String message = 'Request failed';

      if (jsonBody is Map<String, dynamic>) {
        final Map<String, dynamic> mapBody = jsonBody;

        // Prefer validation-style errors like the website does.
        if (mapBody['errors'] is Map<String, dynamic>) {
          final errors = mapBody['errors'] as Map<String, dynamic>;

          // 1) Explicit reCAPTCHA error (matches website behaviour).
          if (errors['recaptcha_token'] is List && (errors['recaptcha_token'] as List).isNotEmpty) {
            message = (errors['recaptcha_token'] as List).first.toString();
          } else if (errors.isNotEmpty) {
            // 2) First validation error message (any field).
            final firstError = errors.values.first;
            if (firstError is List && firstError.isNotEmpty) {
              message = firstError.first.toString();
            } else {
              message = firstError.toString();
            }
          }
        }

        // Fallback to top-level message if still generic.
        if (message == 'Request failed' && mapBody['message'] != null) {
          message = mapBody['message'].toString();
        }

        // Extra hint for pure 422 without message.
        if (message == 'Request failed' && response.statusCode == 422) {
          message = 'Validation failed. Please check your input.';
        }
      }

      throw ApiException(message, statusCode: response.statusCode);
    }

    return jsonBody;
  }
}
