import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/auth_provider.dart';
import '../data/auth_service.dart';

class RecoveryRequestScreen extends ConsumerStatefulWidget {
  const RecoveryRequestScreen({super.key});

  @override
  ConsumerState<RecoveryRequestScreen> createState() =>
      _RecoveryRequestScreenState();
}

class _RecoveryRequestScreenState extends ConsumerState<RecoveryRequestScreen> {
  final _rutController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _rutController.dispose();
    super.dispose();
  }

  // --- FUNCIÓN DE VERIFICACIÓN CON EL BACKEND ---
  Future<void> _intentarRecuperacion() async {
    FocusScope.of(context).unfocus();

    // Limpiamos los puntos para el envío, pero mantenemos el guion
    final rutLimpio = _rutController.text.trim().replaceAll('.', '');

    if (rutLimpio.isEmpty || rutLimpio.length < 8) {
      _mostrarError('Por favor, ingresa un RUT válido.');
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Usamos el endpoint check-user que ahora devuelve el email
      final authService = ref.read(authServiceProvider);
      final userData = await authService.checkUser(rutLimpio);

      if (!mounted) return;

      if (userData != null &&
          userData['exists'] == true &&
          userData['active'] == true) {
        // Obtener el email de la respuesta
        String? userEmail = userData['email']?.toString();
        if (userEmail == null || userEmail.isEmpty) {
          userEmail = userData['user']?['email']?.toString();
        }

        print('DEBUG RECOVERY: Email encontrado: $userEmail');

        // Pasar el email a la siguiente pantalla
        context.push('/recovery-success', extra: {
          'identifier': rutLimpio,
          'email': userEmail ?? '',
        });
      } else {
        _mostrarError('El RUT ingresado no existe en nuestros registros.');
      }
    } catch (e) {
      if (!mounted) return;
      _mostrarError('Error de conexión. Inténtalo más tarde.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _mostrarError(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 16),
              // CABECERA
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () => context.push('/support'),
                  icon: const Icon(Icons.info_outline,
                      size: 16, color: Color(0xFF00E5FF)),
                  label: const Text(
                    'REPORTAR UN PROBLEMA',
                    style: TextStyle(
                      color: Color(0xFF00E5FF),
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                      letterSpacing: 1.0,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 40),

              // TARJETA DE RECUPERACIÓN
              Container(
                padding: const EdgeInsets.all(24.0),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF131B2A) : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: isDark
                      ? Border.all(color: Colors.grey.withOpacity(0.1))
                      : null,
                  boxShadow: isDark
                      ? []
                      : [
                          BoxShadow(
                              color: Colors.grey.withOpacity(0.1),
                              blurRadius: 20,
                              offset: const Offset(0, 10)),
                        ],
                ),
                child: Column(
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF00E5FF), Color(0xFF00B4D8)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                              color: const Color(0xFF00B4D8).withOpacity(0.4),
                              blurRadius: 15,
                              offset: const Offset(0, 5)),
                        ],
                      ),
                      child: const Icon(Icons.lock_reset_rounded,
                          color: Colors.white, size: 42),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Recuperar\ncontraseña',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: colorScheme.onSurface,
                          height: 1.2),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Ingresa tu RUT para validar tu cuenta y enviarte las instrucciones.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                    const SizedBox(height: 32),

                    // INPUT RUT
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text('RUT',
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: isDark
                                  ? colorScheme.primary
                                  : const Color(0xFF2B323A),
                              fontSize: 12,
                              letterSpacing: 1.1)),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _rutController,
                      enabled: !_isLoading,
                      autocorrect: false,
                      enableSuggestions: false,
                      keyboardType: TextInputType.visiblePassword,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9kK]')),
                        RutFormatterBlindado(),
                      ],
                      style: TextStyle(
                          color: isDark ? Colors.white : Colors.black87),
                      decoration:
                          const InputDecoration(hintText: '12.345.678-K'),
                    ),
                    const SizedBox(height: 32),

                    // BOTÓN CONTINUAR
                    Container(
                      width: double.infinity,
                      height: 56,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        gradient: const LinearGradient(
                            colors: [Color(0xFF00E5FF), Color(0xFF00B4D8)],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter),
                      ),
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: _isLoading ? null : _intentarRecuperacion,
                        child: _isLoading
                            ? const SizedBox(
                                height: 24,
                                width: 24,
                                child: CircularProgressIndicator(
                                    color: Colors.white, strokeWidth: 2))
                            : const Text('VERIFICAR RUT',
                                style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                    letterSpacing: 1.0)),
                      ),
                    ),
                    const SizedBox(height: 24),

                    TextButton.icon(
                      onPressed: () => context.pop(),
                      icon: Icon(Icons.arrow_back,
                          size: 16,
                          color: isDark
                              ? colorScheme.primary
                              : const Color(0xFF00B4D8)),
                      label: Text('Volver al inicio de sesión',
                          style: TextStyle(
                              color: isDark
                                  ? colorScheme.primary
                                  : const Color(0xFF00B4D8))),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),
              const Divider(),
              const SizedBox(height: 16),
              const Center(
                  child: Text('© 2026 FrioCheck v2.4',
                      style: TextStyle(color: Colors.grey, fontSize: 12))),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

// --- FORMATEADOR BLINDADO ---
class RutFormatterBlindado extends TextInputFormatter {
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
