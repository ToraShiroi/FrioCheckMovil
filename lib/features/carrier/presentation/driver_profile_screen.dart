import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../auth/providers/auth_provider.dart';

class DriverProfileScreen extends ConsumerWidget {
  const DriverProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hasMultipleRoles = ref.watch(hasMultipleRolesProvider);

    // Colores base adaptados al Transportista (Estilo FrioCheck)
    final backgroundColor = isDark ? const Color(0xFF09101C) : const Color(0xFFF8F9FA);
    final cardColor = isDark ? const Color(0xFF131B2A) : Colors.white;
    final textColor = colorScheme.onSurface;
    final primaryCyan = isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8);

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
        title: Text('PERFIL TRANSPORTISTA',
            style: TextStyle(
                color: textColor,
                fontSize: 14,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.0)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.edit_outlined, color: primaryCyan, size: 20),
            onPressed: () {
              // Acción para editar perfil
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
            // --- SECCIÓN DE CABECERA ---
            Stack(
              alignment: Alignment.bottomRight,
              children: [
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: isDark
                          ? [primaryCyan, const Color(0xFF0077B6)]
                          : [Colors.grey.shade300, Colors.grey.shade300],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: CircleAvatar(
                    radius: 50,
                    backgroundColor: Colors.grey.shade200,
                    child: const Icon(Icons.local_shipping,
                        size: 50, color: Colors.grey),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: backgroundColor,
                    shape: BoxShape.circle,
                  ),
                  child: CircleAvatar(
                    radius: 12,
                    backgroundColor: primaryCyan,
                    child: const Icon(Icons.check, color: Colors.white, size: 14),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text('Juan Carlos Pérez',
                style: TextStyle(
                    color: textColor,
                    fontSize: 24,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text('CONDUCTOR LOGÍSTICA A1',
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
              child: Text('ID DE EMPLEADO: #D-77821',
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
                child: Text('DATOS ADMINISTRATIVOS',
                    style: TextStyle(
                        color: primaryCyan,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.0))),
            const SizedBox(height: 12),
            _buildInfoTile('RUT', '12.345.678-K',
                Icons.badge_outlined, cardColor, isDark, primaryCyan),
            const SizedBox(height: 8),
            _buildInfoTile('CORREO CORPORATIVO', 'j.perez@friocheck.cl',
                Icons.email_outlined, cardColor, isDark, primaryCyan),
            const SizedBox(height: 8),
            _buildInfoTile('CENTRO DE COSTO', 'Bodega Central - RM',
                Icons.business_center_outlined, cardColor, isDark, primaryCyan),
            const SizedBox(height: 24),

            // --- INFORMACIÓN DEL VEHÍCULO ---
            Align(
                alignment: Alignment.centerLeft,
                child: Text('VEHÍCULO ASIGNADO',
                    style: TextStyle(
                        color: primaryCyan,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.0))),
            const SizedBox(height: 12),
            _buildInfoTile('PATENTE', 'HX-BD-22',
                Icons.local_shipping_outlined, cardColor, isDark, primaryCyan,
                iconColor: const Color(0xFFFA8B3B)),
            const SizedBox(height: 8),
            _buildInfoTile('TIPO DE CARGA', 'Frío (Mantenimiento y Pedidos)',
                Icons.ac_unit, cardColor, isDark, primaryCyan,
                iconColor: const Color(0xFFFA8B3B)),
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
                onTap: () => context.push('/change-password')),
            const SizedBox(height: 8),
            _buildSettingsTile(
                'Soporte App Logística', Icons.help_outline, cardColor, isDark),
            const SizedBox(height: 32),

            // --- BOTONES DE ACCIÓN ---

            // 1. Botón de Cambiar de Cuenta (Solo si hay múltiples roles)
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
                    backgroundColor: primaryCyan,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25)),
                    elevation: isDark ? 0 : 5,
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],

            // 2. Botón de Cerrar Sesión
            SizedBox(
              width: double.infinity,
              height: 50,
              child: OutlinedButton.icon(
                onPressed: () {
                  clearAuthSession(ref);
                  context.go('/login');
                },
                icon: Icon(Icons.logout, color: primaryCyan),
                label: Text('Cerrar Sesión Segura',
                    style: TextStyle(
                        color: primaryCyan, fontWeight: FontWeight.bold)),
                style: OutlinedButton.styleFrom(
                  backgroundColor: isDark ? const Color(0xFF131B2A) : Colors.white,
                  side: BorderSide(
                      color: isDark
                          ? Colors.white.withOpacity(0.1)
                          : Colors.grey.shade300),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25)),
                ),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  // WIDGETS AUXILIARES
  Widget _buildInfoTile(String title, String subtitle, IconData icon,
      Color cardColor, bool isDark, Color defaultColor,
      {Color? iconColor}) {
    final finalIconColor = iconColor ?? defaultColor;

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
              color: finalIconColor.withOpacity(isDark ? 0.1 : 0.05),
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
                        fontWeight: FontWeight.bold)),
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
      margin: const EdgeInsets.only(bottom: 8),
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