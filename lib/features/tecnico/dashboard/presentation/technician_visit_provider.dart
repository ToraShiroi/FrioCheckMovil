import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter/foundation.dart';
import '../../../../services/api_service.dart';
import '../../../../core/platform/location_service.dart';

enum MachineStatus { pendiente, enProgreso, listo }

class MachineState {
  final String id;
  final String name;
  final String sn;
  final MachineStatus status;

  MachineState({
    required this.id,
    required this.name,
    required this.sn,
    this.status = MachineStatus.pendiente,
  });

  MachineState copyWith({MachineStatus? status}) {
    return MachineState(
      id: id,
      name: name,
      sn: sn,
      status: status ?? this.status,
    );
  }
}

class TechnicianVisitNotifier extends StateNotifier<List<MachineState>> {
  TechnicianVisitNotifier() : super([]);

  // Carga inicial de datos reales
  void setMachines(List<MachineState> newMachines) {
    state = newMachines;
  }

  void clearMachines() {
    state = [];
  }

  void markAsInProgress(String id) {
    state = [
      for (final m in state)
        if (m.id == id) m.copyWith(status: MachineStatus.enProgreso) else m,
    ];
  }

  void markAsReady(String id) {
    state = [
      for (final m in state)
        if (m.id == id) m.copyWith(status: MachineStatus.listo) else m,
    ];
  }

  bool get areAllMachinesReady => state.every((m) => m.status == MachineStatus.listo);
}

final technicianVisitProvider = StateNotifierProvider<TechnicianVisitNotifier, List<MachineState>>((ref) {
  return TechnicianVisitNotifier();
});

// PROVIDER PARA TICKETS REALES
final ticketsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  return ApiService().obtenerTicketsTecnico();
});

// PROVIDER PARA TODOS LOS SECTORES (LOCALES)
final allSectorsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  return ApiService().obtenerMinoristasMapa();
});

// PROVIDER COMBINADO CON CÁLCULO DE DISTANCIA
final combinedTechnicianDataProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final tickets = await ref.watch(ticketsProvider.future);
  final sectors = await ref.watch(allSectorsProvider.future);
  
  // 1. Obtener ubicación actual para distancias
  Position? userPos;
  try {
    userPos = await LocationService().getCurrentLocation();
  } catch (e) {
    debugPrint('Error obteniendo ubicación para técnico: $e');
  }

  final Map<String, Map<String, dynamic>> combined = {};

  // 2. Procesar Sectores (Locales de logística/ventas)
  for (var s in sectors) {
    final key = s['name'].toString().toLowerCase();
    combined[key] = {
      ...s,
      'type': 'sector',
      'status': 'LOGISTICA',
      'issue': 'Información del Local',
    };
  }

  // 3. Procesar Tickets (Prioridad técnica)
  for (var t in tickets) {
    final key = t['name'].toString().toLowerCase();
    
    if (combined.containsKey(key)) {
      // Si el local ya existe, enriquecemos los datos pero mantenemos la esencia del ticket
      final existingSector = combined[key]!;
      combined[key] = {
        ...existingSector, // Mantener lat/lng del sector si el ticket no tiene
        ...t,              // El ticket manda en el resto (id, status, issue)
        'type': 'ticket',  // Escalamos a tipo ticket
      };
    } else {
      // Si es un ticket de un local que no está en la lista general (ej. ticket manual)
      combined[key] = {
        ...t,
        'type': 'ticket',
      };
    }
  }

  final List<Map<String, dynamic>> resultList = combined.values.toList();

  // 4. Calcular distancias reales
  for (var item in resultList) {
    if (userPos != null && item['lat'] != null && item['lng'] != null && item['lat'] != 0) {
      double distanceInMeters = Geolocator.distanceBetween(
        userPos.latitude,
        userPos.longitude,
        item['lat'],
        item['lng']
      );
      item['raw_distance'] = distanceInMeters;
      item['distance'] = _formatDistancia(distanceInMeters);
    } else {
      item['raw_distance'] = 999999.0;
      item['distance'] = '---';
    }
  }

  // 5. Ordenar por cercanía
  resultList.sort((a, b) => (a['raw_distance'] as double).compareTo(b['raw_distance'] as double));

  return resultList;
});

String _formatDistancia(double meters) {
  if (meters >= 1000) {
    return "${(meters / 1000).toStringAsFixed(1)} km";
  } else {
    return "${meters.round()} m";
  }
}
