enum RouteStopStatus {
  pending,
  inProgress,
  completed,
  failed;

  String get displayName {
    switch (this) {
      case RouteStopStatus.pending:
        return 'Pendiente';
      case RouteStopStatus.inProgress:
        return 'En Proceso';
      case RouteStopStatus.completed:
        return 'Completado';
      case RouteStopStatus.failed:
        return 'Fallido';
    }
  }
}

enum RouteStopType {
  visit,
  maintenance,
  repair,
  delivery,
  pickup;

  String get displayName {
    switch (this) {
      case RouteStopType.visit:
        return 'Visita Comercial';
      case RouteStopType.maintenance:
        return 'Mantenimiento';
      case RouteStopType.repair:
        return 'Reparación';
      case RouteStopType.delivery:
        return 'Entrega';
      case RouteStopType.pickup:
        return 'Retiro';
    }
  }
}

// Este es el modelo unificado para cualquier "parada" en una ruta.
// Ya sea una visita de ventas, una reparación técnica o una entrega, todo se traduce a un RouteStop.
class RouteStop {
  final String id;
  final String name;
  final String address;
  final double latitude;
  final double longitude;
  final RouteStopStatus status;
  final RouteStopType type;
  final String? description;
  final String? scheduledTime;
  final String? contactName;
  final String? contactPhone;
  final Map<String, dynamic>? rawData; // Para compatibilidad con datos extra

  RouteStop({
    required this.id,
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.status,
    required this.type,
    this.description,
    this.scheduledTime,
    this.contactName,
    this.contactPhone,
    this.rawData,
  });

  /// Factory para mapear desde el modelo de 'Store' (Vendedor).
  // Aquí convertimos los datos crudos de una tienda en una parada de ruta comercial.
  factory RouteStop.fromStoreMap(Map<String, dynamic> map) {
    return RouteStop(
      id: map['id']?.toString() ?? '',
      name: map['name'] ?? 'Local sin nombre',
      address: map['address'] ?? 'Sin dirección',
      latitude: (map['lat'] as num?)?.toDouble() ?? 0.0,
      longitude: (map['lng'] as num?)?.toDouble() ?? 0.0,
      status: _parseStatus(map['status']),
      type: RouteStopType.visit,
      contactName: map['contact'],
      contactPhone: map['phone'],
      rawData: map,
    );
  }

  /// Factory para mapear desde el modelo de 'Ticket' (Técnico).
  // Convierte un ticket de incidencia en una parada técnica (Mantenimiento o Reparación).
  factory RouteStop.fromTicketMap(Map<String, dynamic> map) {
    final priority = map['urgency']?.toString().toUpperCase();
    final type = priority == 'MAINTENANCE' ? RouteStopType.maintenance : RouteStopType.repair;

    return RouteStop(
      id: map['id']?.toString() ?? '',
      name: map['name'] ?? 'Incidencia',
      address: map['address'] ?? 'Sin dirección',
      latitude: (map['lat'] as num?)?.toDouble() ?? 0.0,
      longitude: (map['lng'] as num?)?.toDouble() ?? 0.0,
      status: _parseStatus(map['status']),
      type: type,
      description: map['issue'],
      scheduledTime: map['time'],
      rawData: map,
    );
  }

  /// Factory para mapear desde el modelo de 'Order/Delivery' (Transportista)
  factory RouteStop.fromOrderMap(Map<String, dynamic> map) {
    final rawType = map['type']?.toString().toUpperCase();
    final type = rawType == 'RETIRO' ? RouteStopType.pickup : RouteStopType.delivery;

    return RouteStop(
      id: map['id']?.toString() ?? '',
      name: map['client'] ?? 'Cliente',
      address: map['address'] ?? 'Sin dirección',
      latitude: (map['lat'] as num?)?.toDouble() ?? 0.0,
      longitude: (map['lng'] as num?)?.toDouble() ?? 0.0,
      status: _parseStatus(map['status']),
      type: type,
      description: map['task'],
      scheduledTime: map['time'],
      rawData: map,
    );
  }

  // Método de utilidad para parsear estados lógicos complejos a nuestro enum unificado.
  static RouteStopStatus _parseStatus(dynamic status) {
    final s = status?.toString().toLowerCase();
    if (s == 'completed' || s == 'completado' || s == 'closed' || s == 'visitado') {
      return RouteStopStatus.completed;
    }
    if (s == 'in_progress' || s == 'en_progreso' || s == 'en proceso' || s == 'active') {
      return RouteStopStatus.inProgress;
    }
    if (s == 'failed' || s == 'fallido' || s == 'sin_exito') {
      return RouteStopStatus.failed;
    }
    return RouteStopStatus.pending;
  }
}
