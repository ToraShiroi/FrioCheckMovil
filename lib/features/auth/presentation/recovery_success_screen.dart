import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class RecoverySuccessScreen extends StatelessWidget {
  const RecoverySuccessScreen({super.key});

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
                    child: Text(
                      'jo********@gmail.com',
                      style: TextStyle(
                          color: isDark
                              ? colorScheme.primary
                              : const Color(0xFF00B4D8),
                          fontWeight: FontWeight.bold,
                          fontSize: 16),
                    ),
                  ),
                  const SizedBox(height: 32),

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
                    onPressed: () {},
                    icon: Icon(Icons.refresh,
                        size: 16,
                        color: isDark
                            ? colorScheme.primary
                            : const Color(0xFF00B4D8)),
                    label: Text('Reenviar correo de recuperación',
                        style: TextStyle(
                            color: isDark
                                ? colorScheme.primary
                                : const Color(0xFF00B4D8))),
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
