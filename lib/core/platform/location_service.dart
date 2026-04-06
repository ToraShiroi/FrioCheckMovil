import 'package:geolocator/geolocator.dart';

/// Servicio Core para manejar la validación GPS obligatoria en el sistema.
class LocationService {
  /// Solicita permisos y obtiene la latitud y longitud actuales con alta precisión.
  Future<Position> getCurrentLocation() async {
    try {
      bool serviceEnabled;
      LocationPermission permission;

      // 1. Verificar si el GPS físico del teléfono está encendido
      serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw Exception(
            'El servicio de GPS está apagado. Por favor, enciéndelo.');
      }

      // 2. Verificar los permisos de la aplicación
      permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw Exception('Los permisos de ubicación fueron denegados.');
        }
      }

      if (permission == LocationPermission.deniedForever) {
        throw Exception(
            'Los permisos de ubicación están denegados permanentemente. Actívalos en Ajustes.');
      }

      // 3. Retornar la posición con alta precisión para prevenir fraudes
      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
    } catch (e) {
      print('LocationService Error: $e');
      rethrow;
    }
  }
}
