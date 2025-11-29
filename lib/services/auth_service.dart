import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import 'api_service.dart';

class AuthService {
  final ApiService _apiService = ApiService();
  static const String _tokenKey = 'jwt_token';
  static const String _userIdKey = 'user_id';
  static const String _userEmailKey = 'user_email';

  // Register a new user
  Future<UserModel> register(String email, String password) async {
    try {
      final response = await _apiService.post(
        '/register',
        body: {'email': email, 'password': password},
      );

      final user = UserModel.fromJson(response);

      // Auto-login after registration
      await login(email, password);

      return user;
    } catch (e) {
      throw Exception('Registration failed: ${e.toString()}');
    }
  }

  // Login user
  Future<String> login(String email, String password) async {
    try {
      final response = await _apiService.postForm('/token', {
        'username': email,
        'password': password,
      });

      final token = response['access_token'] as String;

      // Store token
      await _saveToken(token);

      // Note: The backend doesn't return user info with token,
      // so we'll store email for now
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_userEmailKey, email);

      return token;
    } catch (e) {
      throw Exception('Login failed: ${e.toString()}');
    }
  }

  // Save token to local storage
  Future<void> _saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  // Get stored token
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  // Check if user is logged in
  Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  // Get current user email
  Future<String?> getCurrentUserEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userEmailKey);
  }

  // Logout user
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userIdKey);
    await prefs.remove(_userEmailKey);
  }
}
