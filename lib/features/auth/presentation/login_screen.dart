import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'dart:async';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/validators.dart';
import 'package:FrioCheck/features/shared/presentation/widgets/app_theme_toggle.dart';
import '../domain/user_role.dart';
import '../providers/auth_provider.dart';
import '../providers/biometric_provider.dart';
import '../../../core/services/navigation_blocker.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  bool _isPasswordHidden = true;

  final _rutController = TextEditingController();
  final _passwordController = TextEditingController();

  // Variables para el sistema de bloqueo progresivo
  int _failedAttempts = 0;
  int _lockSecondsRemaining = 0;
  Timer? _lockTimer;
  String? _passwordError;

  bool get _isLocked => _lockSecondsRemaining > 0;
  bool _isShowingDialog = false;

  @override
  void initState() {
    super.initState();
    // Escuchamos el hardware nativo para mostrar nuestro diálogo
    NavigationBlocker.setupNativeListener(() {
      _handleNativeBack();
    });

    _rutController.clear();
    _passwordController.clear();
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _intentarBiometriaAutomatica();
    });
  }

  void _handleNativeBack() async {
    if (_isShowingDialog) return;
    _isShowingDialog = true;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryCyan = isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8);
    final bool shouldPop = await _showExitDialog(context, isDark, primaryCyan) ?? false;
    
    _isShowingDialog = false;

    if (shouldPop) {
      // Autorizar al nativo para el Escudo de Titanio
      await NavigationBlocker.allowExit();
      SystemNavigator.pop();
    }
  }

  void _startLockTimer(int seconds) {
    setState(() => _lockSecondsRemaining = seconds);
    _lockTimer?.cancel();
    _lockTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_lockSecondsRemaining > 0) {
        setState(() => _lockSecondsRemaining--);
      } else {
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _lockTimer?.cancel();
    _rutController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  /// Si solo hay UNA cuenta activa, pedimos la huella automáticamente.
  /// Pero solo si NO venimos de un cierre de sesión manual en esta sesión.
  Future<void> _intentarBiometriaAutomatica() async {
    if (_isLocked) return; // No auto-login si está bloqueado

    final bioState = ref.read(biometricProvider);
    final alreadyAttempted = ref.read(autoLoginAttemptedProvider);
    
    if (!alreadyAttempted && bioState.knownAccounts.length == 1) {
      // Marcamos que ya lo intentamos para que no se repita en esta sesión de la App
      ref.read(autoLoginAttemptedProvider.notifier).state = true;
      await _loginConHuellaPara(bioState.knownAccounts.first);
    }
  }

  Future<void> _loginConHuellaPara(String rut) async {
    if (_isLocked) return; // No biometría si está bloqueado

    final bioService = ref.read(biometricServiceProvider);
    
    // 1. Pedir huella al sistema operativo
    final authenticated = await bioService.authenticate();
    
    if (authenticated) {
      // 2. Recuperar la clave específica de ese RUT
      final password = await bioService.getPasswordFor(rut);
      if (password != null) {
        _rutController.text = rut;
        _passwordController.text = password;
        
        // 3. Ejecutar el login
        await _intentarLogin();
      }
    }
  }

  Future<void> _loginConHuellaGeneral() async {
    if (_isLocked) return;

    final bioState = ref.read(biometricProvider);
    
    if (bioState.knownAccounts.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No hay cuentas vinculadas con huella aún. Ingresa manualmente primero.')),
      );
      return;
    }

    if (bioState.knownAccounts.length == 1) {
      // Caso un solo usuario: directo a la huella
      await _loginConHuellaPara(bioState.knownAccounts.first);
    } else {
      // Caso multi-usuario: mostramos el selector emergente
      _mostrarSelectorCuentas();
    }
  }


  Future<void> _intentarLogin() async {
    if (_isLocked) return;

    FocusScope.of(context).unfocus();

    final rut = _rutController.text.trim().replaceAll('.', '');
    final password = _passwordController.text.trim();

    if (rut.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor, ingresa tu RUT y contraseña')),
      );
      return;
    }

    try {
      final result =
          await ref.read(authControllerProvider.notifier).login(rut, password);

      if (!mounted) return;

      if (result != null && result.roles.isNotEmpty) {
        // ÉXITO: Limpiamos intentos
        setState(() => _failedAttempts = 0);
        
        // --- PREGUNTAR POR BIOMETRÍA SI NO ESTÁ ACTIVA PARA ESTE RUT ---
        final bioState = ref.read(biometricProvider);
        if (bioState.isSupported && !bioState.knownAccounts.contains(rut)) {
          await _mostrarDialogoHuella(rut, password);
        }
        // ------------------------------------------------
        
        ref.read(userRolesProvider.notifier).state = result.roles;
        ref.read(activeRoleProvider.notifier).state = result.roles.first;

        if (result.userName != null && result.userName!.isNotEmpty) {
          ref.read(userNameProvider.notifier).state = result.userName;
        }

        if (result.userData != null) {
          ref.read(userProfileProvider.notifier).state = result.userData;
        }

        if (result.roles.length == 1) {
          final role = result.roles.first;
          ref.read(activeRoleProvider.notifier).state = role;
          context.go(role.initialRoute);
        } else {
          context.push('/role-selection', extra: result.roles);
        }
      } else {
        // FALLO: Gestión de intentos
        _gestionarFalloLogin();
      }
    } catch (e) {
      if (!mounted) return;
      
      // Si el error es de credenciales (backend puede retornar error específico)
      // Pero por ahora asumimos que si llega aquí es error técnico o de conexión
      // El usuario pidió bloqueo por datos mal ingresados.
      // El login() del controlador lanza excepción si no es 200/201?
      
      _gestionarFalloLogin(error: e);
    }
  }

  void _gestionarFalloLogin({Object? error}) {
    setState(() => _failedAttempts++);

    int lockSeconds = 0;
    if (_failedAttempts == 3) {
      lockSeconds = 30;
    } else if (_failedAttempts == 4) {
      lockSeconds = 60;
    } else if (_failedAttempts >= 5) {
      lockSeconds = 180;
    }

    if (lockSeconds > 0) {
      _startLockTimer(lockSeconds);
      setState(() {
        _passwordError = 'Demasiados intentos';
        _passwordController.clear();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Demasiados intentos. Bloqueo de seguridad por $lockSeconds segundos.'),
          backgroundColor: Colors.orange.shade900,
        ),
      );
    } else {
      final mensaje = error != null ? _limpiarMensajeDeError(error) : 'Contraseña incorrecta';
      setState(() {
        _passwordError = mensaje;
        _passwordController.clear();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$mensaje (Intento $_failedAttempts/3)')),
      );
    }
  }

  String _limpiarMensajeDeError(Object e) {
    final errorString = e.toString();
    if (errorString.contains('SocketException') ||
        errorString.contains('Failed host lookup') ||
        errorString.contains('Connection refused')) {
      return 'Problema de conexión. Verifica tu internet o intenta más tarde.';
    } else if (errorString.contains('404')) {
      return 'Servidor no disponible por el momento (Error 404).';
    } else if (errorString.contains('500') || errorString.contains('502') || errorString.contains('503')) {
      return 'El servidor de FrioCheck está en mantenimiento. Intenta en unos minutos.';
    } else if (errorString.contains('TimeoutException') || errorString.contains('timeout')) {
      return 'La conexión tardó demasiado. Revisa tu señal e intenta de nuevo.';
    } else {
      // Limpia la palabra "Exception:" si el backend envió un mensaje mapeado
      return errorString.replaceAll('Exception: ', '').replaceAll('FormatException: ', '');
    }
  }

  Future<bool?> _showExitDialog(BuildContext context, bool isDark, Color primaryCyan) {
    return showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: isDark ? const Color(0xFF131B2A) : Colors.white,
          title: Row(
            children: [
              Icon(Icons.exit_to_app, color: primaryCyan),
              const SizedBox(width: 12),
              Text('Salir de FrioCheck',
                  style: TextStyle(
                      color: isDark ? Colors.white : const Color(0xFF1E232C),
                      fontWeight: FontWeight.bold)),
            ],
          ),
          content: Text('¿Realmente desea salir de la aplicación?',
              style: TextStyle(
                  color: isDark ? Colors.grey.shade400 : Colors.grey.shade700)),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('CANCELAR', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryCyan,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text('SALIR',
                  style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryCyan = isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8);
    final isLoading = ref.watch(authControllerProvider);

    // Definimos estilos sutiles para los inputs
    final inputFillColor = isDark ? Colors.white.withOpacity(0.08) : Colors.transparent;
    final hintColor = isDark ? Colors.white30 : Colors.black26;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, dynamic result) async {
        if (didPop) return;
        _handleNativeBack();
      },
      child: Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const AppThemeToggle(),
                  TextButton.icon(
                    onPressed: () => context.push('/support'),
                    icon: const Icon(Icons.info_outline,
                        size: 16, color: Color(0xFF9BA4B5)),
                    label: const Text('REPORTAR PROBLEMA',
                        style:
                            TextStyle(color: Color(0xFF9BA4B5), fontSize: 12)),
                  ),
                ],
              ),
              const SizedBox(height: 40),
              Center(
                child: SvgPicture.asset(
                  isDark
                      ? 'assets/logos/FrioCheckDark.svg'
                      : 'assets/logos/FrioCheckLight.svg',
                  width: 160,
                  height: 120,
                ),
              ),
              const SizedBox(height: 32),
              Text(
                'Bienvenido a FrioCheck',
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onSurface),
              ),
              const SizedBox(height: 32),
              Text('RUT',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: isDark
                          ? colorScheme.primary
                          : colorScheme.onSurface)),
              const SizedBox(height: 8),
              TextField(
                controller: _rutController,
                enabled: !isLoading,
                autocorrect: false,
                enableSuggestions: false,
                keyboardType: TextInputType.visiblePassword,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9kK]')),
                  RutFormatter(),
                ],
                style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                decoration: InputDecoration(
                  hintText: '12.345.678-K',
                  hintStyle: TextStyle(color: hintColor), // Color más claro solicitado
                  filled: true,
                  fillColor: inputFillColor, // Fondo para visibilidad en modo oscuro
                ),
              ),
              const SizedBox(height: 24),
              Text('CONTRASEÑA',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: isDark
                          ? colorScheme.primary
                          : colorScheme.onSurface)),
              const SizedBox(height: 8),
              TextField(
                controller: _passwordController,
                enabled: !isLoading,
                obscureText: _isPasswordHidden,
                onChanged: (_) {
                  if (_passwordError != null) {
                    setState(() => _passwordError = null);
                  }
                },
                style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                decoration: InputDecoration(
                  hintText: '••••••••',
                  hintStyle: TextStyle(color: hintColor),
                  filled: true,
                  fillColor: inputFillColor,
                  errorText: _passwordError,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _isPasswordHidden ? Icons.visibility_off : Icons.visibility,
                      color: isDark ? Colors.white70 : Colors.grey,
                    ),
                    onPressed: () =>
                        setState(() => _isPasswordHidden = !_isPasswordHidden),
                  ),
                ),
              ),
              const SizedBox(height: 32),
              
              // --- BOTÓN DE INGRESO PRINCIPAL ---
              Container(
                width: double.infinity,
                height: 56,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  gradient: isDark
                      ? const LinearGradient(
                          colors: [Color(0xFF00E5FF), Color(0xFF00B4D8)])
                      : null,
                  color: isDark ? null : const Color(0xFF2B323A),
                ),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent),
                  onPressed: (isLoading || _isLocked) ? null : _intentarLogin,
                  child: isLoading
                      ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2))
                      : Text(
                          _isLocked ? 'ESPERA $_lockSecondsRemaining s' : 'INGRESAR',
                          style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: _isLocked ? Colors.white30 : Colors.white)),
                ),
              ),
              const SizedBox(height: 40),
              Center(
                child: TextButton(
                  onPressed: () => context.push('/recovery-request'),
                  child: Text('¿Olvidaste tu contraseña?',
                      style: TextStyle(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.bold)),
                ),
              ),
              
              // --- ACCESO POR HUELLA (REUBICADO) ---
              if (ref.watch(biometricProvider).isSupported) ...[
                const SizedBox(height: 20),
                Center(
                  child: Column(
                    children: [
                      Container(
                        height: 64, width: 64,
                        decoration: BoxDecoration(
                          color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade100,
                          shape: BoxShape.circle,
                          border: Border.all(color: isDark ? Colors.white.withOpacity(0.1) : Colors.grey.shade300),
                        ),
                        child: IconButton(
                          icon: Icon(Icons.fingerprint, 
                            color: isDark ? const Color(0xFF00E5FF) : const Color(0xFF2B323A), 
                            size: 36),
                          onPressed: isLoading ? null : _loginConHuellaGeneral,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Ingresar con huella',
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? Colors.white54 : Colors.black45,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    ),
  );
}

  // --- DIÁLOGOS Y MODALES DE BIOMETRÍA ---
  
  void _mostrarSelectorCuentas() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1A1F26) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40, height: 4,
              decoration: BoxDecoration(color: Colors.grey.withOpacity(0.3), borderRadius: BorderRadius.circular(2)),
            ),
            const SizedBox(height: 24),
            Text(
              '¿CON QUÉ CUENTA DESEAS INGRESAR?',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
                color: isDark ? Colors.white70 : Colors.black54,
              ),
            ),
            const SizedBox(height: 32),
            Consumer(
              builder: (context, ref, child) {
                final bioState = ref.watch(biometricProvider);
                return SizedBox(
                  height: 120,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: bioState.knownAccounts.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 20),
                    itemBuilder: (context, index) {
                      final rut = bioState.knownAccounts[index];
                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Stack(
                            clipBehavior: Clip.none,
                            children: [
                              InkWell(
                                onTap: () {
                                  Navigator.pop(context);
                                  _loginConHuellaPara(rut);
                                },
                                borderRadius: BorderRadius.circular(20),
                                child: Container(
                                  width: 70, height: 70,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF00E5FF).withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(color: const Color(0xFF00E5FF).withOpacity(0.3)),
                                  ),
                                  child: const Icon(Icons.person, color: Color(0xFF00E5FF), size: 36),
                                ),
                              ),
                              // Botón de eliminar (esquina superior derecha)
                              Positioned(
                                top: -8, right: -8,
                                child: GestureDetector(
                                  onTap: () => _confirmarEliminarCuenta(rut),
                                  child: Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: const BoxDecoration(color: Colors.redAccent, shape: BoxShape.circle),
                                    child: const Icon(Icons.close, color: Colors.white, size: 14),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            rut,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: isDark ? Colors.white : Colors.black87,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                );
              },
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Future<void> _mostrarDialogoHuella(String rut, String password) async {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: Theme.of(context).brightness == Brightness.dark ? const Color(0xFF131B2A) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.fingerprint, color: Color(0xFF00E5FF)),
            SizedBox(width: 10),
            Text('Acceso Rápido'),
          ],
        ),
        content: const Text(
          '¿Deseas activar el ingreso con huella o rostro para no tener que escribir tu clave la próxima vez?',
          style: TextStyle(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('AHORA NO', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () async {
              await ref.read(biometricProvider.notifier).setEnabled(true, rut: rut, password: password);
              if (mounted) Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00E5FF),
              foregroundColor: const Color(0xFF1E232C),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('SÍ, ACTIVAR'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmarEliminarCuenta(String rut) async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF131B2A) : Colors.white,
        title: const Text('¿Eliminar acceso rápido?'),
        content: Text('Se borrarán las credenciales guardadas para el RUT $rut. Deberás ingresar manualmente la próxima vez.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('CANCELAR')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true), 
            child: const Text('ELIMINAR', style: TextStyle(color: Colors.redAccent))
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(biometricProvider.notifier).setEnabled(false, rut: rut);
      if (mounted) {
        // Si borramos la última cuenta, cerramos el drawer
        final bioState = ref.read(biometricProvider);
        if (bioState.knownAccounts.isEmpty) {
          Navigator.pop(context);
        }
      }
    }
  }
}