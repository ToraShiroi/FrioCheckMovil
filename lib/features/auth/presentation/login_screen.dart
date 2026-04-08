import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/theme/app_theme.dart';
import '../providers/auth_provider.dart';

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
  void dispose() {
    _rutController.dispose();
    _passwordController.dispose();
    super.dispose();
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
                  IconButton(
                    icon: Icon(
                      isDark ? Icons.light_mode : Icons.dark_mode,
                      color: isDark ? Colors.amber : Colors.blueGrey,
                    ),
                    onPressed: () {
                      ref.read(themeProvider.notifier).toggleTheme(!isDark);
                    },
                  ),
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
              const SizedBox(height: 48),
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
              Container(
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
            ],
          ),
        ),
      ),
    );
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