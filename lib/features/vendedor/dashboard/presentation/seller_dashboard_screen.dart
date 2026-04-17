import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:FrioCheck/features/shared/presentation/widgets/frio_check_dashboard_wrapper.dart';
import 'package:FrioCheck/features/shared/presentation/shared_credential_screen.dart';
import 'package:FrioCheck/features/shared/presentation/widgets/app_dashboard_widgets.dart';
import '../../../auth/providers/auth_provider.dart';
import '../../../../services/api_service.dart';
import 'package:FrioCheck/features/shared/domain/route_stop_model.dart';

class SellerDashboardScreen extends StatelessWidget {
  const SellerDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return FrioCheckDashboardWrapper(
      appBarTitle: 'FrioCheck Vendedor',
      currentRoute: '/home',
      tabs: [
        DashboardTab(
          label: 'Inicio',
          icon: Icons.home_outlined,
          activeIcon: Icons.home,
          body: const _SellerDashboardBody(),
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

class _SellerDashboardBody extends ConsumerWidget {
  const _SellerDashboardBody();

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
            subtitle: 'Resumen de Actividad',
          ),
          const SizedBox(height: 32),

          AppMainBanner(
            title: 'INICIAR VISITA',
            subtitle: 'Escanea el activo del cliente para comenzar',
            icon: Icons.nfc,
            onTap: () {
              context.push('/nfc-scan', extra: {
                'isEndingVisit': false,
                'role': 'vendor',
              });
            },
          ),

          const SizedBox(height: 32),

          const AppSectionLabel(label: 'ACCIONES RÁPIDAS'),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: AppQuickAction(
                  label: 'Métricas',
                  icon: Icons.bar_chart,
                  onTap: () => context.push('/metrics'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AppQuickAction(
                  label: 'Mapa',
                  icon: Icons.map,
                  onTap: () => context.push('/customer-map'),
                ),
              ),
            ],
          ),

          const SizedBox(height: 32),

          const AppSectionLabel(label: 'RUTA DEL DÍA'),
          const SizedBox(height: 12),
          
          FutureBuilder<List<RouteStop>>(
            future: ApiService().obtenerMinoristasMapa(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return _buildLoadingRoute(isDark);
              }

              final locales = snapshot.data ?? [];
              return _buildRouteCard(context, isDark, locales);
            },
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildLoadingRoute(bool isDark) {
    return Container(
      height: 120,
      width: double.infinity,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF131B2A) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade200),
      ),
      child: Center(
        child: CircularProgressIndicator(
          color: isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8),
        ),
      ),
    );
  }

  Widget _buildRouteCard(BuildContext context, bool isDark, List<RouteStop> locales) {
    final cyanColor = isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8);
    final cardColor = isDark ? const Color(0xFF131B2A) : Colors.white;

    return InkWell(
      onTap: () => context.push('/daily-route'),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade200),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.circle, color: cyanColor, size: 8),
                    const SizedBox(width: 8),
                    const Text('Próxima Parada', style: TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
                Text('${locales.length} pendientes', style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
              ],
            ),
            const SizedBox(height: 16),
            if (locales.isEmpty)
              const Text('No hay rutas hoy', style: TextStyle(color: Colors.grey))
            else
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: cyanColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(Icons.storefront, color: cyanColor, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(locales.first.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                        Text('Visita pendiente', style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
                      ],
                    ),
                  ),
                  const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
                ],
              ),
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
