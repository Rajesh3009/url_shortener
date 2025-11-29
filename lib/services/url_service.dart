import '../models/url_model.dart';
import 'api_service.dart';
import 'auth_service.dart';

class UrlService {
  final ApiService _apiService = ApiService();
  final AuthService _authService = AuthService();

  // Shorten a URL
  Future<void> shortenUrl(String url) async {
    try {
      final token = await _authService.getToken();

      if (token == null) {
        throw Exception('User not authenticated');
      }

      await _apiService.post(
        '/shorten?url=${Uri.encodeComponent(url)}',
        token: token,
      );
    } catch (e) {
      throw Exception('Failed to shorten URL: ${e.toString()}');
    }
  }

  // Get all URLs
  Future<List<UrlModel>> getUrls({int skip = 0, int limit = 100}) async {
    try {
      final token = await _authService.getToken();

      if (token == null) {
        throw Exception('User not authenticated');
      }

      final response = await _apiService.get(
        '/urls',
        token: token,
        queryParams: {'skip': skip.toString(), 'limit': limit.toString()},
      );

      if (response is List) {
        return response.map((json) => UrlModel.fromJson(json)).toList();
      }

      return [];
    } catch (e) {
      throw Exception('Failed to fetch URLs: ${e.toString()}');
    }
  }

  // Validate URL format
  bool isValidUrl(String url) {
    try {
      final uri = Uri.parse(url);
      return uri.hasScheme && (uri.scheme == 'http' || uri.scheme == 'https');
    } catch (e) {
      return false;
    }
  }
}
