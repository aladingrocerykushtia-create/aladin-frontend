import 'dart:convert';
import 'dart:async';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import '../config/api_config.dart';

class ApiService {
  static String? _authToken;
  static Future<void> Function()? _onUnauthorized;

  static void setUnauthorizedHandler(Future<void> Function()? handler) {
    _onUnauthorized = handler;
  }

  // Set the authentication token
  static void setAuthToken(String? token) {
    _authToken = token;
  }

  // Get the authentication token
  static String? getAuthToken() {
    return _authToken;
  }

  // Clear the authentication token
  static void clearAuthToken() {
    _authToken = null;
  }

  // Get common headers
  static Map<String, String> _getHeaders({bool includeAuth = false}) {
    final headers = {'Content-Type': 'application/json'};

    if (includeAuth && _authToken != null) {
      headers['Authorization'] = 'Bearer $_authToken';
      debugPrint('Auth token included: ${_authToken?.substring(0, 20)}...');
    } else if (includeAuth && _authToken == null) {
      debugPrint('WARNING: Auth required but no token available!');
    }

    return headers;
  }

  // Handle API errors
  static Map<String, dynamic> _handleResponse(http.Response response) {
    final String body = response.body;

    try {
      final Map<String, dynamic> data = json.decode(body);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return data;
      } else {
        if (response.statusCode == 401 && _onUnauthorized != null) {
          unawaited(_onUnauthorized!.call());
        }
        throw ApiException(
          statusCode: response.statusCode,
          message: data['error'] ?? data['message'] ?? 'Unknown error occurred',
        );
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(
        statusCode: response.statusCode,
        message: 'Failed to parse response: $e',
      );
    }
  }

  // GET request
  static Future<Map<String, dynamic>> get(
    String url, {
    bool requiresAuth = false,
  }) async {
    try {
      debugPrint('GET: $url');
      final response = await http
          .get(Uri.parse(url), headers: _getHeaders(includeAuth: requiresAuth))
          .timeout(ApiConfig.connectionTimeout);

      return _handleResponse(response);
    } catch (e) {
      debugPrint('GET Error: $e');
      rethrow;
    }
  }

  // POST request
  static Future<Map<String, dynamic>> post(
    String url,
    Map<String, dynamic> body, {
    bool requiresAuth = false,
  }) async {
    try {
      debugPrint('POST: $url');
      debugPrint('Body: ${json.encode(body)}');

      final response = await http
          .post(
            Uri.parse(url),
            headers: _getHeaders(includeAuth: requiresAuth),
            body: json.encode(body),
          )
          .timeout(ApiConfig.connectionTimeout);

      return _handleResponse(response);
    } catch (e) {
      debugPrint('POST Error: $e');
      rethrow;
    }
  }

  // PUT request
  static Future<Map<String, dynamic>> put(
    String url,
    Map<String, dynamic> body, {
    bool requiresAuth = false,
  }) async {
    try {
      debugPrint('PUT: $url');
      debugPrint('Body: ${json.encode(body)}');

      final response = await http
          .put(
            Uri.parse(url),
            headers: _getHeaders(includeAuth: requiresAuth),
            body: json.encode(body),
          )
          .timeout(ApiConfig.connectionTimeout);

      return _handleResponse(response);
    } catch (e) {
      debugPrint('PUT Error: $e');
      rethrow;
    }
  }

  // DELETE request
  static Future<Map<String, dynamic>> delete(
    String url, {
    bool requiresAuth = false,
  }) async {
    try {
      debugPrint('DELETE: $url');

      final response = await http
          .delete(
            Uri.parse(url),
            headers: _getHeaders(includeAuth: requiresAuth),
          )
          .timeout(ApiConfig.connectionTimeout);

      return _handleResponse(response);
    } catch (e) {
      debugPrint('DELETE Error: $e');
      rethrow;
    }
  }
}

// Custom exception class for API errors
class ApiException implements Exception {
  final int statusCode;
  final String message;

  ApiException({required this.statusCode, required this.message});

  @override
  String toString() => message;
}
