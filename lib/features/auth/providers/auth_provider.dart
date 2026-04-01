import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/auth_service.dart';

final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService();
});

final authControllerProvider =
    StateNotifierProvider<AuthController, bool>((ref) {
  final authService = ref.watch(authServiceProvider);
  return AuthController(authService);
});

// Provider para guardar los roles del usuario
final userRolesProvider = StateProvider<List<String>>((ref) => []);

// Provider para saber si tiene múltiples roles
final hasMultipleRolesProvider = Provider<bool>((ref) {
  final roles = ref.watch(userRolesProvider);
  return roles.length > 1;
});

// Provider para el rol activo actual
final activeRoleProvider = StateProvider<String?>((ref) => null);

// Función para limpiar sesión
void clearAuthSession(WidgetRef ref) {
  ref.read(userRolesProvider.notifier).state = [];
  ref.read(activeRoleProvider.notifier).state = null;
}

class AuthController extends StateNotifier<bool> {
  final AuthService _authService;

  AuthController(this._authService) : super(false);

  Future<List<String>?> login(String rut, String password) async {
    state = true;

    try {
      final roles = await _authService.login(rut, password);

      state = false;
      return roles;
    } catch (e) {
      state = false;
      rethrow;
    }
  }
}
