import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter/material.dart';

/// Define el tipo de punto en el mapa para determinar iconos y lógica
enum MapMarkerType {
  store,      // Local minorista
  maintenance, // Mantenimiento preventivo
  repair,      // Reparación técnica
  delivery,    // Entrega de productos/activos
  pickup,      // Retiro de productos/activos
  warehouse,   // Centro de distribución
}

/// Define la urgencia o estado del marcador para determinar colores
enum MapMarkerStatus {
  pending,
  inProgress,
  completed,
  urgent,
  normal,
}

/// Modelo unificado para cualquier punto en el ecosistema de mapas de FrioCheck
class FrioCheckMapMarker {
  final String id;
  final LatLng position;
  final String title;
  final String address;
  final MapMarkerType type;
  final MapMarkerStatus status;
  
  // Metadatos adicionales para la tarjeta de detalle
  final String? distanceText;
  final String? mainTaskText; // ej: "Entrega de 5 vitrinas" o "Falla en motor"
  final String? phoneNumber;
  final String? contactName;
  final Map<String, dynamic>? rawData; // Datos originales por si se necesitan en navegación

  FrioCheckMapMarker({
    required this.id,
    required this.position,
    required this.title,
    required this.address,
    required this.type,
    this.status = MapMarkerStatus.normal,
    this.distanceText,
    this.mainTaskText,
    this.phoneNumber,
    this.contactName,
    this.rawData,
  });

  /// Determina el color del marcador basado en el estado
  double get markerHue {
    switch (status) {
      case MapMarkerStatus.urgent:
        return BitmapDescriptor.hueRed;
      case MapMarkerStatus.completed:
        return BitmapDescriptor.hueGreen;
      case MapMarkerStatus.inProgress:
        return BitmapDescriptor.hueAzure;
      case MapMarkerStatus.pending:
      default:
        return type == MapMarkerType.pickup 
            ? BitmapDescriptor.hueYellow 
            : BitmapDescriptor.hueCyan;
    }
  }

  /// Color de UI para badges y textos
  Color get statusColor {
    switch (status) {
      case MapMarkerStatus.urgent:
        return Colors.redAccent;
      case MapMarkerStatus.completed:
        return const Color(0xFF10B981); // Verde éxito
      case MapMarkerStatus.inProgress:
        return const Color(0xFF00B4D8);
      default:
        return const Color(0xFF9BA4B5);
    }
  }
}
