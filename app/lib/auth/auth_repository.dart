import 'package:http/http.dart' as http;
import 'dart:convert';

class AuthRepository {
  static const apiUrl = 'http://127.0.0.1:8000';
  Future<String> login(String email, String password) async {
    // Implement login logic here
    final response = await http.post(
      Uri.parse('$apiUrl/login'),

      body: {'username': email, 'password': password},
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to login');
    }
    return jsonDecode(response.body)['access_token'] as String;
  }

  Future<void> register(Map<String, String> data) async {
    final response = await http.post(
      Uri.parse('$apiUrl/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(data),
    );
    if (response.statusCode != 201) {
      throw Exception('Failed to register');
    }
  }
}
