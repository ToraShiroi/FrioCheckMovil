import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/providers/auth_provider.dart';

class AppDrawer extends ConsumerWidget {
  final String currentRoute;
  final VoidCallback? onHomeTapped;
  final VoidCallback? onInventoryTapped;
  final VoidCallback? onOrdersTapped;
  final VoidCallback? onProfileTapped;

  const AppDrawer(
      {super.key, 
      required this.currentRoute, 
      this.onHomeTapped, 
      this.onInventoryTapped,
      this.onOrdersTapped,
      this.onProfileTapped});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final roles = ref.watch(userRolesProvider);
    final activeRole = ref.watch(activeRoleProvider);
    final hasMultipleRoles = ref.watch(hasMultipleRolesProvider);
    final primaryCyan =
        isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8);
    final backgroundColor = isDark ? const Color(0xFF09101C) : Colors.white;
    final cardColor =
        isDark ? const Color(0xFF131B2A) : const Color(0xFFF8F9FA);
    final textColor = isDark ? Colors.white : const Color(0xFF1E232C);
    final subtitleColor = isDark ? Colors.grey.shade400 : Colors.grey.shade600;

    final currentRole =
        activeRole ?? (roles.isNotEmpty ? roles.first : 'VENDOR');

    return Drawer(
      backgroundColor: backgroundColor,
      child: SafeArea(
        child: Column(
          children: [
            _buildHeader(
                context, currentRole, primaryCyan, textColor, subtitleColor),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: _getMenuItems(context, ref, currentRole, currentRoute,
                    isDark, hasMultipleRoles, roles),
              ),
            ),
            _buildFooter(context, ref, isDark, subtitleColor),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, String role, Color primaryCyan,
      Color textColor, Color subtitleColor) {
    final roleInfo = _getRoleInfo(role);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            primaryCyan.withOpacity(0.15),
            Colors.transparent,
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: primaryCyan.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(roleInfo['icon'] as IconData,
                    color: primaryCyan, size: 32),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'FrioCheck',
                      style: TextStyle(
                        color: textColor,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Container(
                      margin: const EdgeInsets.only(top: 4),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: primaryCyan.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        roleInfo['label'] as String,
                        style: TextStyle(
                          color: primaryCyan,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Column _getMenuItems(
      BuildContext context,
      WidgetRef ref,
      String role,
      String currentRoute,
      bool isDark,
      bool hasMultipleRoles,
      List<String> roles) {
    final primaryCyan =
        isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8);
    final textColor = isDark ? Colors.white : const Color(0xFF1E232C);
    final cardColor =
        isDark ? const Color(0xFF131B2A) : const Color(0xFFF8F9FA);

    List<Widget> items = [];

    switch (role) {
      case 'VENDOR':
      case 'VENDEDOR':
        items = [
          _buildSectionTitle('ACCIONES', textColor),
          _buildMenuItem(context, Icons.home_rounded, 'Inicio', '/home',
              currentRoute == '/home', primaryCyan, cardColor, textColor),
          _buildMenuItem(
              context,
              Icons.nfc_rounded,
              'Iniciar Visita',
              '/nfc-scan',
              currentRoute == '/nfc-scan',
              primaryCyan,
              cardColor,
              textColor),
          _buildMenuItem(
              context,
              Icons.route_rounded,
              'Ruta del Día',
              '/daily-route',
              currentRoute == '/daily-route',
              primaryCyan,
              cardColor,
              textColor),
          _buildMenuItem(
              context,
              Icons.bar_chart_rounded,
              'Métricas',
              '/metrics',
              currentRoute == '/metrics',
              primaryCyan,
              cardColor,
              textColor),
          _buildMenuItem(
              context,
              Icons.map_rounded,
              'Mapa de Clientes',
              '/customer-map',
              currentRoute == '/customer-map',
              primaryCyan,
              cardColor,
              textColor),
          const SizedBox(height: 16),
          _buildSectionTitle('AYUDA', textColor),
          _buildMenuItem(context, Icons.school_rounded, 'Tutorial',
              '/onboarding', false, primaryCyan, cardColor, textColor),
          _buildMenuItem(
              context,
              Icons.help_center_rounded,
              'Centro de Ayuda',
              '/support',
              currentRoute == '/support',
              primaryCyan,
              cardColor,
              textColor),
          const SizedBox(height: 16),
          _buildSectionTitle('CUENTA', textColor),
          _buildMenuItem(context, Icons.person_rounded, 'Mi Perfil', '/profile',
              currentRoute == '/profile', primaryCyan, cardColor, textColor),
        ];

        if (hasMultipleRoles) {
          items.add(_buildMenuItem(
              context,
              Icons.swap_horiz_rounded,
              'Cambiar de Cuenta',
              '/role-selection',
              false,
              primaryCyan,
              cardColor,
              textColor,
              extraData: roles,
              isPrimaryAction: true));
        }
        break;

      case 'TECHNICIAN':
      case 'TECNICO':
        items = [
          _buildSectionTitle('ACCIONES', textColor),
          _buildMenuItem(
              context,
              Icons.home_rounded,
              'Inicio',
              '/technician-dashboard',
              currentRoute == '/technician-dashboard',
              primaryCyan,
              cardColor,
              textColor),
          _buildMenuItem(
              context,
              Icons.nfc_rounded,
              'Escanear Activo',
              '/nfc-scan',
              currentRoute == '/nfc-scan',
              primaryCyan,
              cardColor,
              textColor),
          _buildMenuItem(
              context,
              Icons.map_rounded,
              'Mapa de Clientes',
              '/technician-map',
              currentRoute == '/technician-map',
              primaryCyan,
              cardColor,
              textColor),
          _buildMenuItem(
              context,
              Icons.history_rounded,
              'Historial de Visitas',
              '/technician-history',
              currentRoute == '/technician-history',
              primaryCyan,
              cardColor,
              textColor),
          const SizedBox(height: 16),
          _buildSectionTitle('GESTION', textColor),
          _buildMenuItem(
              context,
              Icons.handyman_rounded,
              'Gestión de Repuestos',
              '/technician-inventory',
              currentRoute == '/technician-inventory',
              primaryCyan,
              cardColor,
              textColor),
          _buildMenuItem(
              context,
              Icons.build_rounded,
              'Tickets',
              '/technician-dashboard',
              false,
              primaryCyan,
              cardColor,
              textColor),
          const SizedBox(height: 16),
          _buildSectionTitle('AYUDA', textColor),
          _buildMenuItem(context, Icons.school_rounded, 'Tutorial',
              '/onboarding', false, primaryCyan, cardColor, textColor),
          _buildMenuItem(
              context,
              Icons.help_center_rounded,
              'Centro de Ayuda',
              '/support',
              currentRoute == '/support',
              primaryCyan,
              cardColor,
              textColor),
          const SizedBox(height: 16),
          _buildSectionTitle('CUENTA', textColor),
          _buildMenuItem(
              context,
              Icons.person_rounded,
              'Mi Perfil',
              '/technician-profile',
              currentRoute == '/technician-profile',
              primaryCyan,
              cardColor,
              textColor),
        ];

        if (hasMultipleRoles) {
          items.add(_buildMenuItem(
              context,
              Icons.swap_horiz_rounded,
              'Cambiar de Cuenta',
              '/role-selection',
              false,
              primaryCyan,
              cardColor,
              textColor,
              extraData: roles,
              isPrimaryAction: true));
        }
        break;

      case 'MINORISTA':
      case 'RETAILER':
        items = [
          _buildSectionTitle('ACCIONES', textColor),
          _buildMenuItem(
              context,
              Icons.home_rounded,
              'Inicio',
              '/retailer-dashboard',
              currentRoute == '/retailer-dashboard',
              primaryCyan,
              cardColor,
              textColor),
          _buildMenuItem(
              context,
              Icons.build_rounded,
              'Mis Maquinas',
              '/my-machines',
              currentRoute == '/my-machines',
              primaryCyan,
              cardColor,
              textColor),
          _buildMenuItem(
              context,
              Icons.receipt_long_rounded,
              'Mis Pedidos',
              '/retailer-orders',
              currentRoute == '/retailer-orders',
              primaryCyan,
              cardColor,
              textColor),
          const SizedBox(height: 16),
          _buildSectionTitle('SOLICITUDES', textColor),
          _buildMenuItem(
              context,
              Icons.storefront_rounded,
              'Solicitar Vendedor',
              '/request-seller',
              currentRoute == '/request-seller',
              primaryCyan,
              cardColor,
              textColor),
          _buildMenuItem(
              context,
              Icons.support_agent_rounded,
              'Solicitar Tecnico',
              '/request-support',
              currentRoute == '/request-support',
              primaryCyan,
              cardColor,
              textColor),
          const SizedBox(height: 16),
          _buildSectionTitle('FINANZAS', textColor),
          _buildMenuItem(
              context,
              Icons.account_balance_wallet_rounded,
              'Estado de Cuenta',
              '/account-statement',
              currentRoute == '/account-statement',
              primaryCyan,
              cardColor,
              textColor),
          const SizedBox(height: 16),
          _buildSectionTitle('AYUDA', textColor),
          _buildMenuItem(context, Icons.school_rounded, 'Tutorial',
              '/onboarding', false, primaryCyan, cardColor, textColor),
          _buildMenuItem(
              context,
              Icons.help_center_rounded,
              'Centro de Ayuda',
              '/support',
              currentRoute == '/support',
              primaryCyan,
              cardColor,
              textColor),
          const SizedBox(height: 16),
          _buildSectionTitle('CUENTA', textColor),
          _buildMenuItem(context, Icons.person_rounded, 'Mi Perfil', '/profile',
              currentRoute == '/profile', primaryCyan, cardColor, textColor),
        ];

        if (hasMultipleRoles) {
          items.add(_buildMenuItem(
              context,
              Icons.swap_horiz_rounded,
              'Cambiar de Cuenta',
              '/role-selection',
              false,
              primaryCyan,
              cardColor,
              textColor,
              extraData: roles,
              isPrimaryAction: true));
        }
        break;

      case 'DRIVER':
      case 'TRANSPORTISTA':
      case 'CARRIER':
        items = [
          _buildSectionTitle('ACCIONES', textColor),
          _buildMenuItem(
              context,
              Icons.home_rounded,
              'Inicio',
              '/carrier-dashboard',
              currentRoute == '/carrier-dashboard',
              primaryCyan,
              cardColor,
              textColor),
          _buildMenuItem(
              context,
              Icons.nfc_rounded,
              'Escanear Activo',
              '/nfc-scan',
              currentRoute == '/nfc-scan',
              primaryCyan,
              cardColor,
              textColor),
          _buildMenuItem(
              context,
              Icons.route_rounded,
              'Mi Ruta',
              '/carrier-route-list',
              currentRoute == '/carrier-route-list',
              primaryCyan,
              cardColor,
              textColor),
          _buildMenuItem(
              context,
              Icons.map_rounded,
              'Mapa de Ruta',
              '/carrier-route-map',
              currentRoute == '/carrier-route-map',
              primaryCyan,
              cardColor,
              textColor),
          _buildMenuItem(
              context,
              Icons.local_shipping_rounded,
              'Mi Camion',
              '/carrier-truck',
              currentRoute == '/carrier-truck',
              primaryCyan,
              cardColor,
              textColor),
          const SizedBox(height: 16),
          _buildSectionTitle('ENTREGAS', textColor),
          _buildMenuItem(
              context,
              Icons.history_rounded,
              'Historial',
              '/carrier-dashboard',
              false,
              primaryCyan,
              cardColor,
              textColor),
          const SizedBox(height: 16),
          _buildSectionTitle('AYUDA', textColor),
          _buildMenuItem(context, Icons.school_rounded, 'Tutorial',
              '/onboarding', false, primaryCyan, cardColor, textColor),
          _buildMenuItem(
              context,
              Icons.help_center_rounded,
              'Centro de Ayuda',
              '/support',
              currentRoute == '/support',
              primaryCyan,
              cardColor,
              textColor),
          const SizedBox(height: 16),
          _buildSectionTitle('CUENTA', textColor),
          _buildMenuItem(
              context,
              Icons.person_rounded,
              'Mi Perfil',
              '/driver-profile',
              currentRoute == '/driver-profile',
              primaryCyan,
              cardColor,
              textColor),
        ];

        if (hasMultipleRoles) {
          items.add(_buildMenuItem(
              context,
              Icons.swap_horiz_rounded,
              'Cambiar de Cuenta',
              '/role-selection',
              false,
              primaryCyan,
              cardColor,
              textColor,
              extraData: roles,
              isPrimaryAction: true));
        }
        break;

      default:
        items = [
          _buildMenuItem(context, Icons.home_rounded, 'Inicio', '/home',
              currentRoute == '/home', primaryCyan, cardColor, textColor),
          _buildMenuItem(context, Icons.person_rounded, 'Mi Perfil', '/profile',
              currentRoute == '/profile', primaryCyan, cardColor, textColor),
        ];
    }

    return Column(children: items);
  }

  Map<String, dynamic> _getRoleInfo(String role) {
    switch (role) {
      case 'VENDOR':
      case 'VENDEDOR':
        return {'icon': Icons.store, 'label': 'VENDEDOR'};
      case 'TECHNICIAN':
      case 'TECNICO':
        return {'icon': Icons.build_circle, 'label': 'TECNICO'};
      case 'MINORISTA':
      case 'RETAILER':
        return {'icon': Icons.storefront, 'label': 'MINORISTA'};
      case 'DRIVER':
      case 'TRANSPORTISTA':
      case 'CARRIER':
        return {'icon': Icons.local_shipping, 'label': 'TRANSPORTISTA'};
      default:
        return {'icon': Icons.person, 'label': 'USUARIO'};
    }
  }

  Widget _buildSectionTitle(String title, Color textColor) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Text(
        title,
        style: TextStyle(
          color: textColor.withOpacity(0.5),
          fontSize: 11,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildMenuItem(
      BuildContext context,
      IconData icon,
      String title,
      String route,
      bool isSelected,
      Color primaryCyan,
      Color cardColor,
      Color textColor,
      {dynamic extraData,
      bool isPrimaryAction = false}) {
    final actionColor = isPrimaryAction ? primaryCyan : textColor;
    final actionBgColor = isPrimaryAction
        ? primaryCyan.withOpacity(0.1)
        : (isSelected ? primaryCyan.withOpacity(0.1) : Colors.transparent);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      decoration: BoxDecoration(
        color: actionBgColor,
        borderRadius: BorderRadius.circular(12),
        border: isPrimaryAction
            ? Border.all(color: primaryCyan.withOpacity(0.3), width: 1)
            : null,
      ),
      child: ListTile(
        onTap: () {
          Navigator.pop(context);
          if (!isSelected) {
            if (route == '/technician-inventory') {
              if (onInventoryTapped != null) {
                onInventoryTapped!();
              } else {
                context.push(route);
              }
            } else if (route == '/retailer-orders') {
              if (onOrdersTapped != null) {
                onOrdersTapped!();
              } else {
                context.push(route);
              }
            } else if (route == '/profile' || route == '/technician-profile') {
              if (onProfileTapped != null) {
                onProfileTapped!();
              } else {
                context.push(route);
              }
            } else if (route == '/home' ||
                route == '/technician-dashboard' ||
                route == '/retailer-dashboard' ||
                route == '/carrier-dashboard') {
              if (onHomeTapped != null) {
                onHomeTapped!();
              } else {
                context.go(route);
              }
            } else if (extraData != null) {
              context.push(route, extra: extraData);
            } else {
              context.push(route);
            }
          }
        },
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: isPrimaryAction
                ? primaryCyan.withOpacity(0.2)
                : (isSelected ? primaryCyan.withOpacity(0.2) : cardColor),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon,
              color: isPrimaryAction
                  ? primaryCyan
                  : (isSelected ? primaryCyan : textColor.withOpacity(0.7)),
              size: 22),
        ),
        title: Text(
          title,
          style: TextStyle(
            color: isPrimaryAction
                ? primaryCyan
                : (isSelected ? primaryCyan : textColor),
            fontWeight: isPrimaryAction || isSelected
                ? FontWeight.bold
                : FontWeight.normal,
            fontSize: 14,
          ),
        ),
        trailing: isSelected
            ? Container(
                width: 8,
                height: 8,
                decoration:
                    BoxDecoration(color: primaryCyan, shape: BoxShape.circle))
            : null,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      ),
    );
  }

  Widget _buildFooter(
      BuildContext context, WidgetRef ref, bool isDark, Color subtitleColor) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
              color: isDark
                  ? Colors.white.withOpacity(0.1)
                  : Colors.grey.shade200),
        ),
      ),
      child: Column(
        children: [
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                clearAuthSession(ref);
                context.go('/login');
              },
              icon: Icon(Icons.logout_rounded, color: Colors.red.shade400),
              label: Text('Cerrar Sesion',
                  style: TextStyle(
                      color: Colors.red.shade400, fontWeight: FontWeight.bold)),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
                side: BorderSide(color: Colors.red.shade400.withOpacity(0.5)),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text('FrioCheck v2.0',
              style: TextStyle(color: subtitleColor, fontSize: 11)),
        ],
      ),
    );
  }
}
