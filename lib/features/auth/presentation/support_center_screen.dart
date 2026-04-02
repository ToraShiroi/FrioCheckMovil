import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class SupportCenterScreen extends StatelessWidget {
  const SupportCenterScreen({super.key});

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
              color: isDark ? Colors.white : Colors.black),
          onPressed: () => context.pop(),
        ),
        title: Text('Centro de Soporte',
            style: TextStyle(
                color: colorScheme.onSurface,
                fontSize: 16,
                fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: Icon(Icons.help_outline,
                color: isDark ? Colors.grey : Colors.black54),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // TÍTULO CON EFECTO NEÓN EN MODO OSCURO
            Text(
              '¿Cómo podemos\nayudarte?',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                height: 1.2,
                color: Colors.white,
                shadows: isDark
                    ? [
                        const Shadow(color: Color(0xFF1CB4D5), blurRadius: 15)
                      ] // Resplandor celeste
                    : [],
              ).copyWith(
                  color: isDark ? Colors.white : const Color(0xFF1E232C)),
            ),
            const SizedBox(height: 12),
            const Text(
              'Selecciona una categoría para encontrar una solución rápida o reportar un problema.',
              style: TextStyle(fontSize: 14, color: Colors.grey, height: 1.5),
            ),
            const SizedBox(height: 32),

            // LISTA DE OPCIONES
            _buildSupportOption(
              context: context,
              icon: Icons.contactless_outlined,
              title: 'Falla con NFC',
              subtitle: 'Problemas al leer tarjetas o dispositivos',
              isDark: isDark,
            ),
            _buildSupportOption(
              context: context,
              icon: Icons.login_outlined,
              title: 'Falla al iniciar sesión',
              subtitle: 'Error en contraseña o acceso denegado',
              isDark: isDark,
            ),
            _buildSupportOption(
              context: context,
              icon: Icons.person_outline,
              title: 'Problemas con la cuenta',
              subtitle: 'Gestión de perfil, datos o privacidad',
              isDark: isDark,
            ),
            _buildSupportOption(
              context: context,
              icon: Icons.error_outline,
              title: 'Error en la aplicación',
              subtitle: 'Cierres inesperados o lentitud',
              isDark: isDark,
            ),

            const SizedBox(height: 16),

            // TARJETA INFERIOR: CONTACTAR A SOPORTE
            Container(
              padding: const EdgeInsets.all(24.0),
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF131B2A)
                    : const Color(0xFFFCF3EE), // Fondo oscuro o crema
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  Text(
                    '¿No encuentras lo que buscas?',
                    style: TextStyle(
                        color: colorScheme.onSurface,
                        fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    height: 50,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      gradient: isDark
                          ? const LinearGradient(
                              colors: [Color(0xFF00E5FF), Color(0xFF00B4D8)],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter)
                          : null,
                      color: isDark ? null : const Color(0xFF00B4D8),
                    ),
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () {},
                      icon:
                          const Icon(Icons.support_agent, color: Colors.white),
                      label: Text(
                        isDark ? 'CONTACTAR A SOPORTE' : 'Contactar a Soporte',
                        style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // FOOTER (Horarios y enlaces)
            Center(
              child: Column(
                children: [
                  Text('HORARIO DE ATENCIÓN: 24/7',
                      style: TextStyle(
                          color: isDark ? const Color(0xFF1CB4D5) : Colors.grey,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.0)),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('Términos y Condiciones',
                          style: TextStyle(
                              color: isDark
                                  ? Colors.grey
                                  : const Color(0xFF00B4D8),
                              fontSize: 10)),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8.0),
                        child: Text('•',
                            style: TextStyle(color: Colors.grey, fontSize: 10)),
                      ),
                      Text('Privacidad',
                          style: TextStyle(
                              color: isDark
                                  ? Colors.grey
                                  : const Color(0xFF00B4D8),
                              fontSize: 10)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  // WIDGET REUTILIZABLE PARA LAS OPCIONES DE LA LISTA
  Widget _buildSupportOption({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required bool isDark,
  }) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF131B2A) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: isDark ? Border.all(color: Colors.grey.withOpacity(0.1)) : null,
        boxShadow: isDark
            ? []
            : [
                BoxShadow(
                    color: Colors.grey.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 5)),
              ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: isDark
                ? const Color(0xFF2A201A)
                : const Color(0xFFFEF0E6), // Círculo oscuro/claro
            shape: BoxShape.circle,
            border: isDark
                ? Border.all(color: const Color(0xFF00B4D8).withOpacity(0.3))
                : null,
          ),
          child: Icon(icon, color: const Color(0xFF00B4D8)),
        ),
        title: Text(title,
            style: TextStyle(
                fontWeight: FontWeight.bold,
                color: colorScheme.onSurface,
                fontSize: 15)),
        subtitle: Text(subtitle,
            style: const TextStyle(color: Colors.grey, fontSize: 12)),
        trailing: Icon(Icons.arrow_forward_ios,
            size: 16, color: isDark ? colorScheme.primary : Colors.grey),
        onTap: () {
          // Aquí en el futuro se abrirá el chat o formulario de soporte
        },
      ),
    );
  }
}
