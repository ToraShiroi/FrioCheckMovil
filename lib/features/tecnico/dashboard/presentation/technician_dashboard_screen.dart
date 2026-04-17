import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'technician_visit_provider.dart';
import 'technician_inventory_screen.dart';
import 'package:FrioCheck/features/shared/domain/route_stop_model.dart';
import 'package:FrioCheck/features/shared/presentation/shared_credential_screen.dart';
import 'package:FrioCheck/features/shared/presentation/widgets/frio_check_dashboard_wrapper.dart';
import 'package:FrioCheck/features/shared/presentation/widgets/app_dashboard_widgets.dart';
import '../../../auth/providers/auth_provider.dart';

class TechnicianDashboardScreen extends StatelessWidget {
  const TechnicianDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return FrioCheckDashboardWrapper(
      appBarTitle: 'FrioCheck Técnico',
      currentRoute: '/technician-dashboard',
      inventoryTabIndex: 1,
      tabs: [
        DashboardTab(
          label: 'Inicio',
          icon: Icons.home_outlined,
          activeIcon: Icons.home,
          body: const _TechnicianHomeBody(),
        ),
        DashboardTab(
          label: 'Repuestos',
          icon: Icons.handyman_outlined,
          activeIcon: Icons.handyman,
          body: const TechnicianInventoryScreen(),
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

class _TechnicianHomeBody extends ConsumerWidget {
  const _TechnicianHomeBody();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final userName = ref.watch(userNameProvider) ?? 'Usuario';
    final combinedAsync = ref.watch(combinedTechnicianDataProvider);

    return combinedAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, stack) => Center(child: Text('Error: $err')),
      data: (allData) {
        final totalVisits = allData.length;
        // Priorizar tickets pendientes para el "Siguiente Trabajo"
        final tickets = allData.where((item) => item.type == RouteStopType.repair || item.type == RouteStopType.maintenance).toList();
        final nextJob = tickets.isNotEmpty ? tickets.first : (allData.isNotEmpty ? allData.first : null);

        return SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppSectionHeader(
                title: 'Hola, $userName',
                subtitle: 'Resumen de Actividad', // Igual al vendedor
              ),
              const SizedBox(height: 32),

              AppMainBanner(
                title: 'Check-in / Escanear Local',
                subtitle: 'Inicia tu visita técnica escaneando el tag del local',
                icon: Icons.nfc,
                onTap: () {
                  context.push('/nfc-scan', extra: {
                    'isEndingVisit': false,
                    'role': 'technician',
                  });
                },
              ),
              
              const SizedBox(height: 32),

              const AppSectionLabel(label: 'ACCIONES RÁPIDAS'), // Igual al vendedor
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: AppQuickAction(
                      label: 'Reemplazo NFC',
                      icon: Icons.settings_input_antenna_rounded,
                      onTap: () => context.push('/nfc-writer'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppQuickAction(
                      label: 'Mapa', // Simplificado igual al vendedor
                      icon: Icons.map,
                      onTap: () => context.push('/technician-map'),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 32),

              const AppSectionLabel(label: 'RUTA DEL DÍA'), // Igual al vendedor
              const SizedBox(height: 12),
              _buildJobCard(context, isDark, nextJob, totalVisits),
              
              const SizedBox(height: 40),
            ],
          ),
        );
      },
    );
  }

  Widget _buildJobCard(BuildContext context, bool isDark, RouteStop? job, int total) {
    final cyanColor = isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8);
    final cardColor = isDark ? const Color(0xFF131B2A) : Colors.white;

    if (job == null) {
      return InkWell(
        onTap: () => context.push('/technician-route'),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(20), // Ajustado a 20 como vendedor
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
                  Text('0 pendientes', style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
                ],
              ),
              const SizedBox(height: 16),
              const Text('No hay rutas hoy', style: TextStyle(color: Colors.grey)),
            ],
          ),
        ),
      );
    }

    final String name = job.name;
    final String distance = job.rawData?['distance'] ?? '---';

    return InkWell(
      onTap: () => context.push('/technician-route'),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(20), // Ajustado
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
                    const Text('Próxima Parada', style: TextStyle(fontWeight: FontWeight.bold)), // Igual al vendedor
                  ],
                ),
                Text('$total pendientes', style: TextStyle(fontSize: 12, color: Colors.grey.shade500)), // Igual al vendedor
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: cyanColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(job.type == RouteStopType.visit ? Icons.storefront : Icons.build_outlined, color: cyanColor, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: const TextStyle(fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
                      Text('Visita pendiente • A $distance', style: TextStyle(fontSize: 12, color: Colors.grey.shade500)), // Estilo vendedor + distancia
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
