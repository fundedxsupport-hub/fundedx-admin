import 'dart:convert';

import 'package:http/http.dart' as http;

class FundedXApi {
  FundedXApi._();

  static const String baseUrl = String.fromEnvironment(
    'FUNDEDX_API_BASE_URL',
    defaultValue: 'http://15.207.85.21:8000',
  );

  static Future<List<dynamic>> getList(String path) async {
    final response = await http.get(Uri.parse('$baseUrl$path'));
    final decoded = jsonDecode(response.body);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        decoded is Map ? decoded['detail'] ?? response.body : response.body,
      );
    }
    return decoded as List<dynamic>;
  }

  static Future<Map<String, dynamic>> getJson(String path) async {
    final response = await http.get(Uri.parse('$baseUrl$path'));
    final decoded = response.body.isEmpty
        ? <String, dynamic>{}
        : jsonDecode(response.body);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        decoded is Map ? decoded['detail'] ?? response.body : response.body,
      );
    }
    return decoded as Map<String, dynamic>;
  }

  static Future<Map<String, dynamic>> postJson(
    String path,
    Map<String, dynamic> body,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl$path'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );
    final decoded = response.body.isEmpty
        ? <String, dynamic>{}
        : jsonDecode(response.body);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        decoded is Map ? decoded['detail'] ?? response.body : response.body,
      );
    }
    return decoded as Map<String, dynamic>;
  }
}
