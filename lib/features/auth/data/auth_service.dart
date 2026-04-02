import 'dart:convert';
import 'package:http/http.dart' as http;

class LoginResult {
  final List<String> roles;
  final String? userName;

  LoginResult({required this.roles, this.userName});
}

class AuthService {
  //final String baseUrl = 'http://192.168.100.130:3001';
  final String baseUrl =
      'https://friocheck-api-b9eqhbd5ddevfbat.canadacentral-01.azurewebsites.net';

  /// Retorna el resultado del login con roles y nombre del usuario, o null si falla.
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
        // Decodificamos el JSON que nos envía NestJS
        final data = jsonDecode(response.body);

        // DEBUG: Ver qué llega del backend
        print('=== DEBUG AUTH ===');
        print('Response body: ${response.body}');
        print('====================');

        // Extraemos los roles - buscar en múltiples campos posibles
        List<String> roles = [];

        // Opción 1: role como array
        if (data['user']['role'] is List) {
          roles = List<String>.from(data['user']['role']);
        }
        // Opción 2: role como string único
        else if (data['user']['role'] != null) {
          roles = [data['user']['role'].toString()];
        }

        // Opción 3: roles como array
        if (roles.isEmpty && data['user']['roles'] is List) {
          roles = List<String>.from(data['user']['roles']);
        }

        // Extraer nombre del usuario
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

        print('=== ROLES PARSEADOS: $roles ===');
        print('=== NOMBRE USUARIO: $userName ===');

        return LoginResult(roles: roles, userName: userName);
      } else {
        // Si el servidor rechaza las credenciales (400, 401, 404, etc.)
        return null;
      }
    } catch (e) {
      throw Exception('Error de conexión con el servidor: $e');
    }
  }

  /// Verifica si un usuario existe por RUT o email
  /// Retorna true si existe, false si no existe, throws si hay error de conexión
  Future<bool> checkUser(String identifier) async {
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
        return data['exists'] == true && data['active'] == true;
      } else {
        return false;
      }
    } catch (e) {
      throw Exception('Error de conexión con el servidor: $e');
    }
  }
}
