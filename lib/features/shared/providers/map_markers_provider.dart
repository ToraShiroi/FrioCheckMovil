import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:FrioCheck/features/shared/domain/map_marker_model.dart';
import 'package:FrioCheck/features/tecnico/dashboard/presentation/technician_visit_provider.dart';
import 'package:FrioCheck/services/api_service.dart';
import 'package:FrioCheck/features/shared/domain/route_stop_model.dart';
import 'package:flutter/foundation.dart';

/// Proveedor para el mapa del Vendedor (Sellers)
final vendorMapMarkersProvider = FutureProvider<List<FrioCheckMapMarker>>((ref) async {
  final stops = await ApiService().obtenerMinoristasMapa();
  
  return stops.map((stop) {
    return FrioCheckMapMarker(
      id: stop.id,
      position: LatLng(stop.latitude, stop.longitude),
      title: stop.name,
      address: stop.address,
      type: MapMarkerType.store,
      status: stop.status == RouteStopStatus.completed ? MapMarkerStatus.completed : MapMarkerStatus.pending,
      phoneNumber: stop.contactPhone,
      contactName: stop.contactName,
      rawData: stop.rawData,
    );
  }).toList();
});

/// Proveedor para el mapa del Técnico (Technicians)
final technicianMapMarkersProvider = FutureProvider<List<FrioCheckMapMarker>>((ref) async {
  final stops = await ref.watch(combinedTechnicianDataProvider.future);
  
  return stops.map((stop) {
    final isRepair = stop.type == RouteStopType.repair;
    final status = stop.status == RouteStopStatus.completed 
        ? MapMarkerStatus.completed 
        : (stop.type == RouteStopType.repair ? MapMarkerStatus.urgent : MapMarkerStatus.pending);

    return FrioCheckMapMarker(
      id: stop.id,
      position: LatLng(stop.latitude, stop.longitude),
      title: stop.name,
      address: stop.address,
      type: isRepair ? MapMarkerType.repair : MapMarkerType.maintenance,
      status: status,
      mainTaskText: stop.description ?? 'Sin detalles',
      phoneNumber: stop.contactPhone ?? '+56 9 8877 6655',
      contactName: stop.contactName ?? 'Contacto técnico',
      rawData: stop.rawData,
    );
  }).toList();
});

/// Proveedor para el mapa del Transportista (Carriers)
final carrierMapMarkersProvider = FutureProvider<List<FrioCheckMapMarker>>((ref) async {
  final List<RouteStop> mockStops = [
    RouteStop(
      id: 'ENV-9912',
      name: 'Market La Esquina',
      address: 'Av. Pajaritos 1020, Maipú',
      latitude: -33.5100,
      longitude: -70.7500,
      status: RouteStopStatus.inProgress,
      type: RouteStopType.delivery,
      contactName: 'Don Carlos',
      contactPhone: '+56 9 1234 5678',
      description: 'Entrega: 1 Freezer + 5 Cajas',
    ),
    RouteStop(
      id: 'RET-8844',
      name: 'Botillería Oasis',
      address: 'San Pablo 4400, Quinta Normal',
      latitude: -33.4350,
      longitude: -70.6900,
      status: RouteStopStatus.pending,
      type: RouteStopType.pickup,
      contactName: 'Juana Díaz',
      contactPhone: '+56 9 8765 4321',
      description: 'Retiro: 2 Máquinas (Mermas)',
    ),
    RouteStop(
      id: 'ENV-2234',
      name: 'Supermercado Rey',
      address: 'Providencia 1200, Providencia',
      latitude: -33.4250,
      longitude: -70.6150,
      status: RouteStopStatus.completed,
      type: RouteStopType.delivery,
      contactName: 'Sr. González',
      contactPhone: '+56 9 6655 4433',
      description: 'Entrega: Vitrina V-10',
    ),
  ];

  return mockStops.map((stop) {
    return FrioCheckMapMarker(
      id: stop.id,
      position: LatLng(stop.latitude, stop.longitude),
      title: stop.name,
      address: stop.address,
      type: stop.type == RouteStopType.delivery ? MapMarkerType.store : MapMarkerType.repair, // Aproximación visual
      status: stop.status == RouteStopStatus.completed ? MapMarkerStatus.completed : MapMarkerStatus.pending,
      mainTaskText: stop.description,
      phoneNumber: stop.contactPhone,
      contactName: stop.contactName,
      rawData: stop.rawData,
    );
  }).toList();
});
