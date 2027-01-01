import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';

/// An error with a text that can be shown to the user.
class AuthException implements Exception {
  AuthException(this.message);
  final String message;
}

class AuthRepository {
  Future<String> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('$apiUrl/login'),
      body: {'username': email, 'password': password},
    );
    if (response.statusCode == 403) {
      throw AuthException(
          'Please confirm your email first. We sent you a new link.');
    }
    if (response.statusCode == 400 || response.statusCode == 401) {
      throw AuthException('Wrong email or password.');
    }
    if (response.statusCode != 200) {
      throw AuthException('The server has a problem. Please try again.');
    }
    return jsonDecode(response.body)['access_token'] as String;
  }

  Future<void> register(Map<String, String> data) async {
    final response = await http.post(
      Uri.parse('$apiUrl/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(data),
    );
    if (response.statusCode == 400) {
      throw AuthException('This email is already registered.');
    }
    if (response.statusCode == 422) {
      throw AuthException('Please check your details.');
    }
    if (response.statusCode != 201) {
      throw AuthException('The server has a problem. Please try again.');
    }
  }
}
