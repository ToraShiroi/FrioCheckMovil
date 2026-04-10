import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'technician_map_screen.dart';
import 'technician_inventory_screen.dart';
import 'technician_visit_provider.dart';
import '../../../shared/presentation/shared_credential_screen.dart';
import '../../../shared/presentation/app_drawer.dart';
import '../../../shared/presentation/widgets/app_user_avatar.dart';
import '../../../shared/presentation/widgets/app_dashboard_widgets.dart';
import '../../../auth/providers/auth_provider.dart';

class TechnicianDashboardScreen extends ConsumerStatefulWidget {
  const TechnicianDashboardScreen({super.key});

  @override
  ConsumerState<TechnicianDashboardScreen> createState() =>
      _TechnicianDashboardScreenState();
}

class _TechnicianDashboardScreenState extends ConsumerState<TechnicianDashboardScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cyanColor = isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8);

    final List<Widget> pages = [
      const _TechnicianHomeBody(),
      const TechnicianInventoryScreen(),
      const SharedCredentialScreen(isEmbedded: true),
    ];

    return Scaffold(
      drawer: AppDrawer(
        currentRoute: _selectedIndex == 0 
            ? '/technician-dashboard' 
            : (_selectedIndex == 1 ? '/technician-inventory' : ''),
        onHomeTapped: () => setState(() => _selectedIndex = 0),
        onInventoryTapped: () => setState(() => _selectedIndex = 1),
      ),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu_rounded),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        title: const Text('FrioCheck Técnico'),
        actions: [
          const AppUserAvatar(),
          const SizedBox(width: 16),
        ],
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        selectedItemColor: cyanColor,
        selectedFontSize: 10,
        unselectedFontSize: 10,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'INICIO',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.handyman_outlined),
            activeIcon: Icon(Icons.handyman),
            label: 'REPUESTOS',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.badge_outlined),
            activeIcon: Icon(Icons.badge),
            label: 'CREDENCIAL',
          ),
        ],
      ),
    );
  }
}

class _TechnicianHomeBody extends ConsumerWidget {
  const _TechnicianHomeBody();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final userName = ref.watch(userNameProvider) ?? 'Técnico';
    final combinedAsync = ref.watch(combinedTechnicianDataProvider);

    return combinedAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, stack) => Center(child: Text('Error: $err')),
      data: (allData) {
        final totalVisits = allData.length;
        // Priorizar tickets pendientes para el "Siguiente Trabajo"
        final tickets = allData.where((item) => item['type'] == 'ticket').toList();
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

  Widget _buildJobCard(BuildContext context, bool isDark, Map<String, dynamic>? job, int total) {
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

    final String name = job['name'] ?? 'Local';
    final String distance = job['distance'] ?? '---';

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
                  child: Icon(job['type'] == 'sector' ? Icons.storefront : Icons.build_outlined, color: cyanColor, size: 20),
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
