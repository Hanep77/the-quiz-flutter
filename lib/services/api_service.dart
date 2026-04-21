import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ApiService {
  // Ganti dengan IP kamu saat testing di emulator: 10.0.2.2 = localhost
  static const String baseUrl = 'http://10.63.43.35:8000/api';
  static const _storage = FlutterSecureStorage();

  static Future<String?> getToken() async {
    return await _storage.read(key: 'jwt_token');
  }

  static Future<void> saveToken(String token) async {
    await _storage.write(key: 'jwt_token', value: token);
  }

  static Future<void> deleteToken() async {
    await _storage.delete(key: 'jwt_token');
  }

  static Future<Map<String, String>> getHeaders({bool auth = false}) async {
    final headers = {'Content-Type': 'application/json', 'Accept': 'application/json'};
    if (auth) {
      final token = await getToken();
      if (token != null) headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }
}
