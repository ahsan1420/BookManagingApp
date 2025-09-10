import 'dart:convert';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

class ApiClient {
  static String get baseUrl {
    const String fromEnv = String.fromEnvironment('API_BASE_URL', defaultValue: '');
    if (fromEnv.isNotEmpty) return fromEnv;
    if (kIsWeb) return 'http://localhost:5000';
    if (Platform.isAndroid) return 'http://10.0.2.2:5000';
    return 'http://localhost:5000';
  }
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  Future<String?> _getToken() async {
    return await _storage.read(key: 'jwt');
  }

  Future<void> setToken(String token) async {
    await _storage.write(key: 'jwt', value: token);
  }

  Future<void> clearToken() async {
    await _storage.delete(key: 'jwt');
  }

  Future<http.Response> post(String path, Map<String, dynamic> body, {bool auth = false}) async {
    final uri = Uri.parse('$baseUrl$path');
    final headers = <String, String>{'Content-Type': 'application/json'};
    if (auth) {
      final token = await _getToken();
      if (token != null) headers['Authorization'] = 'Bearer $token';
    }
    return http
        .post(uri, headers: headers, body: jsonEncode(body))
        .timeout(const Duration(seconds: 12));
  }

  Future<http.Response> get(String path, {bool auth = false}) async {
    final uri = Uri.parse('$baseUrl$path');
    final headers = <String, String>{};
    if (auth) {
      final token = await _getToken();
      if (token != null) headers['Authorization'] = 'Bearer $token';
    }
    return http.get(uri, headers: headers).timeout(const Duration(seconds: 12));
  }

  Future<http.Response> put(String path, Map<String, dynamic> body, {bool auth = false}) async {
    final uri = Uri.parse('$baseUrl$path');
    final headers = <String, String>{'Content-Type': 'application/json'};
    if (auth) {
      final token = await _getToken();
      if (token != null) headers['Authorization'] = 'Bearer $token';
    }
    return http
        .put(uri, headers: headers, body: jsonEncode(body))
        .timeout(const Duration(seconds: 12));
  }

  Future<http.Response> delete(String path, {bool auth = false}) async {
    final uri = Uri.parse('$baseUrl$path');
    final headers = <String, String>{};
    if (auth) {
      final token = await _getToken();
      if (token != null) headers['Authorization'] = 'Bearer $token';
    }
    return http.delete(uri, headers: headers).timeout(const Duration(seconds: 12));
  }
}


