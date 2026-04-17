import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/platform/location_service.dart';

/// Proveedor global que inyecta el LocationService en toda la app.
/// Permite que cualquier módulo (Visitas, Tickets, Escáner) valide el GPS fácilmente.
final locationServiceProvider = Provider<LocationService>((ref) {
  return LocationService();
});
