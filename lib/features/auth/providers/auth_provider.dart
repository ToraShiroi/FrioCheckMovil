import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/auth_service.dart'; // Asegúrate de que esta ruta apunte a tu AuthService

// 1. Proveedor que instancia tu servicio de autenticación
final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService();
});

// 2. Proveedor del controlador que usas en la pantalla de login
final authControllerProvider = StateNotifierProvider<AuthController, bool>((ref) {
  final authService = ref.watch(authServiceProvider);
  return AuthController(authService);
});

// 3. El Controlador que maneja el estado de "Cargando" (isLoading)
class AuthController extends StateNotifier<bool> {
  final AuthService _authService;

  // Empezamos con el estado en "false" (no está cargando)
  AuthController(this._authService) : super(false);

  Future<String?> login(String rut, String password) async {
    state = true; // El botón de login empieza a girar (isLoading = true)
    
    try {
      // Llamamos a tu servicio que conecta con NestJS
      final role = await _authService.login(rut, password);
      
      state = false; // Detenemos el giro del botón
      return role;   // Devolvemos el rol ('TECHNICIAN', 'SELLER', etc.)
      
    } catch (e) {
      state = false; // Detenemos el giro del botón si hay error
      rethrow;       // Le pasamos el error a la pantalla para que muestre el mensaje rojo
    }
  }
}