import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'retailer_profile_screen.dart';
import 'retailer_orders_screen.dart';
import 'package:FrioCheck/features/shared/presentation/app_drawer.dart';
import 'package:FrioCheck/features/shared/presentation/widgets/app_user_avatar.dart';
import 'package:FrioCheck/features/shared/presentation/widgets/app_dashboard_widgets.dart';
import '../../../auth/providers/auth_provider.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'retailer_profile_screen.dart';
import 'retailer_orders_screen.dart';
import 'package:FrioCheck/features/shared/presentation/widgets/frio_check_dashboard_wrapper.dart';
import 'package:FrioCheck/features/shared/presentation/widgets/app_dashboard_widgets.dart';
import '../../../auth/providers/auth_provider.dart';

class RetailerDashboardScreen extends StatelessWidget {
  const RetailerDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return FrioCheckDashboardWrapper(
      appBarTitle: 'FrioCheck Minorista',
      currentRoute: '/retailer-dashboard',
      ordersTabIndex: 1,
      tabs: [
        DashboardTab(
          label: 'Inicio',
          icon: Icons.home_filled,
          body: const _RetailerDashboardBody(),
        ),
        DashboardTab(
          label: 'Mi Perfil',
          icon: Icons.person,
          body: const RetailerProfileScreen(),
        ),
      ],
    );
  }
}

class _RetailerDashboardBody extends ConsumerWidget {
  const _RetailerDashboardBody();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final userName = ref.watch(userNameProvider) ?? 'Minorista';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppSectionHeader(
            title: 'Hola, $userName',
            subtitle: 'Gestiona tu negocio FrioCheck.',
          ),
          const SizedBox(height: 32),

          AppMainBanner(
            title: 'LLEGADA DE PEDIDO',
            subtitle: 'Mañana, 10:30 AM - Orden #ORD-7721',
            icon: Icons.local_shipping_outlined,
            onTap: () => context.push('/retailer-orders'),
          ),

          const SizedBox(height: 32),

          const AppSectionLabel(label: 'SOLICITUDES RÁPIDAS'),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: AppQuickAction(
                  label: 'Solicitar Vendedor',
                  icon: Icons.person_add_alt_1_outlined,
                  onTap: () => context.push('/request-seller'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AppQuickAction(
                  label: 'Soporte Técnico',
                  icon: Icons.build_circle_outlined,
                  onTap: () => context.push('/request-support'),
                ),
              ),
            ],
          ),
          Row(
            children: [
              Expanded(
                child: AppQuickAction(
                  label: 'Mis Pedidos',
                  icon: Icons.receipt_long_outlined,
                  onTap: () => context.push('/retailer-orders'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AppQuickAction(
                  label: 'Verificar Credencial',
                  icon: Icons.qr_code_scanner,
                  onTap: () => context.push('/minorista/scan-credential'),
                ),
              ),
            ],
          ),

          const SizedBox(height: 32),

          const AppSectionLabel(label: 'GESTIÓN DE NEGOCIO'),
          const SizedBox(height: 12),
          
          _buildBusinessCard(
            context,
            isDark,
            'Estado de Cuenta',
            'Factura pendiente \$45.000',
            Icons.account_balance_wallet_outlined,
            Colors.red.shade400,
            '/account-statement',
          ),
          const SizedBox(height: 12),
          _buildBusinessCard(
            context,
            isDark,
            'Mis Máquinas',
            '2 equipos instalados',
            Icons.kitchen_outlined,
            isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8),
            '/my-machines',
          ),
          const SizedBox(height: 12),
          _buildBusinessCard(
            context,
            isDark,
            'Último Pedido',
            'Entregado el 24 Octubre',
            Icons.history,
            const Color(0xFF10B981),
            '/order-detail/ORD-7650',
          ),

          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildBusinessCard(BuildContext context, bool isDark, String title, String subtitle, IconData icon, Color iconColor, String route) {
    final cardColor = isDark ? const Color(0xFF131B2A) : Colors.white;

    return InkWell(
      onTap: () => context.push(route),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade200),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  Text(subtitle, style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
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
