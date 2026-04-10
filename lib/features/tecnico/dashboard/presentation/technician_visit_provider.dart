import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../services/api_service.dart';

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
  TechnicianVisitNotifier() : super([
    MachineState(id: 'MQ-001', name: 'Congeladora Master', sn: '88219'),
    MachineState(id: 'MQ-002', name: 'Vitrina Bebidas', sn: '99102'),
  ]);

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

// NUEVO PROVIDER PARA LA RUTA DEL DÍA (DATOS REALES - TICKETS)
final ticketsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  return ApiService().obtenerTicketsTecnico();
});

// NUEVO PROVIDER PARA TODOS LOS SECTORES (DATOS QUE VE EL VENDEDOR)
final allSectorsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  return ApiService().obtenerMinoristasMapa();
});

// PROVIDER COMBINADO: Fusiona Tickets y Sectores para el Técnico
final combinedTechnicianDataProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final tickets = await ref.watch(ticketsProvider.future);
  final sectors = await ref.watch(allSectorsProvider.future);
  
  // Usamos un Map para evitar duplicados si un ticket ya referencia a un sector
  // La clave será las coordenadas aprox o el nombre del local
  final Map<String, Map<String, dynamic>> combined = {};

  // Primero añadimos los sectores como "Locales Generales"
  for (var s in sectors) {
    final key = s['name'].toString().toLowerCase();
    combined[key] = {
      ...s,
      'type': 'sector',
      'status': 'LOGISTICA', // Etiqueta para locales sin tickets
      'issue': 'Información del Local',
    };
  }

  // Luego sobreescribimos o añadimos los tickets (tienen prioridad de atención)
  for (var t in tickets) {
    final key = t['name'].toString().toLowerCase();
    combined[key] = {
      ...t,
      'type': 'ticket',
      // Mantenemos el status del ticket (PENDIENTE, URGENTE, etc)
    };
  }

  return combined.values.toList();
});
