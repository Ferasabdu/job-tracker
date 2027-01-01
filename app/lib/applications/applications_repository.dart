import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config.dart';

class ApplicationsRepository {
  final String token;

  ApplicationsRepository(this.token);

  String? _normalizeStatus(String? status) {
    if (status == 'offer') return 'offered';
    return status;
  }

  Future<List<dynamic>> fetch([String? status]) async {
    final normalizedStatus = _normalizeStatus(status);
    final response = await http.get(
      Uri.parse('$apiURL/applications').replace(
        queryParameters: normalizedStatus != null
            ? {'status': normalizedStatus}
            : null,
      ),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode != 200) {
      throw Exception('Load failed: ${response.statusCode}');
    }
    return jsonDecode(utf8.decode(response.bodyBytes)) as List<dynamic>;
  }

  Future<void> create(Map<String, String> data) async {
    final response = await http.post(
      Uri.parse('$apiURL/applications'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode(data),
    );
    if (response.statusCode != 201) {
      throw Exception('Create failed: ${response.statusCode}');
    }
  }

  Future<void> delete(int id) async {
    final response = await http.delete(
      Uri.parse('$apiURL/applications/$id'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode != 204) {
      throw Exception('Delete failed');
    }
  }

  Future<void> updateStatus(Map<String, dynamic> item, String status) async {
    final response = await http.put(
      Uri.parse('$apiURL/applications/${item['id']}'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'company': item['company'],
        'position': item['position'],
        'status': _normalizeStatus(status),
      }),
    );
    if (response.statusCode != 200) {
      throw Exception('Update status failed');
    }
  }

  Future<void> update(int id, Map<String, String> data) async {
    final response = await http.put(
      Uri.parse('$apiURL/applications/$id'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode(data),
    );
    if (response.statusCode != 200) throw Exception('Update failed');
  }
}
