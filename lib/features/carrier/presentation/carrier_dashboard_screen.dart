import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:FrioCheck/features/shared/presentation/shared_credential_screen.dart';
import 'carrier_truck_screen.dart';
import 'carrier_route_screen.dart';
import 'package:FrioCheck/features/shared/presentation/app_drawer.dart';
import 'package:FrioCheck/features/shared/presentation/widgets/app_user_avatar.dart';
import 'package:FrioCheck/features/shared/presentation/widgets/app_dashboard_widgets.dart';
import '../../auth/providers/auth_provider.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:FrioCheck/features/shared/presentation/shared_credential_screen.dart';
import 'carrier_truck_screen.dart';
import 'carrier_route_screen.dart';
import 'package:FrioCheck/features/shared/presentation/widgets/frio_check_dashboard_wrapper.dart';
import 'package:FrioCheck/features/shared/presentation/widgets/app_dashboard_widgets.dart';
import '../../auth/providers/auth_provider.dart';

class DriverDashboardScreen extends StatelessWidget {
  const DriverDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return FrioCheckDashboardWrapper(
      appBarTitle: 'FrioCheck Logística',
      currentRoute: '/carrier-dashboard',
      tabs: [
        DashboardTab(
          label: 'Inicio',
          icon: Icons.home_outlined,
          activeIcon: Icons.home,
          body: _DriverHomeBody(),
        ),
        DashboardTab(
          label: 'Camión',
          icon: Icons.local_shipping_outlined,
          activeIcon: Icons.local_shipping,
          body: const CarrierTruckScreen(),
        ),
        DashboardTab(
          label: 'Credencial',
          icon: Icons.badge_outlined,
          activeIcon: Icons.badge,
          body: const SharedCredentialScreen(isEmbedded: true),
        ),
      ],
    );
  }
}

// Nota: _DriverHomeBody se simplifica ya que el wrapper maneja el estado de las pestañas
class _DriverHomeBody extends ConsumerWidget {
  const _DriverHomeBody();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final userName = ref.watch(userNameProvider) ?? 'Usuario';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppSectionHeader(
            title: 'Hola, $userName',
            subtitle: 'Nueva jornada logística hoy.',
          ),
          const SizedBox(height: 32),

          AppMainBanner(
            title: 'Escanear Activo / Pedido',
            subtitle: 'Valida carga o realiza entrega vía NFC',
            icon: Icons.nfc,
            onTap: () => context.push('/nfc-scan', extra: {'role': 'DRIVER', 'isEndingVisit': false}),
          ),

          const SizedBox(height: 32),

          const AppSectionLabel(label: 'NAVEGACIÓN Y RUTA'),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: AppQuickAction(
                  label: 'Mapa Cliente',
                  icon: Icons.map_outlined,
                  onTap: () => context.push('/carrier-route-map'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AppQuickAction(
                  label: 'Ruta del Día',
                  icon: Icons.route_outlined,
                  onTap: () => context.push('/carrier-route-list'),
                ),
              ),
            ],
          ),

          const SizedBox(height: 32),

          const AppSectionLabel(label: 'INDICADORES DE TURNO'),
          const SizedBox(height: 16),
          Row(
            children: [
              _buildMiniStat(context, 'Kilómetros', '42.5 km', Icons.speed),
              const SizedBox(width: 12),
              _buildMiniStat(context, 'Entregas', '1/5', Icons.inventory_2),
            ],
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildMiniStat(BuildContext context, String label, String value, IconData icon) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cyanColor = isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8);
    final cardColor = isDark ? const Color(0xFF131B2A) : Colors.white;

    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade200),
        ),
        child: Column(
          children: [
            Icon(icon, color: cyanColor, size: 20),
            const SizedBox(height: 8),
            Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            Text(label, style: TextStyle(color: Colors.grey.shade500, fontSize: 10)),
          ],
        ),
      ),
    );
  }
}

class AppSectionLabel extends StatelessWidget {
  final String label;
  const AppSectionLabel({super.key, required this.label});

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: TextStyle(
        color: Theme.of(context).brightness == Brightness.dark ? Colors.grey.shade400 : Colors.grey.shade600,
        fontSize: 11,
        fontWeight: FontWeight.bold,
        letterSpacing: 1.2,
      ),
    );
  }
}
