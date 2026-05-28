import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/models/api_response.dart';
import '../../../core/network/dio_client.dart';
import '../models/cadet_profile.dart';

/// Handles authentication logic.
/// POST /auth/login — returns JWT
/// In production: store JWT in flutter_secure_storage
class AuthService {
  final _dio = DioClient.instance;

  Future<ApiResponse<CadetProfile>> login({
    required String username,
    required String password,
  }) async {
    try {
      final resp = await _dio.post(
        '/auth/login',
        data: {'username': username, 'password': password},
      );
      final token = resp.data['access_token'] as String;
      await _persistSession(token);
      // Fetch full profile after login
      return await getProfile();
    } on AuthException catch (e) {
      return ApiResponse.err(e.message, code: e.code);
    } catch (e) {
      return ApiResponse.err('Login failed. Please try again.');
    }
  }

  Future<ApiResponse<CadetProfile>> getProfile() async {
    try {
      final resp = await _dio.get('/toga/cadet/me');
      final profile = CadetProfile.fromJson(resp.data as Map<String, dynamic>);
      return ApiResponse.ok(profile);
    } catch (e) {
      return ApiResponse.err('Failed to load profile.');
    }
  }

  Future<void> _persistSession(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.keyIsLoggedIn, true);
    await prefs.setString(AppConstants.keyMockToken, token);
  }

  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(AppConstants.keyIsLoggedIn) ?? false;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.keyIsLoggedIn);
    await prefs.remove(AppConstants.keyMockToken);
    await prefs.remove(AppConstants.keyCadetId);
  }
}
