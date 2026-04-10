import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ApiService {
  final String baseUrl =
      'https://app-friocheck-api-prod-v2.azurewebsites.net/api';
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  // Obtener el token almacenado
  Future<String?> getToken() async {
    try {
      final token = await _storage.read(key: 'auth_token');
      return token;
    } catch (e) {
      debugPrint('Error al obtener token: $e');
      return null;
    }
  }

  /// ========================================================
  /// ESCANEAR MÁQUINA POR NFC (Fix Aplicado)
  /// Esta función reemplaza a las dos anteriores para evitar confusión.
  /// Usa la ruta /v1/machines/nfc/:id que ya funciona con nfc_tags.
  /// ========================================================
  Future<Map<String, dynamic>?> scanMachineByNfc(
      String nfcId, double? latitude, double? longitude) async {
    try {
      final token = await getToken();
      if (token == null) {
        return {'found': false, 'error': 'NO_TOKEN'};
      }

      // IMPORTANTE: Usamos el ID directamente en la URL como espera el fix del backend
      final url = Uri.parse('$baseUrl/v1/machines/nfc/$nfcId');
      
      debugPrint('DEBUG API: Token: ${token.substring(0, 10)}...');
      debugPrint('DEBUG API: URL: $url');

      // Si el backend requiere lat/lng, se pueden enviar como query parameters en el GET
      // o el backend puede haber habilitado un POST en esa misma ruta. 
      // Basado en tus logs anteriores, usaremos GET que es la ruta del fix:
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        debugPrint('DEBUG API: Éxito: $data');
        
        return {
          'found': data['found'] ?? true,
          'machine': data['machine'], // Aquí vienen los datos para el mapa
          'error': null,
        };
      } else if (response.statusCode == 404) {
        debugPrint('DEBUG API Error 404: Tag no vinculado');
        return {
          'found': false, 
          'error': 'Esta tarjeta NFC no está registrada en tu empresa.', 
          'details': 404
        };
      } else {
        debugPrint('DEBUG API Error ${response.statusCode}: ${response.body}');
        return {
          'found': false, 
          'error': 'Error de servidor. Intenta de nuevo.', 
          'details': response.statusCode
        };
      }
    } catch (e) {
      debugPrint('Error de red en scanMachineByNfc: $e');
      return {'found': false, 'error': 'NETWORK_ERROR'};
    }
  }

  /// ========================================================
  /// LISTADO GENERAL DE MÁQUINAS
  /// ========================================================
  Future<List<dynamic>> obtenerMaquinas() async {
    final url = Uri.parse('$baseUrl/maquinas');
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Error al cargar máquinas: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error de conexión: $e');
      return [];
    }
  }

  /// ========================================================
  /// CREAR TICKET (REPORTE DE INCIDENCIA)
  /// ========================================================
  Future<bool> crearTicket({
    required String title,
    required String description,
    required String priority,
    String? assetId,
    String? assignedToId,
  }) async {
    try {
      final token = await getToken();
      if (token == null) return false;

      final url = Uri.parse('$baseUrl/v1/tickets');
      final body = {
        "title": title,
        "description": description,
        if (assetId != null) "assetId": assetId,
        if (assignedToId != null) "assignedToId": assignedToId,
        "priority": priority, // e.g., "high", "medium", "low"
      };

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(body),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 201 || response.statusCode == 200) {
        debugPrint('Ticket creado exitosamente: ${response.body}');
        return true;
      } else {
        debugPrint('Error al crear ticket - Code ${response.statusCode}: ${response.body}');
        return false;
      }
    } catch (e) {
      debugPrint('Excepción al crear ticket: $e');
      return false;
    }
  }

  /// ========================================================
  /// OBTENER LOS SECTORES (LOCALES MINORISTAS) PARA EL MAPA
  /// ========================================================
  Future<List<Map<String, dynamic>>> obtenerMinoristasMapa() async {
    try {
      final token = await getToken();
      if (token == null) {
        debugPrint('=== OBTENER SECTORES: TOKEN NULL ===');
        return [];
      }

      // El baseUrl ya tiene /api integrado en la app o se la autocompleta mal
      final url = Uri.parse('$baseUrl/v1/sectors');
      debugPrint('=== GET SECTORES API: $url ===');
      
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 10));

      debugPrint('=== RESPONSE STATUS SECTORES: ${response.statusCode} ===');

      if (response.statusCode == 200) {
        debugPrint('=== BODY SECTORES RECIBIDO: ${response.body} ===');
        final decoded = jsonDecode(response.body);
        
        // Manejar tanto array directo como objeto paginado o envuelto en "data"
        List<dynamic> dataArray = [];
        if (decoded is List) {
          dataArray = decoded;
        } else if (decoded is Map && decoded.containsKey('data')) {
          dataArray = decoded['data'];
        } else if (decoded is Map && decoded.containsKey('items')) {
          dataArray = decoded['items'];
        }

        debugPrint('=== SECTORES ENCONTRADOS: ${dataArray.length} ===');
        final List<Map<String, dynamic>> clientesMapa = [];

        for (var item in dataArray) {
          final sector = item as Map<String, dynamic>;
          
          bool hasCoordenadas = false;
          double lat = 0.0;
          double lng = 0.0;

          if (sector['latitude'] != null || sector['lat'] != null) {
            final latVal = sector['latitude'] ?? sector['lat'];
            final lngVal = sector['longitude'] ?? sector['lng'];
            
            if (latVal != null && lngVal != null) {
              lat = double.tryParse(latVal.toString()) ?? 0.0;
              lng = double.tryParse(lngVal.toString()) ?? 0.0;
              if (lat != 0.0 && lng != 0.0) hasCoordenadas = true;
            }
          }
          
          if (!hasCoordenadas) {
             debugPrint('ALERTA: Sector sin coordenadas válidas. JSON Recibido: ${sector.keys.toList()} -> Valores: lat=${sector['latitude']} / ${sector['lat']} lng=${sector['longitude']} / ${sector['lng']}');
          }

          if (hasCoordenadas) {
            clientesMapa.add({
              'id': sector['id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
              'name': sector['name'] ?? 'Local sin nombre',
              'address': sector['address'] ?? 'Sin dirección',
              'distance': '---',
              'lat': lat,
              'lng': lng,
              'status': 'pendiente',
            });
          } else {
             debugPrint('Omitido sector ${sector['name']} por no tener coordenadas.');
          }
        }
        return clientesMapa;
      } else {
         debugPrint('=== BODY (ERROR): ${response.body} ===');
      }
      return [];
    } catch (e) {
      debugPrint('=== CATCH ERROR EN SECTORES (/api/v1/sectors): $e ===');
      return [];
    }
  }

  /// ========================================================
  /// OBTENER TICKETS ASIGNADOS AL TÉCNICO (Ruta del Día)
  /// ========================================================
  Future<List<Map<String, dynamic>>> obtenerTicketsTecnico() async {
    try {
      final token = await getToken();
      if (token == null) return [];

      final url = Uri.parse('$baseUrl/v1/tickets');
      debugPrint('=== GET TICKETS TÉCNICO API: $url ===');

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        debugPrint('=== RAW TICKETS RECEIVED: ${response.body} ===');
        final decoded = jsonDecode(response.body);
        List<dynamic> dataArray = [];
        if (decoded is List) {
          dataArray = decoded;
        } else if (decoded is Map && decoded.containsKey('data')) {
          dataArray = decoded['data'];
        } else if (decoded is Map && decoded.containsKey('items')) {
          dataArray = decoded['items'];
        }

        final List<Map<String, dynamic>> tickets = [];
        for (var item in dataArray) {
          final ticket = item as Map<String, dynamic>;
          
          // Mapeo flexible para coordenadas (lat/latitude, lng/longitude)
          double lat = 0.0;
          double lng = 0.0;
          
          final rawLat = ticket['latitude'] ?? ticket['lat'];
          final rawLng = ticket['longitude'] ?? ticket['lng'];

          if (rawLat != null && rawLng != null) {
            lat = double.tryParse(rawLat.toString()) ?? 0.0;
            lng = double.tryParse(rawLng.toString()) ?? 0.0;
          } else if (ticket['asset'] != null) {
            final asset = ticket['asset'] as Map<String, dynamic>;
            final assetLat = asset['latitude'] ?? asset['lat'];
            final assetLng = asset['longitude'] ?? asset['lng'];
            if (assetLat != null && assetLng != null) {
              lat = double.tryParse(assetLat.toString()) ?? 0.0;
              lng = double.tryParse(assetLng.toString()) ?? 0.0;
            }
          }

          // Mapeo flexible para nombres (client_name, clientName)
          final clientName = ticket['client_name'] ?? ticket['clientName'];
          final locationName = ticket['asset'] != null ? (ticket['asset']['location_name'] ?? ticket['asset']['locationName']) : null;
          final title = ticket['title'] ?? 'Incidencia sin título';
          
          tickets.add({
            'id': ticket['id']?.toString() ?? 'N/A',
            'name': clientName ?? locationName ?? 'Local no especificado',
            'address': ticket['address'] ?? (ticket['asset'] != null ? ticket['asset']['address'] : 'Sin dirección'),
            'issue': title,
            'urgency': (ticket['priority'] ?? 'low').toString().toUpperCase(),
            'status': (ticket['status'] ?? 'PENDIENTE').toString().toUpperCase(),
            'time': ticket['scheduled_time'] ?? ticket['scheduledTime'] ?? '', 
            'lat': lat,
            'lng': lng,
          });
        }
        debugPrint('=== TICKETS MAPEADOS: ${tickets.length} ===');
        return tickets;
      }
      return [];
    } catch (e) {
      debugPrint('Error en obtenerTicketsTecnico: $e');
      return [];
    }
  }

  /// ========================================================
  /// BUSCAR MÁQUINA POR SERIAL (Para Reemplazo NFC)
  /// ========================================================
  Future<Map<String, dynamic>?> getMachineBySerial(String serial) async {
    // FALLBACK DE PRUEBA (MODO TEST)
    if (serial == 'SN-RF-00001') {
      return {
        'found': true,
        'machine': {
          'nfc_id': 'eda94cc6-2f1b-465c-8881-6d479c2ab452',
          'asset_sn': 'SN-RF-00001',
          'nfc_code': 'NFC-68212T',
          'type': 'NTAG215',
          'name': 'Congeladora Master (Prueba)',
          'location_name': 'Mini Market Los Pinos',
        }
      };
    }

    try {
      final token = await getToken();
      if (token == null) return null;

      // Asumimos endpoint /v1/machines/serial/:serial
      final url = Uri.parse('$baseUrl/v1/machines/serial/$serial');
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'found': true,
          'machine': data['machine'] ?? data,
        };
      }
      return {'found': false, 'error': 'No se encontró la máquina.'};
    } catch (e) {
      debugPrint('Error en getMachineBySerial: $e');
      return {'found': false, 'error': 'Error de red.'};
    }
  }
}