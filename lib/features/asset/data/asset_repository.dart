import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/asset_model.dart';

class AssetRepository {
  /// Simula la consulta al backend tras validar NFC+GPS [cite: 393, 447]
  Future<Asset> getAssetDetails(String id) async {
    await Future.delayed(const Duration(milliseconds: 800)); // Simular red
    return Asset(
      id: id,
      location: "Cliente: Almacén Central",
      status: "Operativo",
      model: "NTAG-215 Certified Device",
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
final currentUserRoleProvider = Provider<UserRole>((ref) => UserRole.vendedor);