import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
class ApiService {
  final String baseUrl =
      'https://friocheck-api-b9eqhbd5ddevfbat.canadacentral-01.azurewebsites.net/api';
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  Future<String?> getToken() async {
    try {
      final token = await _storage.read(key: 'auth_token');
      return token;
    } catch (e) {
      print('Error al obtener token: $e');
      return null;
    }
  }
  // ========================
  // ESCANEAR MÁQUINA POR NFC (POST)
  // ========================
  Future<Map<String, dynamic>?> scanMachineByNfc(
      String nfcId, double? latitude, double? longitude) async {
    try {
      final token = await getToken();
      if (token == null) {
        return {'found': false, 'error': 'NO_TOKEN'};
      }
      print('DEBUG API: Token usado: ${token.substring(0, 20)}...');
      print('DEBUG API: POST URL: $baseUrl/v1/machines/read');
      final response = await http
          .post(
            Uri.parse('$baseUrl/v1/machines/read'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: jsonEncode({
              'nfcId': nfcId,
              if (latitude != null) 'latitude': latitude,
              if (longitude != null) 'longitude': longitude,
            }),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('DEBUG API: scanMachineByNfc response: $data');
        return {
          'found': data['found'] ?? true,
          'machine': data['machine'],
          'error': data['error'],
        };
      } else {
        print(
            'DEBUG API: scanMachineByNfc statusCode: ${response.statusCode}, body: ${response.body}');
        return {'found': false, 'error': 'SERVER_ERROR'};
      }
    } catch (e) {
      print('Error en scanMachineByNfc: $e');
      return {'found': false, 'error': 'NETWORK_ERROR'};
    }
  }
  // ========================
  // LEER MÁQUINA POR NFC (GET - anterior)
  // ========================
  Future<Map<String, dynamic>?> getMachineByNfc(String nfcTagId) async {
    try {
      final token = await getToken();
      if (token == null) {
        return {'found': false, 'error': 'NO_TOKEN'};
      }
      print('DEBUG API: Token usado: ${token.substring(0, 20)}...');
      print('DEBUG API: URL: $baseUrl/v1/machines/nfc/$nfcTagId');
      final response = await http.get(
        Uri.parse('$baseUrl/v1/machines/nfc/$nfcTagId'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('DEBUG API: getMachineByNfc response: $data');
        return {
          'found': data['found'] ?? true,
          'machine': data['machine'],
          'error': data['error'],
        };
      } else {
        print(
            'DEBUG API: getMachineByNfc statusCode: ${response.statusCode}, body: ${response.body}');
        return {'found': false, 'error': 'SERVER_ERROR'};
      }
    } catch (e) {
      print('Error en getMachineByNfc: $e');
      return {'found': false, 'error': 'NETWORK_ERROR'};
    }
  }
  Future<List<dynamic>> obtenerMaquinas() async {
    final url = Uri.parse('$baseUrl/maquinas');
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final datos = jsonDecode(response.body);
        return datos;
      } else {
        throw Exception('Error al cargar los datos: ${response.statusCode}');
      }
    } catch (e) {
      print('Error de conexión con el servidor: $e');
      return [];
    }
  }
}