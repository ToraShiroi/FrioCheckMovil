/// Interfaz del repositorio que define los contratos (casos de uso) para el NFC.
/// Pertenece a la capa DOMAIN (Lógica de negocio).
abstract class NfcRepository {
  /// Inicia el escaneo y retorna el ID del tag NFC leído.
  Future<String> scanNfc();
  
  /// Cancela el proceso de escaneo si el usuario se arrepiente.
  Future<void> cancelScan();

  /// Escribe datos NDEF en el tag NFC.
  Future<bool> writeNdef(String data);

  /// Lee datos NDEF del tag NFC.
  Future<String?> readNdef();
}