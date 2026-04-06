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

  void _abrirConfiguracion() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Consumer(
          builder: (context, ref, child) {
            final themeMode = ref.watch(themeProvider);
            final isDark = themeMode == ThemeMode.dark;

            return Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Configuración del Sistema',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 20),
                  ListTile(
                    leading: const Icon(Icons.dark_mode),
                    title: const Text('Modo Oscuro'),
                    trailing: Switch(
                      value: isDark,
                      onChanged: (val) {
                        ref.read(themeProvider.notifier).toggleTheme(val);
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _intentarLogin() async {
    FocusScope.of(context).unfocus();

    // --- LÓGICA DE ENVÍO ---
    // Limpiamos los puntos para la lectura humana, pero DEJAMOS el guion para tu servidor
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

        // Guardar el nombre del usuario si está disponible
        if (result.userName != null && result.userName!.isNotEmpty) {
          ref.read(userNameProvider.notifier).state = result.userName;
        }

        // Guardar datos completos del usuario (perfil)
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
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isLoading = ref.watch(authControllerProvider);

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
                    icon: const Icon(Icons.settings, color: Colors.grey),
                    onPressed: _abrirConfiguracion,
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
                  RutFormatter(), // Restaurado con puntos y guion
                ],
                style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                decoration: const InputDecoration(hintText: '12.345.678-K'),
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
                  suffixIcon: IconButton(
                    icon: Icon(_isPasswordHidden
                        ? Icons.visibility_off
                        : Icons.visibility),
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

// --- FORMATEADOR RESTAURADO: CON PUNTOS Y GUION ---
class RutFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    if (newValue.text.isEmpty) return newValue.copyWith(text: '');

    // 1. Limpiamos el texto de entrada de cualquier cosa que no sea número o K
    String input =
        newValue.text.replaceAll(RegExp(r'[^0-9kK]'), '').toUpperCase();

    // 2. LÓGICA DE BLINDAJE: Solo permitimos la 'K' si es el ÚLTIMO carácter posible
    // Si hay una 'K' que NO está al final, la eliminamos.
    String cleanText = "";
    for (int i = 0; i < input.length; i++) {
      if (RegExp(r'[0-9]').hasMatch(input[i])) {
        cleanText += input[i];
      } else if (input[i] == 'K' && i == input.length - 1) {
        // Solo aceptamos la K si el usuario la acaba de escribir al final
        cleanText += input[i];
      }
    }

    // 3. Limitar a 9 caracteres (máximo RUT chileno: 8 números + 1 DV)
    if (cleanText.length > 9) cleanText = cleanText.substring(0, 9);

    // 4. Formatear con puntos y guion (Visual para el usuario)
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
