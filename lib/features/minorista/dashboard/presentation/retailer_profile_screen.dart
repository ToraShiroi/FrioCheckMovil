import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../auth/providers/auth_provider.dart';
import '../../../../core/theme/app_theme.dart';

class RetailerProfileScreen extends ConsumerWidget {
  const RetailerProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hasMultipleRoles = ref.watch(hasMultipleRolesProvider);
    final userProfile = ref.watch(userProfileProvider);
    final userName = ref.watch(userNameProvider) ?? 'Cliente FrioCheck';
    
    // Extracción cuidadosa de datos para no crashear
    final shortId = userProfile != null && userProfile['id'] != null 
        ? userProfile['id'].toString().substring(0, 8).toUpperCase() 
        : 'N/A';
    final email = userProfile?['email'] ?? 'No registrado';
    final phone = userProfile?['phone'] ?? 'No registrado';
    final address = userProfile?['address'] ?? 'No registrada';
    final rut = userProfile?['rut'] ?? 'No registrado';

    // Colores base (Respetando el diseño original)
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
        // Al estar en un BottomNavigationBar, no necesitamos botón de "atrás"
        automaticallyImplyLeading: false,
        title: Text('PERFIL DE CLIENTE',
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
            // --- SECCIÓN DE CABECERA (AVATAR DEL LOCAL) ---
            Stack(
              alignment: Alignment.bottomRight,
              children: [
                Container(
                  padding: const EdgeInsets.all(4),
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
                    // Cambiamos el icono a una tienda para el minorista
                    child: const Icon(Icons.storefront,
                        size: 50, color: Colors.grey),
                  ),
                ),
                // Iconito de check naranja (Cuenta verificada)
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
            Text(userName,
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: textColor,
                    fontSize: 24,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text('CLIENTE FRIOCHECK',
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
              child: Text('RUT: $rut'.toUpperCase(),
                  style: TextStyle(
                      color: isDark ? Colors.grey : Colors.grey.shade700,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5)),
            ),
            const SizedBox(height: 32),

            // --- INFORMACIÓN DE CONTACTO ---
            Align(
                alignment: Alignment.centerLeft,
                child: Text('DATOS DE CONTACTO',
                    style: TextStyle(
                        color: primaryCyan,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.0))),
            const SizedBox(height: 12),
            _buildInfoTile('REPRESENTANTE LEGAL', userName,
                Icons.person_outline, cardColor, isDark),
            const SizedBox(height: 8),
            _buildInfoTile('CORREO ELECTRÓNICO', email,
                Icons.email_outlined, cardColor, isDark),
            const SizedBox(height: 8),
            _buildInfoTile('TELÉFONO LOCAL', phone,
                Icons.phone_outlined, cardColor, isDark),
            const SizedBox(height: 24),

            // --- INFORMACIÓN DEL LOCAL ---
            Align(
                alignment: Alignment.centerLeft,
                child: Text('DATOS DEL NEGOCIO',
                    style: TextStyle(
                        color: primaryCyan,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.0))),
            const SizedBox(height: 12),
            _buildInfoTile(
                'DIRECCIÓN COMERCIAL',
                address,
                Icons.location_on_outlined,
                cardColor,
                isDark,
                iconColor: const Color(0xFF00E5FF)),
            const SizedBox(height: 8),
            _buildInfoTile('RUT EMPRESA', rut, Icons.badge_outlined,
                cardColor, isDark,
                iconColor: const Color(0xFF00E5FF)),
            const SizedBox(height: 24),

            // --- CONFIGURACIÓN Y CUENTA ---
            Align(
                alignment: Alignment.centerLeft,
                child: Text('AJUSTES Y DOCUMENTACIÓN',
                    style: TextStyle(
                        color: primaryCyan,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.0))),
            const SizedBox(height: 12),
            _buildSettingsTile('Contrato de Comodato',
                Icons.description_outlined, cardColor, isDark),
            _buildSettingsTile(
                'Notificaciones', Icons.notifications_none, cardColor, isDark),
            const SizedBox(height: 8),
            _buildSettingsTile(
                'Soporte FrioCheck', Icons.help_outline, cardColor, isDark),
            const SizedBox(height: 32),

            // --- BOTONES DE ACCIÓN ---

            // 1. Botón de Cambiar de Cuenta (SÓLO SI TIENE MÁS DE 1 ROL)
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
                  label: const Text('Cambiar Perfil',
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
