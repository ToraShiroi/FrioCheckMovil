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
        
        final machine = data['machine'] ?? data;
        
        return {
          'found': data['found'] ?? true,
          'machine': _normalizeMachineData(machine, nfcId),
          'error': null,
        };
      } else if (response.statusCode == 404) {
        debugPrint('DEBUG API Error 404: Tag no vinculado o máquina no encontrada');
        return {
          'found': false, 
          'error': 'No se encontró información vinculada a este identificador.', 
          'details': 404
        };
      } else if (response.statusCode == 500) {
        debugPrint('DEBUG API: Error 500 detectado en nfc v1. Intentando búsqueda por fallback...');
        // Si el NFC falla por el mismo error de DB, intentamos buscar en /maquinas 
        // asumiendo que el nfcId podría ser el serial o estar en la lista global.
        return await _getMachineBySerialFallback(nfcId);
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
    debugPrint('DEBUG API: Buscando máquina por serial: $serial');
    
    try {
      final token = await getToken();
      if (token == null) {
        debugPrint('DEBUG API Error: No se encontró token de autenticación');
        return {'found': false, 'error': 'Sesión expirada. Inicie sesión de nuevo.'};
      }

      final url = Uri.parse('$baseUrl/v1/machines/$serial');
      debugPrint('DEBUG API URL: $url');

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 10));

      debugPrint('DEBUG API RAW RESPONSE ($serial): ${response.statusCode} - ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final dynamic rawData = data['machine'] ?? data;
        
        return {
          'found': true,
          'machine': _normalizeMachineData(rawData is List ? rawData.first : rawData, serial),
        };
      } else if (response.statusCode == 404) {
        return {'found': false, 'error': 'No se encontró la máquina.'};
      } else if (response.statusCode == 500) {
        debugPrint('DEBUG API: Error 500 en endpoint específico. Intentando búsqueda alternativa...');
        return await _getMachineBySerialFallback(serial);
      } else {
        return {'found': false, 'error': 'Error del servidor (${response.statusCode})'};
      }
    } catch (e) {
      debugPrint('Error en getMachineBySerial: $e');
      return {'found': false, 'error': 'Error de conexión.'};
    }
  }

  // Fallback para buscar por serial si v1 falla
  Future<Map<String, dynamic>?> _getMachineBySerialFallback(String serial) async {
    try {
      final url = Uri.parse('$baseUrl/maquinas');
      debugPrint('DEBUG API Fallback: Consultando lista global en $url');
      
      final response = await http.get(url).timeout(const Duration(seconds: 15));
      debugPrint('DEBUG API Fallback RAW RESPONSE: ${response.statusCode} - ${response.body}');

      if (response.statusCode == 200) {
        final List<dynamic> machines = jsonDecode(response.body);
        
        final machine = machines.firstWhere(
          (m) {
            final mSerial = (m['serialNumber'] ?? m['serial_number'] ?? m['asset_sn'])?.toString().toUpperCase();
            return mSerial == serial.toUpperCase();
          },
          orElse: () => null,
        );

        if (machine != null) {
          return {
            'found': true,
            'machine': _normalizeMachineData(machine, serial),
          };
        } else {
          return {'found': false, 'error': 'No se encontró el serial $serial en la lista global.'};
        }
      } else {
        debugPrint('DEBUG API Fallback ERROR: Status ${response.statusCode} - ${response.body}');
        return {'found': false, 'error': 'El servidor de respaldo no respondió correctamente (${response.statusCode})'};
      }
    } catch (e) {
      debugPrint('DEBUG API Fallback EXCEPCIÓN: $e');
      return {'found': false, 'error': 'Falla crítica de conexión en el respaldo.'};
    }
  }

  // Auxiliar para normalizar datos de máquina (SOPORTA NUEVO ESQUEMA "Stores Name")
  Map<String, dynamic> _normalizeMachineData(Map<String, dynamic> machine, String fallbackSerial) {
    final storeId = machine['storeId'] ?? machine['store_id'] ?? machine['sectorId'] ?? machine['location_id'];
    final storeName = machine['storeName'] ?? machine['Store Name'] ?? machine['Stores Name'] ?? machine['name'] ?? 'Sucursal no especificada';
    
    return {
      ...machine,
      'id': machine['id'],
      'location_name': storeName,
      'name': machine['model'] ?? machine['name'] ?? 'Equipo genérico',
      'asset_sn': machine['serialNumber'] ?? machine['serial_number'] ?? machine['serial'] ?? fallbackSerial,
      'nfc_id': machine['id']?.toString() ?? 'Sin ID',
      'address': machine['address'] ?? machine['storeAddress'] ?? machine['Store Address'] ?? 'Sin dirección',
      'phone': machine['phone'] ?? machine['contactPhone'] ?? machine['Store Phone'] ?? '---',
      'email': machine['email'] ?? machine['storeEmail'] ?? machine['Store Email'] ?? '---',
      'storeId': storeId,
    };
  }

  /// ========================================================
  /// ACTUALIZAR NFC DE UNA MÁQUINA
  /// ========================================================
  Future<bool> updateMachineNfc(String machineId, String nfcTagId) async {
    try {
      final token = await getToken();
      if (token == null) return false;

      final url = Uri.parse('$baseUrl/v1/machines/$machineId');
      final body = {
        "nfcTagId": nfcTagId,
      };

      debugPrint('DEBUG API PATCH: URL: $url');
      debugPrint('DEBUG API PATCH: Body: $body');

      final response = await http.patch(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(body),
      ).timeout(const Duration(seconds: 10));

      debugPrint('DEBUG API PATCH RESPONSE: ${response.statusCode} - ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 204) {
        debugPrint('NFC actualizado en backend exitosamente');
        return true;
      } else {
        debugPrint('Error al actualizar NFC en backend - Code ${response.statusCode}: ${response.body}');
        return false;
      }
    } catch (e) {
      debugPrint('Excepción al actualizar NFC: $e');
      return false;
    }
  }

  /// ========================================================
  /// OBTENER TAG NFC POR ID DE MÁQUINA
  /// ========================================================
  Future<Map<String, dynamic>?> getNfcTagByMachineId(String machineId) async {
    try {
      final token = await getToken();
      if (token == null) return null;

      final url = Uri.parse('$baseUrl/v1/nfc-tags/machine/$machineId');
      final response = await http.get(
        url,
        headers: {
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 10));

      debugPrint('DEBUG API NFC TAG RESPONSE: ${response.statusCode} - ${response.body}');

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        debugPrint('Error al obtener NFC Tag - Code ${response.statusCode}');
        return null;
      }
    } catch (e) {
      debugPrint('Excepción al obtener NFC Tag: $e');
      return null;
    }
  }

  /// ========================================================
  /// OBTENER DETALLES DE UN SECTOR (LOCAL) POR ID
  /// ========================================================
  Future<Map<String, dynamic>?> getSectorById(String sectorId) async {
    try {
      final token = await getToken();
      if (token == null) return null;

      final url = Uri.parse('$baseUrl/v1/sectors/$sectorId');
      debugPrint('DEBUG API: Consultando Sector: $url');
      
      final response = await http.get(
        url,
        headers: {
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 10));

      debugPrint('DEBUG API SECTOR RESPONSE: ${response.statusCode} - ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data;
      }
      return null;
    } catch (e) {
      debugPrint('Error en getSectorById: $e');
      return null;
    }
  }

  /// ========================================================
  /// LISTAR MÁQUINAS POR STORE ID (Para contar vitrinas)
  /// ========================================================
  Future<List<dynamic>> getMachinesByStoreId(String storeId) async {
    try {
      final token = await getToken();
      
      final url = Uri.parse('$baseUrl/maquinas');
      debugPrint('DEBUG API: Intentando obtener máquinas desde ruta alternativa: $url');

      final response = await http.get(
        url,
        headers: token != null ? {'Authorization': 'Bearer $token'} : {},
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        List<dynamic> allMachines = [];
        
        if (decoded is List) {
          allMachines = decoded;
        } else if (decoded is Map && decoded.containsKey('data')) {
          allMachines = decoded['data'];
        } else if (decoded is Map && decoded.containsKey('items')) {
          allMachines = decoded['items'];
        }

        // Filtramos manualmente por storeId (o sectorId si el campo se llama distinto)
        final filtered = allMachines.where((m) {
          final mStoreId = (m['storeId'] ?? m['sectorId'] ?? m['location_id'])?.toString();
          return mStoreId == storeId;
        }).toList();
        
        debugPrint('DEBUG API: /maquinas retornó ${allMachines.length} totales. Filtradas para el local: ${filtered.length}');
        return filtered;
      } else {
        debugPrint('DEBUG API Error en /maquinas (${response.statusCode}): ${response.body}');
        // Si falla el alternativo, devolvemos vacío para no romper la pantalla
        return [];
      }
    } catch (e) {
      debugPrint('Error en getMachinesByStoreId (Fallback): $e');
      return [];
    }
  }
}