import 'package:flutter_riverpod/flutter_riverpod.dart';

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
