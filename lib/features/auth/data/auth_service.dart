import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class LoginResult {
  final List<String> roles;
  final String? userName;
  final Map<String, dynamic>? userData;
  LoginResult({required this.roles, this.userName, this.userData});
}

class AuthService {
  final String baseUrl =
      'https://friocheck-api-b9eqhbd5ddevfbat.canadacentral-01.azurewebsites.net';

  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  Future<LoginResult?> login(String rut, String password) async {
    try {
      final url = Uri.parse('$baseUrl/api/v1/auth/login');
      final response = await http
          .post(
            url,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode({
              'email': rut,
              'password': password,
            }),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        print('=== DEBUG AUTH ===');
        print('Response body: ${response.body}');
        print('====================');
        // Extraer roles
        List<String> roles = [];
        if (data['user']['role'] is List) {
          roles = List<String>.from(data['user']['role']);
        } else if (data['user']['role'] != null) {
          roles = [data['user']['role'].toString()];
        }
        if (roles.isEmpty && data['user']['roles'] is List) {
          roles = List<String>.from(data['user']['roles']);
        }
        // Extraer nombre
        String? userName;
        if (data['user']['name'] != null) {
          userName = data['user']['name'].toString();
        } else if (data['user']['firstName'] != null) {
          userName = data['user']['firstName'].toString();
          if (data['user']['lastName'] != null) {
            userName += ' ${data['user']['lastName']}';
          }
        } else if (data['user']['fullName'] != null) {
          userName = data['user']['fullName'].toString();
        }
        // ✅ GUARDAR TOKEN
        final token = data['access_token'] ?? data['token'];
        if (token != null) {
          await _storage.write(key: 'auth_token', value: token.toString());
          print('=== TOKEN GUARDADO ===');
        }
        print('=== ROLES PARSEADOS: $roles ===');
        print('=== RAW USER DATA: ${data['user']} ===');
        print('=== NOMBRE USUARIO: $userName ===');
        return LoginResult(
            roles: roles, userName: userName, userData: data['user']);
      } else {
        print('=== ERROR LOGIN ===');
        print('Status: ${response.statusCode}');
        print('Body: ${response.body}');
        print('===================');
        return null;
      }
    } catch (e) {
      throw Exception('Error de conexión con el servidor: $e');
    }
  }

  // Devuelve información del usuario incluyendo email
  Future<Map<String, dynamic>?> checkUser(String identifier) async {
    try {
      final url = Uri.parse('$baseUrl/api/v1/auth/check-user/$identifier');
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'exists': data['exists'] == true,
          'active': data['active'] == true,
          'email': data['email'] ?? data['user']?['email'] ?? '',
          'user': data['user'],
        };
      } else {
        return null;
      }
    } catch (e) {
      throw Exception('Error de conexión con el servidor: $e');
    }
  }

  Future<bool> resendRecoveryEmail(String identifier) async {
    try {
      final url = Uri.parse('$baseUrl/api/v1/auth/recovery/resend');
      final response = await http
          .post(
            url,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode({'identifier': identifier}),
          )
          .timeout(const Duration(seconds: 10));
      return response.statusCode == 200;
    } catch (e) {
      print('Error resend recovery email: $e');
      return false;
    }
  }

  Future<Map<String, dynamic>?> getUserByIdentifier(String identifier) async {
    try {
      final url = Uri.parse('$baseUrl/api/v1/users/by-identifier/$identifier');
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      print('Error getUserByIdentifier: $e');
      return null;
    }
  }
}
