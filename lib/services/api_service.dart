import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../features/shared/domain/route_stop_model.dart';

// Este es nuestro "brazo" para hablar con el mundo exterior (la API).
// Centralizamos todo aquí para que, si el backend cambia la URL o los nombres de los campos, 
// solo tengamos que tocar este archivo y no media aplicación.
class ApiService {
  // La URL base de producción en Azure. ¡Ojo con cambiar esto!
  // 🚨 CONFIGURACIÓN: Inserte aquí la URL base de su servidor API (ej. https://api.su-dominio.com/api)
  final String baseUrl = 'https://app-friocheck-api-prod-v2.azurewebsites.net/api';
  
  // Usamos SecureStorage porque los tokens de sesión no deben guardarse en plano por seguridad.
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  // Esta función es vital. Antes de cada llamada, venimos aquí a por el token.
  // Si no hay token, el usuario probablemente tenga que volver a loguearse.
  Future<String?> getToken() async {
    try {
      final token = await _storage.read(key: 'auth_token');
      return token;
    } catch (e) {
      debugPrint('Error al obtener token desde el storage: $e');
      return null;
    }
  }

  /// Esta es la función principal del escaneo. 
  /// Recibe el ID del tag NFC y las coordenadas (si se tienen).
  Future<Map<String, dynamic>?> scanMachineByNfc(
      String nfcId, double? latitude, double? longitude) async {
    try {
      // Primero, el token. Sin permiso no hay respuesta.
      final token = await getToken();
      if (token == null) {
        return {'found': false, 'error': 'NO_TOKEN'};
      }

      // Montamos la URL. Si hay GPS, se lo pasamos como parámetros para que el backend sepa dónde se hizo el escaneo.
      String urlString = '$baseUrl/v1/machines/nfc/$nfcId';
      
      if (latitude != null && longitude != null) {
        urlString += '?lat=$latitude&lng=$longitude';
      }

      final url = Uri.parse(urlString);
      
      debugPrint('DEBUG API URL: $url');

      // Lanzamos el GET. Metemos el token en el Authorization Header (Bearer).
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 10)); // Si en 10s no responde, cancelamos.

      debugPrint('Respuesta raw del servidor: ${response.statusCode}');

      if (response.statusCode == 200) {
        // Si todo va bien (200), decodificamos el JSON.
        final data = jsonDecode(response.body);
        final machine = data['machine'] ?? data;
        
        // Aquí normalizamos los datos antes de devolverlos. 
        // Así nos aseguramos de que la UI siempre vea los mismos nombres de campos.
        return {
          'found': data['found'] ?? true,
          'machine': _normalizeMachineData(machine, nfcId),
          'error': null,
        };
      } else if (response.statusCode == 404) {
        // El tag está registrado pero no tiene una máquina asignada en la DB.
        return {
          'found': false, 
          'error': 'No se encontró información vinculada a este identificador.', 
          'details': 404
        };
      } else {
        // Errores genéricos 500, 401, etc.
        debugPrint('Error de servidor ${response.statusCode}: ${response.body}');
        return {
          'found': false, 
          'error': 'Error de servidor (${response.statusCode}).', 
          'details': response.statusCode
        };
      }
    } catch (e) {
      // Si falla internet o el parseo, manejamos la excepción aquí.
      debugPrint('Error de red al escanear NFC ($nfcId): $e');
      return {'found': false, 'error': 'NETWORK_ERROR'};
    }
  }

  /// Aquí enviamos un reporte de falla (Ticket). Es un POST porque creamos algo nuevo.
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
      
      // El body es un mapa normal de Dart que luego codificamos a JSON.
      final body = {
        "title": title,
        "description": description,
        if (assetId != null) "assetId": assetId,
        if (assignedToId != null) "assignedToId": assignedToId,
        "priority": priority, 
      };

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(body), // ¡IMPORTANTE! El backend solo entiende JSON.
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 201 || response.statusCode == 200) {
        debugPrint('Ticket creado OK');
        return true;
      } else {
        debugPrint('Error al crear ticket ${response.statusCode}: ${response.body}');
        return false;
      }
    } catch (e) {
      debugPrint('No se pudo crear el ticket por un error inesperado: $e');
      return false;
    }
  }

  /// Trae todos los locales (puntos de venta) para pintarlos en el mapa.
  Future<List<RouteStop>> obtenerMinoristasMapa() async {
    try {
      final token = await getToken();
      if (token == null) return [];

      final url = Uri.parse('$baseUrl/v1/stores');
      
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        List<dynamic> dataArray = [];
        
        // Manejamos los tres formatos posibles que nos manda el backend (List, {data: []} o {items: []})
        // Así la app no "crushea" si el backend cambia la estructura de respuesta.
        if (decoded is List) {
          dataArray = decoded;
        } else if (decoded is Map && decoded.containsKey('data')) {
          dataArray = decoded['data'];
        } else if (decoded is Map && decoded.containsKey('items')) {
          dataArray = decoded['items'];
        }

        final List<RouteStop> paradas = [];
        for (var item in dataArray) {
          final store = item as Map<String, dynamic>;
          
          // Sacamos las coordenadas, probando varios nombres por si acaso.
          final latVal = store['latitude'] ?? store['lat'];
          final lngVal = store['longitude'] ?? store['lng'];
          
          final double lat = double.tryParse(latVal.toString()) ?? 0.0;
          final double lng = double.tryParse(lngVal.toString()) ?? 0.0;

          // Solo añadimos al mapa las paradas que tengan coordenadas válidas.
          if (lat != 0.0 && lng != 0.0) {
            paradas.add(RouteStop.fromStoreMap({
              ...store,
              'lat': lat,
              'lng': lng,
              'contact': store['contact_name'] ?? store['manager_name'] ?? store['manager'],
              'phone': store['phone'] ?? store['phone_number'],
            }));
          }
        }
        return paradas;
      }
      return [];
    } catch (e) {
      debugPrint('Error en el mapa de minoristas: $e');
      return [];
    }
  }

  /// ========================================================
  /// OBTENER TICKETS ASIGNADOS AL TÉCNICO (Ruta del Día)
  /// ========================================================
  Future<List<RouteStop>> obtenerTicketsTecnico() async {
    try {
      final token = await getToken();
      if (token == null) return [];

      final url = Uri.parse('$baseUrl/v1/tickets');

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        List<dynamic> dataArray = [];
        if (decoded is List) {
          dataArray = decoded;
        } else if (decoded is Map && decoded.containsKey('data')) {
          dataArray = decoded['data'];
        } else if (decoded is Map && decoded.containsKey('items')) {
          dataArray = decoded['items'];
        }

        final List<RouteStop> tickets = [];
        for (var item in dataArray) {
          final ticketData = item as Map<String, dynamic>;
          double lat = 0.0;
          double lng = 0.0;
          
          final rawLat = ticketData['latitude'] ?? ticketData['lat'];
          final rawLng = ticketData['longitude'] ?? ticketData['lng'];

          if (rawLat != null && rawLng != null) {
            lat = double.tryParse(rawLat.toString()) ?? 0.0;
            lng = double.tryParse(rawLng.toString()) ?? 0.0;
          } else if (ticketData['asset'] != null) {
            final asset = ticketData['asset'] as Map<String, dynamic>;
            final assetLat = asset['latitude'] ?? asset['lat'];
            final assetLng = asset['longitude'] ?? asset['lng'];
            if (assetLat != null && assetLng != null) {
              lat = double.tryParse(assetLat.toString()) ?? 0.0;
              lng = double.tryParse(assetLng.toString()) ?? 0.0;
            }
          }

          final clientName = ticketData['client_name'] ?? ticketData['clientName'];
          final locationName = ticketData['asset'] != null ? (ticketData['asset']['location_name'] ?? ticketData['asset']['locationName']) : null;
          
          tickets.add(RouteStop.fromTicketMap({
            ...ticketData,
            'name': clientName ?? locationName ?? 'Local no especificado',
            'address': ticketData['address'] ?? (ticketData['asset'] != null ? ticketData['asset']['address'] : 'Sin dirección'),
            'issue': ticketData['title'] ?? 'Incidencia',
            'urgency': (ticketData['priority'] ?? 'low').toString().toUpperCase(),
            'status': (ticketData['status'] ?? 'PENDIENTE').toString().toUpperCase(),
            'time': ticketData['scheduled_time'] ?? ticketData['scheduledTime'] ?? '', 
            'lat': lat,
            'lng': lng,
          }));
        }
        return tickets;
      }
      return [];
    } catch (e) {
      debugPrint('Error en obtenerTicketsTecnico: $e');
      return [];
    }
  }

  Future<Map<String, dynamic>?> getMachineById(String id) async {
    try {
      final token = await getToken();
      if (token == null) return null;

      final url = Uri.parse('$baseUrl/v1/machines/$id');
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final dynamic rawData = data['machine'] ?? data;
        return _normalizeMachineData(rawData is List ? rawData.first : rawData, id);
      }
      return null;
    } catch (e) {
      debugPrint('Error en getMachineById: $e');
      return null;
    }
  }

  /// Busca una máquina por su número de serie físico.
  /// Muy útil cuando el NFC falla o no existe.
  Future<Map<String, dynamic>?> getMachineBySerial(String serial) async {
    try {
      final token = await getToken();
      if (token == null) return {'found': false, 'error': 'NO_TOKEN'};

      final url = Uri.parse('$baseUrl/v1/machines/$serial');
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 10));

      debugPrint('Respuesta por serial ($serial): ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final dynamic rawData = data['machine'] ?? data;
        return {
          'found': true,
          'machine': _normalizeMachineData(rawData is List ? rawData.first : rawData, serial),
        };
      } else if (response.statusCode == 404) {
        return {'found': false, 'error': 'No se encontró la máquina.'};
      } else {
        return {'found': false, 'error': 'Error de backend (${response.statusCode})'};
      }
    } catch (e) {
      debugPrint('Error de conexión al buscar serial: $e');
      return {'found': false, 'error': 'Error de conexión.'};
    }
  }

  /// ESTA FUNCIÓN ES LA MÁS IMPORTANTE PARA LA UI.
  /// El backend es un poco caótico con los nombres (store_id, Store Name, etc).
  /// Aquí "limpiamos" el objeto para que siempre tenga campos coherentes:
  /// - id, location_name, address, asset_sn, etc.
  Map<String, dynamic> _normalizeMachineData(Map<String, dynamic> machine, String fallbackSerial) {
    // Función interna para ignorar strings vacíos o "null" de texto.
    String? _getValid(dynamic val) {
      if (val == null) return null;
      final str = val.toString().trim();
      if (str.isEmpty || str.toLowerCase() == 'null' || str.toLowerCase() == 'undefined') return null;
      return str;
    }

    // Buscamos los datos de la tienda donde está la máquina.
    final storeObj = machine['store'] is Map ? machine['store'] : {};
    final storeId = machine['storeId'] ?? machine['store_id'] ?? storeObj['id'] ?? machine['sectorId'];
    
    // Resolvemos el nombre del local con prioridades.
    final storeName = _getValid(storeObj['name']) ?? 
                      _getValid(machine['storeName']) ?? 
                      _getValid(machine['store_name']) ?? 
                      _getValid(machine['Store Name']) ?? 
                      _getValid(machine['name']) ?? 
                      'Sucursal no especificada';
    
    // Devolvemos el mapa "limpio" y listo para usarse en cualquier pantalla.
    return {
      ...machine,
      'id': machine['id'],
      'location_name': storeName,
      'name': machine['model'] ?? machine['name'] ?? 'Equipo genérico',
      'asset_sn': machine['serialNumber'] ?? machine['serial_number'] ?? machine['serial'] ?? fallbackSerial,
      'address': _getValid(machine['address']) ?? _getValid(storeObj['address']) ?? 'Sin dirección',
      'phone': _getValid(machine['phone']) ?? _getValid(storeObj['phone']) ?? _getValid(storeObj['retailerPhone']) ?? '---',
      'email': _getValid(machine['email']) ?? _getValid(storeObj['email']) ?? _getValid(storeObj['retailerEmail']) ?? '---',
      'storeId': storeId,
      'tenant_id': machine['tenantId'] ?? machine['tenant_id'] ?? storeObj['tenantId'] ?? '',
    };
  }

  // Esta función vincula un Tag NFC físico con una máquina en el sistema.
  // Es la que usamos en la pantalla de "Vincular" cuando el técnico pega el sticker.
  Future<bool> updateMachineNfc(String machineId, String nfcTagId) async {
    try {
      debugPrint('Vinculando: Maquina $machineId <-> Tag $nfcTagId');
      final token = await getToken();
      final url = Uri.parse('$baseUrl/v1/machines/$machineId');
      final body = {"nfcTagId": nfcTagId};
      
      // Usamos PATCH porque solo queremos cambiar un campito (el nfcTag).
      final response = await http.patch(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(body),
      ).timeout(const Duration(seconds: 10));

      return (response.statusCode == 200 || response.statusCode == 204);
    } catch (e) {
      debugPrint('Fallo épico al vincular NFC: $e');
      return false;
    }
  }

  Future<bool> updateMachineStatus(String machineId, String status) async {
    try {
      debugPrint('DEBUG API: Actualizando Estado Máquina $machineId -> $status');
      final token = await getToken();
      if (token == null) return false;

      final url = Uri.parse('$baseUrl/v1/machines/$machineId');
      final body = {"status": status};
      
      final response = await http.patch(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(body),
      ).timeout(const Duration(seconds: 10));

      debugPrint('DEBUG API: Resultado actualización estado -> ${response.statusCode}');
      return (response.statusCode == 200 || response.statusCode == 204);
    } catch (e) {
      debugPrint('Error en updateMachineStatus: $e');
      return false;
    }
  }

  Future<Map<String, dynamic>?> getNfcTagByMachineId(String machineId) async {
    try {
      final token = await getToken();
      if (token == null) return null;
      final url = Uri.parse('$baseUrl/v1/nfc-tags/machine/$machineId');
      final response = await http.get(
        url, 
        headers: {'Authorization': 'Bearer $token'}
      ).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) return jsonDecode(response.body);
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<Map<String, dynamic>?> getStoreById(String storeId) async {
    try {
      final token = await getToken();
      if (token == null) return null;
      final url = Uri.parse('$baseUrl/v1/stores/$storeId');
      final response = await http.get(
        url, 
        headers: {'Authorization': 'Bearer $token'}
      ).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map && decoded.containsKey('data')) return decoded['data'];
        if (decoded is Map && decoded.containsKey('item')) return decoded['item'];
        return decoded;
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<List<dynamic>> getMachinesByStoreId(String storeId) async {
    try {
      final token = await getToken();
      final url = Uri.parse('$baseUrl/v1/stores/$storeId/machines');
      final response = await http.get(
        url, 
        headers: token != null ? {'Authorization': 'Bearer $token'} : {}
      ).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map && decoded.containsKey('data')) return decoded['data'];
        if (decoded is Map && decoded.containsKey('items')) return decoded['items'];
        if (decoded is List) return decoded;
        return [];
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  Future<List<dynamic>> getAllMachines() async {
    try {
      final token = await getToken();
      if (token == null) return [];
      
      final url = Uri.parse('$baseUrl/v1/machines');
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded is List) return decoded;
        if (decoded is Map && decoded.containsKey('data')) return decoded['data'];
        if (decoded is Map && decoded.containsKey('items')) return decoded['items'];
        return [];
      }
      return [];
    } catch (e) {
      debugPrint('Error en getAllMachines: $e');
      return [];
    }
  }
}