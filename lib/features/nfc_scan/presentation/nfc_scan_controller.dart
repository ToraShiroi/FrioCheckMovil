import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/nfc_repository_impl.dart';
import '../../../core/platform/location_service.dart';
import 'package:FrioCheck/features/shared/providers/location_provider.dart';

/// Proveedor del repositorio NFC
final nfcRepositoryProvider = Provider((ref) => PlatformNfcRepository());

/// Estado de la pantalla de escaneo: define los estados visuales (Esperando, Éxito, Error)
class NfcScanState {
  final bool isScanning;
  final String? tagId;
  final String? error;
  NfcScanState({this.isScanning = false, this.tagId, this.error});
}

/// Controlador que maneja el flujo CORE: Validar GPS -> Leer NFC
class NfcScanController extends StateNotifier<NfcScanState> {
  final PlatformNfcRepository nfcRepo;
  final LocationService locationService;

  NfcScanController({required this.nfcRepo, required this.locationService}) : super(NfcScanState());

  Future<void> startScanFlow() async {
    state = NfcScanState(isScanning: true);
    try {
      // 1. Validación de GPS (Obligatorio)
      final posicion = await locationService.getCurrentLocation();
      
      // 👇 IMPRESIÓN PARA EL DESARROLLADOR 👇
      print('\n📍 ==========================================');
      print('📍 ALERTA DE SEGURIDAD FrioCheck: GPS CAPTURADO');
      print('📍 COORDENADAS: $posicion');
      print('📍 ==========================================\n');
      
      // 2. Escaneo NFC Nativo
      final tagId = await nfcRepo.scanNfc();
      
      // 3. Éxito
      state = NfcScanState(isScanning: false, tagId: tagId);
    } catch (e) {
      // 4. Error (GPS apagado, permisos denegados, etc.)
      state = NfcScanState(isScanning: false, error: e.toString());
    }
  }
} // <-- Este era el corchete que faltaba

/// Inyector global del controlador
final nfcScanControllerProvider = StateNotifierProvider<NfcScanController, NfcScanState>((ref) {
  return NfcScanController(
    nfcRepo: ref.read(nfcRepositoryProvider),
    locationService: ref.read(locationServiceProvider),
  );
});