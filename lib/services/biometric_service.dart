import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter/foundation.dart';

class BiometricService {
  final LocalAuthentication _auth = LocalAuthentication();
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  // Claves base para el almacenamiento seguro
  static const String _prefixPass = 'bio_pass_'; // bio_pass_[RUT]
  static const String _keyAccounts = 'bio_accounts_list'; // Lista separada por comas

  /// Verifica si el hardware soporta biometría y si hay huellas enroladas
  Future<bool> canCheckBiometrics() async {
    try {
      final bool canAuthenticateWithBiometrics = await _auth.canCheckBiometrics;
      final bool isDeviceSupported = await _auth.isDeviceSupported();
      return canAuthenticateWithBiometrics && isDeviceSupported;
    } on PlatformException catch (e) {
      debugPrint('Error canCheckBiometrics: $e');
      return false;
    }
  }

  /// Ejecuta el proceso de autenticación nativo (Muestra el diálogo de huella/rostro)
  Future<bool> authenticate() async {
    try {
      final bool didAuthenticate = await _auth.authenticate(
        localizedReason: 'Por favor, autentícate para ingresar a FrioCheck',
        // Nota: En v3.0.1+ stickyAuth y biometricOnly se pasan directo o vía options según el build.
        // Mantenemos la forma simplificada que funcionó en el build anterior.
      );
      return didAuthenticate;
    } on PlatformException catch (e) {
      debugPrint('Error authenticate: $e');
      return false;
    }
  }

  /// Guarda las credenciales de UN usuario específico
  Future<void> saveCredentials(String rut, String password) async {
    // 1. Guardar la contraseña vinculada al RUT
    await _storage.write(key: '$_prefixPass$rut', value: password);

    // 2. Actualizar la lista de cuentas conocidas
    List<String> accounts = await getSavedAccounts();
    if (!accounts.contains(rut)) {
      accounts.add(rut);
      await _storage.write(key: _keyAccounts, value: accounts.join(','));
    }
  }

  /// Elimina una cuenta específica
  Future<void> clearCredentials(String rut) async {
    await _storage.delete(key: '$_prefixPass$rut');

    List<String> accounts = await getSavedAccounts();
    accounts.remove(rut);
    if (accounts.isEmpty) {
      await _storage.delete(key: _keyAccounts);
    } else {
      await _storage.write(key: _keyAccounts, value: accounts.join(','));
    }
  }

  /// Obtiene la contraseña de un RUT específico tras validar la huella
  Future<String?> getPasswordFor(String rut) async {
    return await _storage.read(key: '$_prefixPass$rut');
  }

  /// Obtiene la lista de RUTs que tienen biometría habilitada
  Future<List<String>> getSavedAccounts() async {
    final raw = await _storage.read(key: _keyAccounts);
    if (raw == null || raw.isEmpty) return [];
    return raw.split(',').where((r) => r.isNotEmpty).toList();
  }

  /// Indica si hay al menos una cuenta con biometría habilitada
  Future<bool> isAnyEnabled() async {
    final accounts = await getSavedAccounts();
    return accounts.isNotEmpty;
  }
}
