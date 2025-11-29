import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'http://127.0.0.1:8000';

  // Helper method to create headers
  Map<String, String> _getHeaders({String? token}) {
    final headers = {'Content-Type': 'application/json'};

    if (token != null) {
      headers['Authorization'] = 'Bearer $token';
    }

    return headers;
  }

  // Helper method to handle API errors
  void _handleError(http.Response response) {
    if (response.statusCode >= 400) {
      try {
        final error = jsonDecode(response.body);
        throw Exception(error['detail'] ?? 'An error occurred');
      } catch (e) {
        throw Exception('HTTP ${response.statusCode}: ${response.body}');
      }
    }
  }

  // POST request
  Future<Map<String, dynamic>> post(
    String endpoint, {
    Map<String, dynamic>? body,
    String? token,
  }) async {
    final url = Uri.parse('$baseUrl$endpoint');
    final response = await http.post(
      url,
      headers: _getHeaders(token: token),
      body: body != null ? jsonEncode(body) : null,
    );

    _handleError(response);
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  // POST request with form data (for OAuth2 token endpoint)
  Future<Map<String, dynamic>> postForm(
    String endpoint,
    Map<String, String> formData,
  ) async {
    final url = Uri.parse('$baseUrl$endpoint');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/x-www-form-urlencoded'},
      body: formData,
    );

    _handleError(response);
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  // GET request
  Future<dynamic> get(
    String endpoint, {
    String? token,
    Map<String, String>? queryParams,
  }) async {
    var url = Uri.parse('$baseUrl$endpoint');

    if (queryParams != null) {
      url = url.replace(queryParameters: queryParams);
    }

    final response = await http.get(url, headers: _getHeaders(token: token));

    _handleError(response);
    return jsonDecode(response.body);
  }
}
