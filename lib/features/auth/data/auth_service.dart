import 'dart:convert';
import 'package:http/http.dart' as http;

class AuthService {
  final String baseUrl = 'https://friocheck-api-b9eqhbd5ddevfbat.canadacentral-01.azurewebsites.net'; 

  /// Retorna el ROL del usuario (ej. 'TECHNICIAN', 'ADMIN') si es exitoso, o null si falla.
  Future<String?> login(String rut, String password) async {
    try {
      final url = Uri.parse('$baseUrl/api/v1/auth/login');
      
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'email': rut, 
          'password': password,
        }),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200 || response.statusCode == 201) {
        // Decodificamos el JSON que nos envía NestJS
        final data = jsonDecode(response.body);
        
        // Extraemos el rol del objeto "user" según la documentación de tu backend
        final role = data['user']['role']; 
        
        return role; // Retornamos el rol como String
      } else {
        // Si el servidor rechaza las credenciales (400, 401, 404, etc.)
        return null; 
      }
    } catch (e) {
      throw Exception('Error de conexión con el servidor: $e');
    }
  }
}