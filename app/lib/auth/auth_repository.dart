import 'package:http/http.dart' as http;
import 'dart:convert';
import '../config.dart';

class AuthRepository {
  static const apiUrl = apiURL;
  Future<String> login(String email, String password) async {
    // Implement login logic here
    final response = await http.post(
      Uri.parse('$apiUrl/login'),

      body: {'username': email, 'password': password},
    );
    if (response.statusCode == 403) {
      throw Exception('not verified');
    }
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
