import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/presentation/app_drawer.dart';
import '../../../shared/presentation/seller_bottom_nav.dart';
import '../../../shared/presentation/widgets/app_user_avatar.dart';
import '../../../shared/presentation/widgets/app_dashboard_widgets.dart';
import '../../../auth/providers/auth_provider.dart';
import '../../../../services/api_service.dart';

class SellerDashboardScreen extends StatefulWidget {
  const SellerDashboardScreen({super.key});

  @override
  State<SellerDashboardScreen> createState() => _SellerDashboardScreenState();
}

class _SellerDashboardScreenState extends State<SellerDashboardScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, dynamic result) async {
        if (didPop) return;

        if (_selectedIndex != 0) {
          setState(() => _selectedIndex = 0);
          return;
        }

        final bool shouldPop = await showDialog<bool>(
              context: context,
              builder: (context) {
                return AlertDialog(
                  backgroundColor:
                      isDark ? const Color(0xFF131B2A) : Colors.white,
                  title: Text('Salir de FrioCheck',
                      style: TextStyle(
                          color:
                              isDark ? Colors.white : const Color(0xFF1E232C),
                          fontWeight: FontWeight.bold)),
                  content: Text(
                      '¿Estás seguro que deseas cerrar la aplicación?',
                      style: TextStyle(
                          color: isDark
                              ? Colors.grey.shade400
                              : Colors.grey.shade700)),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      child: const Text('Cancelar',
                          style: TextStyle(color: Colors.grey)),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(true),
                      child: Text('Salir',
                          style: TextStyle(
                              color: isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8),
                              fontWeight: FontWeight.bold)),
                    ),
                  ],
                );
              },
            ) ??
            false;

        if (shouldPop) {
          SystemNavigator.pop();
        }
      },
      child: Scaffold(
        drawer: const AppDrawer(currentRoute: '/home'),
        appBar: AppBar(
          automaticallyImplyLeading: false,
          leading: Builder(
            builder: (context) => IconButton(
              icon: const Icon(Icons.menu_rounded),
              onPressed: () => Scaffold.of(context).openDrawer(),
            ),
          ),
          title: const Text('FrioCheck Vendedor'),
          actions: [
            const AppUserAvatar(),
            const SizedBox(width: 16),
          ],
        ),
        body: IndexedStack(
          index: _selectedIndex,
          children: const [
            _SellerDashboardBody(),
            Center(child: Text('Cargando Credencial...')),
          ],
        ),
        bottomNavigationBar: SellerBottomNav(
          currentScreen: _selectedIndex == 0 ? 'home' : 'credential',
        ),
      ),
    );
  }
}

class _SellerDashboardBody extends ConsumerWidget {
  const _SellerDashboardBody();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final userName = ref.watch(userNameProvider) ?? 'Vendedor';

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
          
          FutureBuilder<List<Map<String, dynamic>>>(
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

  Widget _buildRouteCard(BuildContext context, bool isDark, List<Map<String, dynamic>> locales) {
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
                        Text(locales.first['name'] ?? 'Local', style: const TextStyle(fontWeight: FontWeight.bold)),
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
