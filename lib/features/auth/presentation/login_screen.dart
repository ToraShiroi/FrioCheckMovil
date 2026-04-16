import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/theme/app_theme.dart';
import '../../shared/presentation/widgets/app_theme_toggle.dart';
import '../providers/auth_provider.dart';
import '../providers/biometric_provider.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  bool _isPasswordHidden = true;

  final _rutController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Aseguramos que los campos estén vacíos al entrar
    _rutController.clear();
    _passwordController.clear();
    
    // Al iniciar, verificamos si podemos entrar con huella automáticamente
    // Solo si es un inicio fresco de la App (no un logout)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _intentarBiometriaAutomatica();
    });
  }

  @override
  void dispose() {
    _rutController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  /// Si solo hay UNA cuenta activa, pedimos la huella automáticamente.
  /// Pero solo si NO venimos de un cierre de sesión manual en esta sesión.
  Future<void> _intentarBiometriaAutomatica() async {
    final bioState = ref.read(biometricProvider);
    final alreadyAttempted = ref.read(autoLoginAttemptedProvider);
    
    if (!alreadyAttempted && bioState.knownAccounts.length == 1) {
      // Marcamos que ya lo intentamos para que no se repita en esta sesión de la App
      ref.read(autoLoginAttemptedProvider.notifier).state = true;
      await _loginConHuellaPara(bioState.knownAccounts.first);
    }
  }

  Future<void> _loginConHuellaPara(String rut) async {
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
          if (role == 'TECHNICIAN' || role == 'TECNICO') {
            context.go('/technician-dashboard');
          } else if (role == 'DRIVER' || role == 'TRANSPORTISTA') {
            context.go('/carrier-dashboard');
          } else if (role == 'MINORISTA' || role == 'RETAILER') {
            context.go('/retailer-dashboard');
          } else {
            context.go('/home');
          }
        } else {
          context.push('/role-selection', extra: result.roles);
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('RUT o contraseña incorrectos')),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_limpiarMensajeDeError(e)),
          backgroundColor: Colors.red.shade800,
          behavior: SnackBarBehavior.floating,
        ),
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

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isLoading = ref.watch(authControllerProvider);

    // Definimos un color de fondo sutil para los inputs en modo oscuro
    final inputFillColor = isDark ? Colors.white.withOpacity(0.08) : Colors.transparent;
    // Definimos un color de texto de ejemplo (hint) que no se confunda con el real
    final hintColor = isDark ? Colors.white30 : Colors.black26;

    return Scaffold(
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
                style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                decoration: InputDecoration(
                  hintText: '••••••••',
                  hintStyle: TextStyle(color: hintColor), // Color más claro solicitado
                  filled: true,
                  fillColor: inputFillColor, // Fondo para visibilidad en modo oscuro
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
                  onPressed: isLoading ? null : _intentarLogin,
                  child: isLoading
                      ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2))
                      : const Text('INGRESAR',
                          style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white)),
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

class RutFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    if (newValue.text.isEmpty) return newValue.copyWith(text: '');

    String input =
        newValue.text.replaceAll(RegExp(r'[^0-9kK]'), '').toUpperCase();

    String cleanText = "";
    for (int i = 0; i < input.length; i++) {
      if (RegExp(r'[0-9]').hasMatch(input[i])) {
        cleanText += input[i];
      } else if (input[i] == 'K' && i == input.length - 1) {
        cleanText += input[i];
      }
    }

    if (cleanText.length > 9) cleanText = cleanText.substring(0, 9);

    String formatted = '';
    if (cleanText.length > 1) {
      String dv = cleanText.substring(cleanText.length - 1);
      String numbers = cleanText.substring(0, cleanText.length - 1);

      String formattedNumbers = '';
      for (int i = numbers.length - 1, j = 1; i >= 0; i--, j++) {
        formattedNumbers = numbers[i] + formattedNumbers;
        if (j % 3 == 0 && i != 0) {
          formattedNumbers = '.$formattedNumbers';
        }
      }
      formatted = '$formattedNumbers-$dv';
    } else {
      formatted = cleanText;
    }

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}