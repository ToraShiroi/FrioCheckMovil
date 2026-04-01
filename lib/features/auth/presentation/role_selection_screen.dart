import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class RoleSelectionScreen extends StatelessWidget {
  // 1. VARIABLE DINÁMICA: La lista de roles que tiene el usuario
  final List<String> availableRoles;

  // 2. CONSTRUCTOR: Pedimos la lista. Si no mandan nada, por seguridad mostramos vacío.
  const RoleSelectionScreen({
    super.key,
    this.availableRoles = const [],
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDark
                ? [const Color(0xFF0A192F), const Color(0xFF050B14)]
                : [const Color(0xFFF0F4F8), const Color(0xFFE2E8F0)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // APP BAR TRANSPARENTE
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
                child: Row(
                  children: [
                    IconButton(
                      icon: Icon(Icons.arrow_back,
                          color: isDark
                              ? const Color(0xFF1CB4D5)
                              : colorScheme.primary),
                      onPressed: () => context.pop(),
                    ),
                    const Expanded(
                      child: Text(
                        'Selección de rol',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // SALUDO
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '¡Hola de nuevo!', // Quitamos el nombre "Juan" quemado por ahora
                      style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        height: 1.1,
                        color: isDark ? Colors.white : const Color(0xFF1E232C),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Selecciona tu rol para continuar',
                      style: TextStyle(
                        fontSize: 16,
                        color: isDark
                            ? Colors.grey.shade400
                            : Colors.grey.shade700,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 40),

              // LISTA DE ROLES DINÁMICA
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Column(
                    children: [
                      // VENDEDOR
                      if (availableRoles.contains('VENDEDOR') ||
                          availableRoles.contains('SELLER') ||
                          availableRoles.contains('VENDOR'))
                        _buildRoleCard(
                          context: context,
                          icon: Icons.storefront_outlined,
                          title: 'Vendedor',
                          iconColor: const Color(0xFF60A5FA),
                          isDark: isDark,
                          onTap: () => context.go('/home'),
                        ),

                      // MINORISTA
                      if (availableRoles.contains('MINORISTA') ||
                          availableRoles.contains('RETAILER'))
                        _buildRoleCard(
                          context: context,
                          icon: Icons.shopping_bag_outlined,
                          title: 'Minorista',
                          iconColor: const Color(0xFF22D3EE),
                          isDark: isDark,
                          onTap: () => context.go('/retailer-dashboard'),
                        ),

                      // TÉCNICO
                      if (availableRoles.contains('TECNICO') ||
                          availableRoles.contains('TECHNICIAN'))
                        _buildRoleCard(
                          context: context,
                          icon: Icons.build_outlined,
                          title: 'Técnico',
                          iconColor: const Color(0xFFFBBF24),
                          isDark: isDark,
                          onTap: () => context.go('/technician-dashboard'),
                        ),

                      // TRANSPORTISTA (Opcional, si lo usas)
                      if (availableRoles.contains('TRANSPORTISTA') ||
                          availableRoles.contains('DRIVER') ||
                          availableRoles.contains('TRANSPORTER'))
                        _buildRoleCard(
                          context: context,
                          icon: Icons.local_shipping_outlined,
                          title: 'Transportista',
                          iconColor: const Color(0xFF3B82F6),
                          isDark: isDark,
                          onTap: () => context.go('/carrier-dashboard'),
                        ),

                      // Mensaje por si no tiene roles válidos
                      if (availableRoles.isEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 20.0),
                          child: Text(
                            'No tienes roles asignados. Contacta a soporte.',
                            style: TextStyle(color: Colors.red.shade400),
                            textAlign: TextAlign.center,
                          ),
                        )
                    ],
                  ),
                ),
              ),

              // BOTÓN CERRAR SESIÓN
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Center(
                  child: OutlinedButton.icon(
                    onPressed: () => context.go('/login'),
                    icon: Icon(Icons.logout,
                        size: 18,
                        color: isDark
                            ? Colors.grey.shade400
                            : Colors.grey.shade700),
                    label: Text(
                      'CERRAR SESIÓN',
                      style: TextStyle(
                        color: isDark
                            ? Colors.grey.shade400
                            : Colors.grey.shade700,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.0,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 32, vertical: 16),
                      side: BorderSide(
                          color: isDark
                              ? Colors.white.withOpacity(0.1)
                              : Colors.grey.shade300),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      backgroundColor: isDark
                          ? Colors.white.withOpacity(0.05)
                          : Colors.grey.shade100,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // WIDGET REUTILIZABLE PARA LAS TARJETAS DE ROL
  Widget _buildRoleCard({
    required BuildContext context,
    required IconData icon,
    required String title,
    required Color iconColor,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0D131C) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: isDark
            ? Border.all(color: Colors.white.withOpacity(0.05))
            : Border.all(color: Colors.grey.shade200),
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
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: iconColor.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: iconColor),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: isDark ? Colors.white : const Color(0xFF1E232C),
          ),
        ),
        trailing: Icon(
          Icons.arrow_forward_ios,
          size: 14,
          color: isDark ? iconColor : Colors.grey,
        ),
        onTap: onTap,
      ),
    );
  }
}
