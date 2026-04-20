/// Roles definidos en la Arquitectura de Acceso [cite: 361-366]
enum UserRole { vendedor, tecnico, transportista, minorista }

/// Entidad que representa la máquina identificada por NFC [cite: 393, 403]
class Asset {
  final String id;
  final String location;
  final String status;
  final String model;
  final String serialNumber;
  final String nfcTagId;
  final String? storeId; // Nuevo: ID del local al que pertenece

  Asset({
    required this.id, 
    required this.location, 
    required this.status,
    required this.model,
    this.serialNumber = 'S/N',
    this.nfcTagId = '',
    this.storeId,
  });
}