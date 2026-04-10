import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'technician_map_screen.dart';
import 'technician_inventory_screen.dart';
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

    // VISTAS DEL MENÚ INFERIOR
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
        onHomeTapped: () {
          setState(() {
            _selectedIndex = 0;
          });
        },
        onInventoryTapped: () {
          setState(() {
            _selectedIndex = 1;
          });
        },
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
          AppUserAvatar(),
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

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppSectionHeader(
            title: 'Hola, $userName',
            subtitle: 'Tienes 3 visitas programadas para hoy.',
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

          const AppSectionLabel(label: 'ACCIONES TÉCNICAS'),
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
                  label: 'Mapa Clientes',
                  icon: Icons.map_outlined,
                  onTap: () => context.push('/technician-map'),
                ),
              ),
            ],
          ),

          const SizedBox(height: 32),

          const AppSectionLabel(label: 'SIGUIENTE TRABAJO'),
          const SizedBox(height: 12),
          _buildJobCard(context, isDark),
          
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildJobCard(BuildContext context, bool isDark) {
    final cyanColor = isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8);
    final cardColor = isDark ? const Color(0xFF131B2A) : Colors.white;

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
                    const Text('Rutas del Día', style: TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
                Text('3 clientes', style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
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
                  child: Icon(Icons.storefront, color: cyanColor, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Mini Market Los Pinos', style: TextStyle(fontWeight: FontWeight.bold)),
                      Text('10:30 AM • A 2.5 km', style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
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
