import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter/foundation.dart';
import '../../../../services/api_service.dart';
import '../../../../core/platform/location_service.dart';
import 'package:FrioCheck/features/shared/domain/route_stop_model.dart';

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
final ticketsProvider = FutureProvider<List<RouteStop>>((ref) async {
  return ApiService().obtenerTicketsTecnico();
});

// PROVIDER PARA TODOS LOS SECTORES (LOCALES)
final allSectorsProvider = FutureProvider<List<RouteStop>>((ref) async {
  return ApiService().obtenerMinoristasMapa();
});

// PROVIDER COMBINADO PARA RUTA DEL TÉCNICO (Tickets + Locales cercanos)
final combinedTechnicianDataProvider = FutureProvider<List<RouteStop>>((ref) async {
  final tickets = await ref.watch(ticketsProvider.future);
  final sectors = await ref.watch(allSectorsProvider.future);
  
  Position? userPos;
  try {
    userPos = await LocationService().getCurrentLocation();
  } catch (e) {
    debugPrint('Error obteniendo ubicación para técnico: $e');
  }

  // Combinación inteligente: Tickets mandan, Locales rellenan el mapa
  final Map<String, RouteStop> combinedMap = {};

  // 1. Añadir locales (sectores) primero
  for (var s in sectors) {
    combinedMap[s.id] = s;
  }

  // 2. Añadir tickets (sobrescriben si coinciden por ID o similar)
  for (var t in tickets) {
    combinedMap[t.id] = t;
  }

  final List<RouteStop> resultList = combinedMap.values.toList();

  // 3. Calcular distancias (usando rawData temporalmente para no mutar el modelo final si es inmutable)
  if (userPos != null) {
     // Aquí podríamos ordenar por distancia si el modelo tuviera el campo, 
     // o simplemente devolver la lista y que la UI calcule.
     // Por paridad con el código anterior, calcularemos y ordenaremos.
     
     resultList.sort((a, b) {
       final distA = Geolocator.distanceBetween(userPos!.latitude, userPos!.longitude, a.latitude, a.longitude);
       final distB = Geolocator.distanceBetween(userPos!.latitude, userPos!.longitude, b.latitude, b.longitude);
       return distA.compareTo(distB);
     });
  }

  return resultList;
});

String _formatDistancia(double meters) {
  if (meters >= 1000) {
    return "${(meters / 1000).toStringAsFixed(1)} km";
  } else {
    return "${meters.round()} m";
  }
}
