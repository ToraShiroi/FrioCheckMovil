import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../auth/providers/auth_provider.dart';
import '../../../../core/theme/app_theme.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hasMultipleRoles = ref.watch(hasMultipleRolesProvider);

    // Obtener datos del usuario desde el provider
    final userProfile = ref.watch(userProfileProvider);
    final userName = ref.watch(userNameProvider);

    // Datos del usuario (con valores por defecto si no hay datos)
    final firstName = userProfile?['firstName'] ?? '';
    final lastName = userProfile?['lastName'] ?? '';
    final email = userProfile?['email'] ?? '';
    final phone = userProfile?['phone'] ??
        userProfile?['telefono'] ??
        userProfile?['mobile'] ??
        '';
    final rut = userProfile?['rut'] ??
        userProfile?['identifier'] ??
        userProfile?['dni'] ??
        '';
    final id = userProfile?['id'] ?? '';

    // Manejar role que viene como array [[VENDOR]] o [VENDOR]
    dynamic roleData = userProfile?['role'];
    String roleString = 'VENDEDOR';
    if (roleData is List && roleData.isNotEmpty) {
      // Si es [[VENDOR]], tomar el primer elemento del primer array
      if (roleData.first is List) {
        roleString = roleData.first.first?.toString() ?? 'VENDEDOR';
      } else {
        roleString = roleData.first?.toString() ?? 'VENDEDOR';
      }
    } else if (roleData is String) {
      roleString = roleData;
    }

    final tenantId = userProfile?['tenantId'] ?? '';

    // Debug: mostrar todos los datos disponibles
    print('DEBUG PROFILE: userProfile = $userProfile');
    print('DEBUG PROFILE: roleData = $roleData, roleString = $roleString');

    // Nombre completo
    final fullName = userName ??
        (firstName.isNotEmpty ? '$firstName $lastName'.trim() : 'Usuario');

    // Role label - personalizar para mostrar texto amigable
    String roleLabel = 'VENDEDOR AUTORIZADO';
    switch (roleString.toUpperCase()) {
      case 'VENDOR':
        roleLabel = 'VENDEDOR AUTORIZADO';
        break;
      case 'TECHNICIAN':
      case 'TECNICO':
        roleLabel = 'TÉCNICO AUTORIZADO';
        break;
      case 'ADMIN':
      case 'ADMINISTRATOR':
        roleLabel = 'ADMINISTRADOR';
        break;
      case 'DRIVER':
      case 'TRANSPORTISTA':
        roleLabel = 'TRANSPORTISTA';
        break;
      default:
        roleLabel = roleString;
    }

    // Colores base
    final backgroundColor =
        isDark ? const Color(0xFF09101C) : const Color(0xFFF8F9FA);
    final cardColor = isDark ? const Color(0xFF131B2A) : Colors.white;
    final textColor = colorScheme.onSurface;
    final primaryCyan =
        isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8);

    return Scaffold(
      backgroundColor: backgroundColor,

      // 1. APP BAR
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: primaryCyan),
          onPressed: () => context.pop(),
        ),
        title: Text('PERFIL DE USUARIO',
            style: TextStyle(
                color: textColor,
                fontSize: 14,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.0)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(
              isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
              color: primaryCyan,
              size: 22,
            ),
            onPressed: () {
              ref.read(themeProvider.notifier).toggleTheme(!isDark);
            },
          ),
          const SizedBox(width: 8),
        ],
      ),

      // 2. CUERPO SCROLLEABLE
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
        child: Column(
          children: [
            // --- SECCIÓN DE CABECERA (AVATAR Y NOMBRES) ---
            Stack(
              alignment: Alignment.bottomRight,
              children: [
                Container(
                  padding:
                      const EdgeInsets.all(4), // Espacio para el aro degradado
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: isDark
                          ? [const Color(0xFF00E5FF), const Color(0xFF10B981)]
                          : [Colors.grey.shade300, Colors.grey.shade300],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: CircleAvatar(
                    radius: 50,
                    backgroundColor: Colors.grey.shade200,
                    // Placeholder para la foto
                    child:
                        const Icon(Icons.person, size: 50, color: Colors.grey),
                  ),
                ),
                // Iconito de check naranja
                Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: backgroundColor,
                    shape: BoxShape.circle,
                  ),
                  child: const CircleAvatar(
                    radius: 12,
                    backgroundColor: Color(0xFF00E5FF),
                    child: Icon(Icons.check, color: Colors.white, size: 14),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(fullName,
                style: TextStyle(
                    color: textColor,
                    fontSize: 24,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(roleLabel,
                style: TextStyle(
                    color: primaryCyan,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.0)),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1A2232) : Colors.grey.shade200,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text('RUT: ${rut.isNotEmpty ? rut : 'No disponible'}',
                  style: TextStyle(
                      color: isDark ? Colors.grey : Colors.grey.shade700,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5)),
            ),
            const SizedBox(height: 32),

            // --- INFORMACIÓN PERSONAL ---
            Align(
                alignment: Alignment.centerLeft,
                child: Text('INFORMACIÓN PERSONAL',
                    style: TextStyle(
                        color: primaryCyan,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.0))),
            const SizedBox(height: 12),
            _buildInfoTile(
                'NOMBRE COMPLETO',
                fullName.isNotEmpty ? fullName : 'No disponible',
                Icons.person_outline,
                cardColor,
                isDark),
            const SizedBox(height: 8),
            _buildInfoTile(
                'CORREO ELECTRÓNICO',
                email.isNotEmpty ? email : 'No disponible',
                Icons.email_outlined,
                cardColor,
                isDark),
            const SizedBox(height: 8),
            _buildInfoTile(
                'TELÉFONO',
                phone.isNotEmpty ? phone : 'No disponible',
                Icons.phone_outlined,
                cardColor,
                isDark),
            const SizedBox(height: 8),
            _buildInfoTile(
                'RUT / IDENTIFICADOR',
                rut.isNotEmpty ? rut : 'No disponible',
                Icons.badge_outlined,
                cardColor,
                isDark),
            const SizedBox(height: 24),

            // --- INFORMACIÓN PROFESIONAL ---
            Align(
                alignment: Alignment.centerLeft,
                child: Text('INFORMACIÓN PROFESIONAL',
                    style: TextStyle(
                        color: primaryCyan,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.0))),
            const SizedBox(height: 12),
            _buildInfoTile('ZONA ASIGNADA', 'Región Metropolitana - Sector Sur',
                Icons.map_outlined, cardColor, isDark,
                iconColor: const Color(0xFF00E5FF)),
            const SizedBox(height: 8),
            _buildInfoTile('ANTIGÜEDAD', '4 años y 6 meses',
                Icons.calendar_today_outlined, cardColor, isDark,
                iconColor: const Color(0xFF00E5FF)),
            const SizedBox(height: 24),

            // --- CONFIGURACIÓN Y CUENTA ---
            Align(
                alignment: Alignment.centerLeft,
                child: Text('CONFIGURACIÓN Y CUENTA',
                    style: TextStyle(
                        color: primaryCyan,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.0))),
            const SizedBox(height: 12),
            _buildSettingsTile(
                'Cambiar Contraseña', Icons.lock_outline, cardColor, isDark,
                onTap: () {
              context.push('/change-password');
            }),
            _buildSettingsTile(
                'Notificaciones', Icons.notifications_none, cardColor, isDark),
            const SizedBox(height: 8),
            _buildSettingsTile('Política de Privacidad',
                Icons.privacy_tip_outlined, cardColor, isDark),
            const SizedBox(height: 32),

            // --- BOTONES DE ACCIÓN ---

            // 1. Botón de Cambiar de Cuenta (SÓLO SE MUESTRA SI hasMultipleRoles ES TRUE)
            if (hasMultipleRoles) ...[
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: () {
                    final roles = ref.read(userRolesProvider);
                    context.push('/role-selection', extra: roles);
                  },
                  icon: const Icon(Icons.swap_horiz, color: Colors.white),
                  label: const Text('Cambiar de Cuenta',
                      style: TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00E5FF),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25)),
                    elevation: isDark ? 0 : 5,
                    shadowColor: const Color(0xFF00E5FF).withOpacity(0.5),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],

            // 2. Botón de Cerrar Sesión (SIEMPRE VISIBLE)
            SizedBox(
              width: double.infinity,
              height: 50,
              child: OutlinedButton.icon(
                onPressed: () {
                  clearAuthSession(ref);
                  context.go('/login');
                },
                icon: const Icon(Icons.logout, color: Color(0xFF00E5FF)),
                label: const Text('Cerrar Sesión',
                    style: TextStyle(
                        color: Color(0xFF00E5FF), fontWeight: FontWeight.bold)),
                style: OutlinedButton.styleFrom(
                  backgroundColor:
                      isDark ? const Color(0xFF131B2A) : Colors.white,
                  side: BorderSide(
                      color: isDark
                          ? Colors.white.withOpacity(0.1)
                          : Colors.grey.shade300),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25)),
                ),
              ),
            ),
            const SizedBox(height: 40), // Espacio extra al final
          ],
        ),
      ),
    );
  }

  // WIDGETS AUXILIARES PARA LIMPIAR EL CÓDIGO

  Widget _buildInfoTile(String title, String subtitle, IconData icon,
      Color cardColor, bool isDark,
      {Color? iconColor}) {
    final defaultIconColor =
        isDark ? const Color(0xFF00E5FF) : const Color(0xFF00E5FF);
    final finalIconColor = iconColor ?? defaultIconColor;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: isDark
            ? Border.all(color: Colors.white.withOpacity(0.05))
            : Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isDark
                  ? finalIconColor.withOpacity(0.1)
                  : const Color(0xFFFEF0E6),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: finalIconColor, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: TextStyle(
                        color: Colors.grey.shade500,
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5)),
                const SizedBox(height: 2),
                Text(subtitle,
                    style: TextStyle(
                        color: isDark ? Colors.white : const Color(0xFF1E232C),
                        fontSize: 13,
                        fontWeight: FontWeight.bold)),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildSettingsTile(
      String title, IconData icon, Color cardColor, bool isDark,
      {VoidCallback? onTap}) {
    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: isDark
            ? Border.all(color: Colors.white.withOpacity(0.05))
            : Border.all(color: Colors.grey.shade200),
      ),
      child: ListTile(
        leading: Icon(icon, color: Colors.grey.shade400, size: 22),
        title: Text(title,
            style: TextStyle(
                color: isDark ? Colors.white : const Color(0xFF1E232C),
                fontSize: 14,
                fontWeight: FontWeight.bold)),
        trailing: Icon(Icons.arrow_forward_ios,
            size: 14, color: Colors.grey.shade600),
        onTap: onTap,
      ),
    );
  }
}
