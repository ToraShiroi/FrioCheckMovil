import 'package:http/http.dart' as http;
import 'dart:convert';

class ApiService {
  // Si pruebas en el emulador de Android, usa esta IP local en vez de localhost
  final String baseUrl = 'http://10.0.2.2:3000/api'; 

  // Función para obtener las máquinas registradas
  Future<List<dynamic>> obtenerMaquinas() async {
    final url = Uri.parse('$baseUrl/maquinas');

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final datos = jsonDecode(response.body);
        return datos; // Retorna la lista de activos
      } else {
        throw Exception('Error al cargar los datos: ${response.statusCode}');
      }
    } catch (e) {
      print('Error de conexión con el servidor: $e');
      return [];
    }
  }
}