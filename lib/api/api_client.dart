import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiClient {
  static String get baseUrl => dotenv.env['API_BASE'] ?? 'https://justicegraph-api.mangodune-849f67c0.centralindia.azurecontainerapps.io';
  static const _storage = FlutterSecureStorage();

  static Future<String?> _getToken() async {
    return await _storage.read(key: 'nyaymarg_token');
  }

  static Future<dynamic> get(String path,
      {Map<String, String?> params = const {}}) async {
    final uri = Uri.parse('$baseUrl$path').replace(
      queryParameters: {
        for (var e in params.entries)
          if (e.value != null && e.value!.isNotEmpty) e.key: e.value!
      },
    );
    final token = await _getToken();
    final headers = <String, String>{
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
    final response = await http.get(uri, headers: headers);
    if (response.statusCode >= 400) {
      throw Exception('API error ${response.statusCode}: ${response.body}');
    }
    return jsonDecode(response.body);
  }

  static Future<dynamic> post(String path,
      {Map<String, dynamic> body = const {}, bool requireAuth = false}) async {
    final token = await _getToken();
    final headers = <String, String>{
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
    final response = await http.post(
      Uri.parse('$baseUrl$path'),
      headers: headers,
      body: jsonEncode(body),
    );
    if (response.statusCode >= 400) {
      throw Exception('API error ${response.statusCode}: ${response.body}');
    }
    if (response.body.isEmpty) return {};
    return jsonDecode(response.body);
  }

  static Future<void> delete(String path) async {
    final token = await _getToken();
    final headers = <String, String>{
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
    final response = await http.delete(
      Uri.parse('$baseUrl$path'),
      headers: headers,
    );
    if (response.statusCode >= 400) {
      throw Exception('API error ${response.statusCode}: ${response.body}');
    }
  }
}
