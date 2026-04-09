import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/asset_model.dart';

class AssetRepository {
  /// Simula la consulta al backend tras validar NFC+GPS [cite: 393, 447]
  Future<Asset> getAssetDetails(String id) async {
    await Future.delayed(const Duration(milliseconds: 800)); // Simular red

    // Datos mock que coinciden con las máquinas del TechnicianVisitScreen
    final mockData = {
      'MQ-001': Asset(
        id: 'MQ-001',
        location: 'Mini Market Los Pinos',
        status: 'Operativo',
        model: 'Congeladora Master',
      ),
      'MQ-002': Asset(
        id: 'MQ-002',
        location: 'Mini Market Los Pinos',
        status: 'Operativo',
        model: 'Vitrina Bebidas',
      ),
    };

    return mockData[id] ?? Asset(
      id: id,
      location: 'Cliente sin asignar',
      status: 'Operativo',
      model: 'Equipo $id',
    );
  }
}

final assetRepositoryProvider = Provider((ref) => AssetRepository());

/// Proveedor que carga los datos del activo usando el ID del NFC
final assetDataProvider = FutureProvider.family<Asset, String>((ref, id) {
  return ref.watch(assetRepositoryProvider).getAssetDetails(id);
});

/// Proveedor temporal de ROL para probar la interfaz dinámica 
/// (En el futuro, este valor vendrá del Login con NestJS/JWT)
/// CAMBIADO A TÉCNICO para el MVP de presentación
final currentUserRoleProvider = Provider<UserRole>((ref) => UserRole.tecnico);