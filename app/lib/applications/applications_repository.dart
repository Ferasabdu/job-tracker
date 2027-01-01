import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';
import 'job_application.dart';

/// The token is no longer valid, so the user must log in again.
class SessionExpired implements Exception {}

class ApplicationsRepository {
  ApplicationsRepository(this.token);
  final String token;

  Map<String, String> get _headers => {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      };

  void _check(http.Response response, int expected) {
    if (response.statusCode == 401) throw SessionExpired();
    if (response.statusCode != expected) {
      throw Exception('Request failed: ${response.statusCode}');
    }
  }

  Future<List<JobApplication>> fetch() async {
    final response =
        await http.get(Uri.parse('$apiUrl/applications'), headers: _headers);
    _check(response, 200);
    final data = jsonDecode(utf8.decode(response.bodyBytes)) as List<dynamic>;
    final items = [
      for (final json in data)
        JobApplication.fromJson(json as Map<String, dynamic>),
    ];
    // Newest first
    items.sort((a, b) {
      final byDate = b.appliedOn.compareTo(a.appliedOn);
      return byDate != 0 ? byDate : b.id.compareTo(a.id);
    });
    return items;
  }

  Future<void> create(Map<String, dynamic> data) async {
    final response = await http.post(
      Uri.parse('$apiUrl/applications'),
      headers: _headers,
      body: jsonEncode(data),
    );
    _check(response, 201);
  }

  Future<void> update(int id, Map<String, dynamic> data) async {
    final response = await http.put(
      Uri.parse('$apiUrl/applications/$id'),
      headers: _headers,
      body: jsonEncode(data),
    );
    _check(response, 200);
  }

  Future<void> delete(int id) async {
    final response = await http.delete(
      Uri.parse('$apiUrl/applications/$id'),
      headers: _headers,
    );
    _check(response, 204);
  }
}
