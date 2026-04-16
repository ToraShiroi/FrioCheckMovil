import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../services/biometric_service.dart';

final biometricServiceProvider = Provider<BiometricService>((ref) {
  return BiometricService();
});

/// Flag para evitar que el auto-login se dispare en bucle tras un logout
final autoLoginAttemptedProvider = StateProvider<bool>((ref) => false);

/// Notifier para gestionar el estado de la biometría en la App
class BiometricNotifier extends StateNotifier<BiometricState> {
  final BiometricService _service;

  BiometricNotifier(this._service) : super(BiometricState.initial()) {
    checkAvailability();
  }

  /// Verifica si el teléfono soporta huella y carga la lista de cuentas conocidas
  Future<void> checkAvailability() async {
    final isSupported = await _service.canCheckBiometrics();
    final accounts = await _service.getSavedAccounts();
    
    state = state.copyWith(
      isSupported: isSupported,
      knownAccounts: accounts,
    );
  }

  /// Activa o desactiva la biometría para un RUT específico
  Future<void> setEnabled(bool enabled, {String? rut, String? password}) async {
    if (enabled && rut != null && password != null) {
      await _service.saveCredentials(rut, password);
    } else if (!enabled && rut != null) {
      await _service.clearCredentials(rut);
    }
    await checkAvailability();
  }

  /// Limpia TODAS las cuentas guardadas (Reset total)
  Future<void> clearAll() async {
    final accounts = await _service.getSavedAccounts();
    for (var rut in accounts) {
      await _service.clearCredentials(rut);
    }
    await checkAvailability();
  }
}

class BiometricState {
  final bool isSupported;       // Hardware compatible
  final List<String> knownAccounts; // Lista de RUTs habilitados

  bool get hasEnabledAccounts => knownAccounts.isNotEmpty;

  BiometricState({required this.isSupported, required this.knownAccounts});

  factory BiometricState.initial() => BiometricState(isSupported: false, knownAccounts: []);

  BiometricState copyWith({bool? isSupported, List<String>? knownAccounts}) {
    return BiometricState(
      isSupported: isSupported ?? this.isSupported,
      knownAccounts: knownAccounts ?? this.knownAccounts,
    );
  }
}

final biometricProvider = StateNotifierProvider<BiometricNotifier, BiometricState>((ref) {
  final service = ref.watch(biometricServiceProvider);
  return BiometricNotifier(service);
});
