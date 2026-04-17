import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/user_role.dart';
import '../data/auth_service.dart';
import '../providers/biometric_provider.dart';

final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService();
});
final authControllerProvider =
    StateNotifierProvider<AuthController, bool>((ref) {
  final authService = ref.watch(authServiceProvider);
  return AuthController(authService);
});

// Provider para guardar los roles del usuario
final userRolesProvider = StateProvider<List<UserRole>>((ref) => []);

// Provider para guardar el nombre del usuario
final userNameProvider = StateProvider<String?>((ref) => null);

// Provider para datos completos del usuario (perfil)
final userProfileProvider = StateProvider<Map<String, dynamic>?>((ref) => null);

// Provider para saber si tiene múltiples roles
final hasMultipleRolesProvider = Provider<bool>((ref) {
  final roles = ref.watch(userRolesProvider);
  return roles.length > 1;
});

// Provider para el rol activo actual
final activeRoleProvider = StateProvider<UserRole?>((ref) => null);

// Provider para saber si ya escaneó un NFC (para mostrar opciones de gestion)
final hasScannedProvider = StateProvider<bool>((ref) => false);

// Provider para guardar datos de la máquina escaneada por NFC
final scannedMachineProvider =
    StateProvider<Map<String, dynamic>?>((ref) => null);


// Función para limpiar sesión
void clearAuthSession(WidgetRef ref) {
  ref.read(userRolesProvider.notifier).state = [];
  ref.read(userNameProvider.notifier).state = null;
  ref.read(userProfileProvider.notifier).state = null;
  ref.read(activeRoleProvider.notifier).state = null;
  ref.read(hasScannedProvider.notifier).state = false;
  ref.read(scannedMachineProvider.notifier).state = null;

  // IMPORTANTE: Al cerrar sesión, marcamos que no queremos auto-login inmediato
  ref.read(autoLoginAttemptedProvider.notifier).state = true;
}

class AuthController extends StateNotifier<bool> {
  final AuthService _authService;
  AuthController(this._authService) : super(false);
  Future<LoginResult?> login(String rut, String password) async {
    state = true;
    try {
      // --- BYPASS DE INICIO DE SESIÓN ---
      if (password.toLowerCase().contains('test') || rut.contains('55555555')) {
        await Future.delayed(const Duration(milliseconds: 800)); // Simulamos red
        state = false;
        return LoginResult(
          roles: [UserRole.technician, UserRole.carrier, UserRole.retailer, UserRole.vendor], // Roles estandarizados
          userName: 'Usuario Test Offline',
          userData: {
            'id': 'test-1234-abcd',
            'email': 'admin@friocheck.test',
            'phone': '+56 9 0000 0000',
            'rut': 'TEST-RUT-NO-BACKEND',
            'address': 'Dimensión Desconocida'
          },
        );
      }
      // ----------------------------------

      final result = await _authService.login(rut, password);
      state = false;
      return result;
    } catch (e) {
      state = false;
      rethrow;
    }
  }
}
