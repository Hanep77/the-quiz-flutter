import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_service.dart';
import '../models/user.dart';

class AuthService {
  Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('${ApiService.baseUrl}/login'),
      headers: await ApiService.getHeaders(),
      body: jsonEncode({'email': email, 'password': password}),
    );
    final data = jsonDecode(response.body);
    if (response.statusCode == 200) {
      await ApiService.saveToken(data['access_token']);
      return {'success': true, 'user': User.fromJson(data['user'])};
    }
    // Laravel ValidationException return 422 dengan format errors
    final message = data['message'] ?? data['errors']?['email']?[0] ?? 'Login gagal';
    return {'success': false, 'message': message};
  }

  Future<Map<String, dynamic>> register(String name, String email, String password) async {
    final response = await http.post(
      Uri.parse('${ApiService.baseUrl}/register'),
      headers: await ApiService.getHeaders(),
      body: jsonEncode({'name': name, 'email': email, 'password': password, 'password_confirmation': password}),
    );
    final data = jsonDecode(response.body);
    if (response.statusCode == 201) {
      // Backend langsung return token saat register
      await ApiService.saveToken(data['access_token']);
      return {'success': true, 'user': User.fromJson(data['user'])};
    }
    final message = data['message'] ?? 'Registrasi gagal';
    return {'success': false, 'message': message};
  }

  Future<void> logout() async {
    final headers = await ApiService.getHeaders(auth: true);
    await http.post(Uri.parse('${ApiService.baseUrl}/logout'), headers: headers);
    await ApiService.deleteToken();
  }
}
