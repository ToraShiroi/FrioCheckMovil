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

// Esta es la cabecera visual de la sección de Técnico.
// Usamos un wrapper personalizado para mantener la consistencia en el diseño de los dashboards.
class TechnicianDashboardScreen extends StatelessWidget {
  const TechnicianDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return FrioCheckDashboardWrapper(
      appBarTitle: 'FrioCheck Técnico',
      currentRoute: '/technician-dashboard',
      inventoryTabIndex: 1,
      // Aquí definimos las pestañas principales del técnico: Home, Inventario y Credencial.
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

// El cuerpo principal del dashboard. Aquí es donde ocurre la magia de los datos.
class _TechnicianHomeBody extends ConsumerWidget {
  const _TechnicianHomeBody();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Detectamos si estamos en modo oscuro para ajustar colores sobre la marcha.
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    // Obtenemos el nombre del usuario y los datos combinados (visitas, reparaciones, etc.)
    final userName = ref.watch(userNameProvider) ?? 'Usuario';
    final combinedAsync = ref.watch(combinedTechnicianDataProvider);

    return combinedAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, stack) => Center(child: Text('Error: $err')),
      data: (allData) {
        final totalVisits = allData.length;
        
        // Lógica de negocio: Priorizar tickets de reparación o mantenimiento para mostrar
        // al técnico qué es lo próximo que tiene que hacer.
        final tickets = allData.where((item) => item.type == RouteStopType.repair || item.type == RouteStopType.maintenance).toList();
        final nextJob = tickets.isNotEmpty ? tickets.first : (allData.isNotEmpty ? allData.first : null);

        return SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Saludo inicial y resumen, con un estilo limpio y moderno.
              AppSectionHeader(
                title: 'Hola, $userName',
                subtitle: 'Resumen de Actividad', 
              ),
              const SizedBox(height: 32),

              // Botón principal de Check-in. Es la acción más importante: Escanear el local.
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

              const AppSectionLabel(label: 'ACCIONES RÁPIDAS'), 
              const SizedBox(height: 12),
              Row(
                children: [
                  // Acceso rápido para grabar nuevos tags NFC si el local no tiene o falló.
                  Expanded(
                    child: AppQuickAction(
                      label: 'Reemplazo NFC',
                      icon: Icons.settings_input_antenna_rounded,
                      onTap: () => context.push('/nfc-writer'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Mapa para ver la ubicación de las paradas del día.
                  Expanded(
                    child: AppQuickAction(
                      label: 'Mapa', 
                      icon: Icons.map,
                      onTap: () => context.push('/technician-map'),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 32),

              const AppSectionLabel(label: 'RUTA DEL DÍA'), 
              const SizedBox(height: 12),
              // Aquí mostramos la tarjeta del "Próximo Trabajo" o el estado de la ruta.
              _buildJobCard(context, isDark, nextJob, totalVisits),
              
              const SizedBox(height: 40),
            ],
          ),
        );
      },
    );
  }

  // Widget auxiliar para construir la tarjeta de trabajo.
  // Es responsive al tema (Claro/Oscuro).
  Widget _buildJobCard(BuildContext context, bool isDark, RouteStop? job, int total) {
    // Definimos los colores estéticos basados en el diseño premium de FrioCheck.
    final cyanColor = isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8);
    final cardColor = isDark ? const Color(0xFF131B2A) : Colors.white;

    // Si no hay nada pendiente, mostramos un estado vacío elegante.
    if (job == null) {
      return InkWell(
        onTap: () => context.push('/technician-route'),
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

    // Si hay un trabajo, extraemos la info y la presentamos con iconos dinámicos.
    final String name = job.name;
    final String distance = job.rawData?['distance'] ?? '---';

    return InkWell(
      onTap: () => context.push('/technician-route'),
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
                Text('$total pendientes', style: TextStyle(fontSize: 12, color: Colors.grey.shade500)), 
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
                  // Icono dinámico según si es visita o reparación.
                  child: Icon(job.type == RouteStopType.visit ? Icons.storefront : Icons.build_outlined, color: cyanColor, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: const TextStyle(fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
                      Text('Visita pendiente • A $distance', style: TextStyle(fontSize: 12, color: Colors.grey.shade500)), 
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

// Un pequeño widget de etiqueta para las secciones, manteniendo el espaciado y tipografía.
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
