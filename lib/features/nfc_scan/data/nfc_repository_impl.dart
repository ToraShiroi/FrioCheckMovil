import 'package:flutter/services.dart';
import '../domain/nfc_repository.dart';

/// Implementación del repositorio NFC usando Platform Channels.
/// Pertenece a la capa DATA (Infraestructura externa).
class PlatformNfcRepository implements NfcRepository {
  // El nombre del canal DEBE coincidir exactamente con el de Kotlin
  static const platform = MethodChannel('com.FrioCheck.app/nfc');

  @override
  Future<String> scanNfc() async {
    try {
      // Llama a la función 'startNfcScan' de MainActivity.kt
      final String result = await platform.invokeMethod('startNfcScan');
      return result;
    } on PlatformException catch (e) {
      // Capturamos si el NFC está apagado o no existe (errores lanzados desde Kotlin)
      throw Exception(e.message ?? 'Error desconocido al escanear el NFC del activo.');
    }
  }

  @override
  Future<void> cancelScan() async {
    try {
      await platform.invokeMethod('stopNfcScan');
    } on PlatformException catch (_) {
      // Ignoramos errores silenciosos al cancelar
    }
  }

  @override
  Future<bool> writeNdef(String data) async {
    try {
      final bool? result = await platform.invokeMethod('writeNdef', {'data': data});
      return result ?? false;
    } on PlatformException catch (e) {
      throw Exception(e.message ?? 'Error al grabar datos en el tag NFC.');
    }
  }

  @override
  Future<String?> readNdef() async {
    try {
      final String? result = await platform.invokeMethod('readNdef');
      return result;
    } on PlatformException catch (e) {
      throw Exception(e.message ?? 'Error al leer datos del tag NFC.');
    }
  }
}