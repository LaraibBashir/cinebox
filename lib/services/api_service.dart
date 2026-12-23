import 'dart:convert';

import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;

// Thrown when the API answers with an error (401, 404, 409, 422, 500...)
class ApiException implements Exception {
  final String message;
  final int statusCode;

  ApiException(this.message, this.statusCode);

  @override
  String toString() => message;
}

// The ONLY class that talks to the server with the http package.
// Handles: base URL, headers, token, jsonDecode and errors.
class ApiService {
  static const String baseUrl = 'https://cinebox-exam-api.onrender.com/api';

  // The free Render server can take ~1 minute to wake up
  static const Duration timeout = Duration(seconds: 60);

  final GetStorage box = GetStorage();

  // ---------------- Token (GetStorage) ----------------
  String? getToken() => box.read('token');

  void saveToken(String token) => box.write('token', token);

  void removeToken() => box.remove('token');

  // ---------------- Headers ----------------
  Map<String, String> _headers({bool sendJson = false}) {
    final Map<String, String> headers = {'Accept': 'application/json'};

    // POST and PUT send a JSON body
    if (sendJson) {
      headers['Content-Type'] = 'application/json';
    }

    // If we have a token, send it (protected endpoints need it,
    // optional endpoints like movie detail use it for isInWatchlist)
    final token = getToken();
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  // ---------------- HTTP methods ----------------
  Future<Map<String, dynamic>> get(String endpoint) async {
    final response = await http
        .get(Uri.parse('$baseUrl$endpoint'), headers: _headers())
        .timeout(timeout);
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> post(
      String endpoint, Map<String, dynamic> body) async {
    final response = await http
        .post(
          Uri.parse('$baseUrl$endpoint'),
          headers: _headers(sendJson: true),
          body: jsonEncode(body),
        )
        .timeout(timeout);
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> put(
      String endpoint, Map<String, dynamic> body) async {
    final response = await http
        .put(
          Uri.parse('$baseUrl$endpoint'),
          headers: _headers(sendJson: true),
          body: jsonEncode(body),
        )
        .timeout(timeout);
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> delete(String endpoint) async {
    final response = await http
        .delete(Uri.parse('$baseUrl$endpoint'), headers: _headers())
        .timeout(timeout);
    return _handleResponse(response);
  }

  // Every response looks like: { "success": true, "message": "...", "data": ... }
  // Success -> return the whole decoded map.
  // Error   -> throw ApiException with the API's own message.
  Map<String, dynamic> _handleResponse(http.Response response) {
    Map<String, dynamic> body;
    try {
      body = jsonDecode(response.body);
    } catch (e) {
      throw ApiException(
          'Server sent an invalid response (${response.statusCode}).',
          response.statusCode);
    }

    final bool ok = response.statusCode >= 200 && response.statusCode < 300;
    if (ok && body['success'] == true) {
      return body;
    }

    throw ApiException(
      body['message'] ?? 'Something went wrong (${response.statusCode}).',
      response.statusCode,
    );
  }

  // Turns any error into a message we can show on screen.
  static String errorMessage(Object error) {
    if (error is ApiException) return error.message;
    return 'Could not reach the server. Check your internet and try again.';
  }
}
