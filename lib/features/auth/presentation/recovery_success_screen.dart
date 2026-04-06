import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/auth_service.dart';
import '../../auth/providers/auth_provider.dart';

class RecoverySuccessScreen extends ConsumerStatefulWidget {
  final String identifier;
  final String userEmail;

  const RecoverySuccessScreen({
    super.key,
    this.identifier = '',
    this.userEmail = '',
  });

  @override
  ConsumerState<RecoverySuccessScreen> createState() =>
      _RecoverySuccessScreenState();
}

class _RecoverySuccessScreenState extends ConsumerState<RecoverySuccessScreen> {
  bool _isResending = false;
  int _attempts = 0;
  int _secondsRemaining = 0;
  String? _userEmail;
  bool _emailLoaded = false;
  bool _isLoadingEmail = true;

  static const int _maxAttempts = 3;
  static const int _cooldownSeconds = 60;

  @override
  void initState() {
    super.initState();
    // Prioridad: 1) userEmail pasadas por parámetro, 2) del profile, 3) identifier
    String? emailFromParam =
        widget.userEmail.isNotEmpty ? widget.userEmail : null;

    if (emailFromParam != null && emailFromParam.contains('@')) {
      _userEmail = emailFromParam;
      _emailLoaded = true;
      print('DEBUG RECOVERY: Email desde parámetro: $_userEmail');
    } else {
      // Intentar obtener del profile del usuario logueado
      _loadUserEmailFromProfile();
    }
  }

  void _loadUserEmailFromProfile() {
    // Obtener el email directamente desde el provider del usuario
    final userProfile = ref.read(userProfileProvider);
    if (userProfile != null && userProfile['email'] != null) {
      setState(() {
        _userEmail = userProfile['email'].toString();
        _emailLoaded = true;
        _isLoadingEmail = false;
      });
      print('DEBUG RECOVERY: Email desde profile: $_userEmail');
    } else if (widget.identifier.isNotEmpty) {
      // Si no hay profile, usar el identifier (RUT/email)
      setState(() {
        _userEmail = widget.identifier;
        _emailLoaded = true;
        _isLoadingEmail = false;
      });
      print(
          'DEBUG RECOVERY: No hay profile, usando identifier: ${widget.identifier}');
    } else {
      setState(() {
        _userEmail = 'correo@******.com';
        _emailLoaded = true;
        _isLoadingEmail = false;
      });
    }
  }

  String _maskEmail(String email) {
    if (email.isEmpty) return 'correo@******.com';
    final parts = email.split('@');
    if (parts.length != 2) return email;
    final username = parts[0];
    final domain = parts[1];
    if (username.length <= 3) {
      return '${username[0]}***@$domain';
    }
    return '${username.substring(0, 2)}****${username.substring(username.length - 1)}@$domain';
  }

  Future<void> _resendEmail() async {
    if (_secondsRemaining > 0 || _attempts >= _maxAttempts) return;

    setState(() => _isResending = true);

    try {
      // Usar AuthService para reenviar el correo
      final authService = AuthService();
      final success = await authService.resendRecoveryEmail(widget.identifier);

      if (!mounted) return;

      if (success) {
        setState(() {
          _attempts++;
          _secondsRemaining = _cooldownSeconds;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Correo de recuperación reenviado'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );

        // Iniciar temporizador
        _startCooldown();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Error al reenviar. Intenta más tarde.'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => _isResending = false);
    }
  }

  void _startCooldown() {
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 1));
      if (!mounted) return false;
      setState(() {
        if (_secondsRemaining > 0) _secondsRemaining--;
      });
      return _secondsRemaining > 0;
    });
  }

  bool get _isBlocked => _attempts >= _maxAttempts;
  bool get _canResend => _secondsRemaining == 0 && !_isBlocked;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back,
              color: isDark ? colorScheme.primary : Colors.black),
          onPressed: () => context.pop(),
        ),
        title: Text('Recuperar Contraseña',
            style: TextStyle(
                color: colorScheme.onSurface,
                fontSize: 16,
                fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // IMAGEN "PODIUM" CON LUZ NARANJA (Simulada por código)
            Container(
              height: 220,
              width: double.infinity,
              decoration: BoxDecoration(
                color:
                    isDark ? const Color(0xFF0D1117) : const Color(0xFF3A2A20),
                gradient: RadialGradient(
                  center: Alignment.bottomCenter,
                  radius: 0.8,
                  colors: [
                    const Color(0xFF00B4D8),
                    isDark ? const Color(0xFF09101C) : const Color(0xFF1E1E1E)
                  ],
                ),
              ),
              child: Stack(
                alignment: Alignment.bottomCenter,
                children: [
                  Container(
                    height: 20,
                    width: 150,
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.5),
                      borderRadius:
                          const BorderRadius.all(Radius.elliptical(150, 20)),
                      boxShadow: [
                        BoxShadow(
                            color: const Color(0xFF00E5FF).withOpacity(0.5),
                            blurRadius: 20)
                      ],
                    ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                children: [
                  // ÍCONO DE SOBRE
                  Container(
                    width: 70,
                    height: 70,
                    decoration: BoxDecoration(
                      color: isDark
                          ? Colors.white.withOpacity(0.1)
                          : const Color(0xFFFBE6D8),
                      shape: BoxShape.circle,
                      border: Border.all(
                          color: isDark
                              ? Colors.grey.withOpacity(0.3)
                              : Colors.transparent),
                    ),
                    child: const Icon(Icons.mark_email_read_outlined,
                        color: Color(0xFF00B4D8), size: 32),
                  ),
                  const SizedBox(height: 24),

                  Text(
                    '¡Instrucciones enviadas!',
                    style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onSurface),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Hemos enviado los pasos para restablecer tu contraseña al correo electrónico registrado:',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                  const SizedBox(height: 24),

                  // CONTENEDOR DEL CORREO ENMASCARADO
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 16),
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF131B2A)
                          : const Color(0xFFFCF3EE),
                      borderRadius: BorderRadius.circular(12),
                      border: isDark
                          ? Border.all(
                              color: colorScheme.primary.withOpacity(0.3))
                          : Border.all(color: const Color(0xFFF6D6C4)),
                    ),
                    child: _emailLoaded
                        ? Text(
                            _maskEmail(_userEmail ?? ''),
                            style: TextStyle(
                                color: isDark
                                    ? colorScheme.primary
                                    : const Color(0xFF00B4D8),
                                fontWeight: FontWeight.bold,
                                fontSize: 16),
                          )
                        : const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                  ),
                  const SizedBox(height: 32),

                  // Mensaje de bloqueo
                  if (_isBlocked) ...[
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.red.withOpacity(0.3)),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.warning_amber_rounded,
                              color: Colors.red, size: 24),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Has alcanzado el límite de intentos. Contacta a soporte técnico.',
                              style: TextStyle(color: Colors.red, fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],

                  const Text(
                    'Si no recibes el correo en unos minutos, revisa\ntu carpeta de correo no deseado (spam).',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const SizedBox(height: 32),

                  // BOTÓN VOLVER AL INICIO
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
                              borderRadius: BorderRadius.circular(12))),
                      onPressed: () => context.go(
                          '/login'), // Vuelve a la raíz limpiando el historial
                      child: const Text('VOLVER AL INICIO',
                          style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              letterSpacing: 1.0)),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // ENLACE REENVIAR CORREO
                  TextButton.icon(
                    onPressed:
                        _canResend && !_isResending ? _resendEmail : null,
                    icon: _isResending
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Icon(Icons.refresh,
                            size: 16,
                            color: _canResend
                                ? (isDark
                                    ? colorScheme.primary
                                    : const Color(0xFF00B4D8))
                                : Colors.grey),
                    label: _secondsRemaining > 0
                        ? Text(
                            'Reenviar en $_secondsRemaining seg',
                            style: const TextStyle(color: Colors.grey),
                          )
                        : Text(
                            _isBlocked
                                ? 'Contacta a soporte técnico'
                                : 'Reenviar correo de recuperación',
                            style: TextStyle(
                                color: _canResend
                                    ? (isDark
                                        ? colorScheme.primary
                                        : const Color(0xFF00B4D8))
                                    : Colors.grey)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
