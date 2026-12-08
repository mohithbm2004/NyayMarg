import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'api_client.dart';

class AuthApi {
  static const _storage = FlutterSecureStorage();

  static Future<bool> login(String email, String password) async {
    try {
      final response = await ApiClient.post('/api/v1/auth/login', body: {
        'username': email, // OAuth2PasswordRequestForm needs username usually
        'password': password,
      });
      if (response['access_token'] != null) {
        await _storage.write(key: 'nyaymarg_token', value: response['access_token']);
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  static Future<bool> register(String name, String email, String password) async {
    try {
      await ApiClient.post('/api/v1/auth/register', body: {
        'name': name,
        'email': email,
        'password': password,
      });
      return await login(email, password);
    } catch (e) {
      return false;
    }
  }

  static Future<void> logout() async {
    await ApiClient.post('/api/v1/auth/logout', requireAuth: true).catchError((_) {});
    await _storage.delete(key: 'nyaymarg_token');
  }

  static Future<Map<String, dynamic>?> getMe() async {
    try {
      return await ApiClient.get('/api/v1/auth/me');
    } catch (e) {
      return null;
    }
  }
}
