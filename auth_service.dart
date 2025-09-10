import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_client.dart';

class AuthResponse {
  final bool ok;
  final String? message;
  const AuthResponse(this.ok, [this.message]);
}

class AuthService {
  final ApiClient _client;
  AuthService(this._client);

  Future<AuthResponse> register({required String name, required String email, required String password}) async {
    try {
      final http.Response res = await _client.post('/api/auth/register', {
        'name': name,
        'email': email,
        'password': password,
      });
      if (res.statusCode == 201) {
        return const AuthResponse(true);
      }
      String? msg;
      try {
        final dynamic parsed = jsonDecode(res.body);
        msg = parsed is Map<String, dynamic> ? parsed['message']?.toString() : res.body;
      } catch (_) {
        msg = res.body.isNotEmpty ? res.body : 'Registration failed (${res.statusCode})';
      }
      return AuthResponse(false, msg);
    } catch (e) {
      return AuthResponse(false, 'Network error contacting ${ApiClient.baseUrl}');
    }
  }

  Future<AuthResponse> login({required String email, required String password}) async {
    try {
      final http.Response res = await _client.post('/api/auth/login', {
        'email': email,
        'password': password,
      });
      if (res.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(res.body) as Map<String, dynamic>;
        final String token = data['token'] as String;
        await _client.setToken(token);
        return const AuthResponse(true);
      }
      String? msg;
      try {
        final dynamic parsed = jsonDecode(res.body);
        msg = parsed is Map<String, dynamic> ? parsed['message']?.toString() : res.body;
      } catch (_) {
        msg = res.body.isNotEmpty ? res.body : 'Login failed (${res.statusCode})';
      }
      return AuthResponse(false, msg);
    } catch (e) {
      return AuthResponse(false, 'Network error contacting ${ApiClient.baseUrl}');
    }
  }

  Future<void> logout() async {
    await _client.clearToken();
  }
}


