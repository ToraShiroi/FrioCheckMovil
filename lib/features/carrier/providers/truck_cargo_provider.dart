import 'package:flutter_riverpod/flutter_riverpod.dart';

class TruckItem {
  final String id;
  final String name;
  final String serial;
  final String originLabel;
  final String status;

  TruckItem({
    required this.id,
    required this.name,
    required this.serial,
    required this.originLabel,
    required this.status,
  });
}

class TruckCargoNotifier extends StateNotifier<List<TruckItem>> {
  TruckCargoNotifier() : super([
    // Datos iniciales de ejemplo según el plan aprobado
    TruckItem(
      id: 'ACT-55102',
      name: 'Freezer Horizontal M-200',
      serial: 'FC-992211',
      originLabel: 'Bodega Central',
      status: 'A BORDO',
    ),
    TruckItem(
      id: 'ACT-30411',
      name: 'Cooler Vertical Ventus',
      serial: 'FC-883344',
      originLabel: 'Bodega Central',
      status: 'A BORDO',
    ),
  ]);

  void addItem(TruckItem item) {
    // Evitar duplicados
    if (state.any((element) => element.id == item.id)) return;
    state = [...state, item];
  }

  void removeItem(String id) {
    state = state.where((item) => item.id != id).toList();
  }
}

final truckCargoProvider = StateNotifierProvider<TruckCargoNotifier, List<TruckItem>>((ref) {
  return TruckCargoNotifier();
});
