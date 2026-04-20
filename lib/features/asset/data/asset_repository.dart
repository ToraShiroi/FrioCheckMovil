import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../services/api_service.dart';
import '../domain/asset_model.dart';

class AssetRepository {
  /// Consulta los detalles reales del activo en el backend
  Future<Asset> getAssetDetails(String id) async {
    final rawMachine = await ApiService().getMachineById(id);

    if (rawMachine != null) {
      return Asset(
        id: (rawMachine['id'] ?? id).toString(),
        location: rawMachine['location_name'] ?? 'Ubicación no especificada',
        status: rawMachine['status'] ?? 'Pendiente',
        model: rawMachine['model'] ?? rawMachine['name'] ?? 'Equipo genérico',
        serialNumber: rawMachine['asset_sn'] ?? rawMachine['serialNumber'] ?? 'S/N',
        nfcTagId: (rawMachine['nfcTagId'] ?? 
                   rawMachine['nfc_tag_id'] ?? 
                   rawMachine['nfc_id'] ?? 
                   rawMachine['nfcId'] ?? 
                   rawMachine['nfc_tag'] ?? '').toString(),
        storeId: (rawMachine['storeId'] ?? rawMachine['store_id'] ?? '').toString(),
      );
    }

    return Asset(
      id: id,
      location: 'Sin datos registrados',
      status: 'No disponible',
      model: 'Equipo no encontrado',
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