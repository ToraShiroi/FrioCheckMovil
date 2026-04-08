import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'credential_widget.dart';
import '../../shared/presentation/app_drawer.dart';
import '../../shared/presentation/seller_bottom_nav.dart';
import '../../auth/providers/auth_provider.dart';
import '../../../services/api_service.dart';

// Función para obtener iniciales del nombre
String _getInitials(String? name) {
  if (name == null || name.isEmpty) return 'U';
  final parts = name.trim().split(' ');
  if (parts.length >= 2) {
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }
  return parts[0][0].toUpperCase();
}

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

    final List<Widget> pages = [
      const _SellerDashboardBody(),
      const CredentialWidget(),
    ];

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, dynamic result) async {
        if (didPop) return;

        // Si no está en Inicio, vuelve a Inicio antes de preguntar salir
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
                      child: const Text('Salir',
                          style: TextStyle(
                              color: const Color(0xFF00E5FF),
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
        backgroundColor:
            isDark ? const Color(0xFF09101C) : const Color(0xFFF8F9FA),
        drawer: const AppDrawer(currentRoute: '/home'),
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          automaticallyImplyLeading: false,
          leading: Builder(
            builder: (context) => IconButton(
              icon: Icon(Icons.menu_rounded,
                  color: isDark
                      ? const Color(0xFF00E5FF)
                      : const Color(0xFF00B4D8)),
              onPressed: () => Scaffold.of(context).openDrawer(),
            ),
          ),
          title: Text('FrioCheck Vendedor',
              style: TextStyle(
                  color: isDark
                      ? const Color(0xFF00E5FF)
                      : const Color(0xFF00B4D8),
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.0)),
          actions: [
            Consumer(
              builder: (context, ref, child) {
                final userName = ref.watch(userNameProvider);
                final initials = _getInitials(userName);
                return GestureDetector(
                  onTap: () => context.push('/profile'),
                  child: Container(
                    margin: const EdgeInsets.only(right: 16, left: 8),
                    child: CircleAvatar(
                      radius: 16,
                      backgroundColor: const Color(0xFF00E5FF),
                      child: Text(initials,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold)),
                    ),
                  ),
                );
              },
            )
          ],
        ),
        body: IndexedStack(
          index: _selectedIndex,
          children: pages,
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
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final userName = ref.watch(userNameProvider) ?? 'Vendedor';

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Hola, $userName',
                style: TextStyle(
                    color: isDark ? Colors.white : const Color(0xFF1E232C),
                    fontSize: 24,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text('Resumen de Actividad',
                style: TextStyle(
                    color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                    fontSize: 14)),
            const SizedBox(height: 20),

            // BOTON PRINCIPAL: ESCANEAR NFC - MAS GRANDE Y PROMINENTE
            GestureDetector(
              onTap: () => context.push('/nfc-scan'),
              child: Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(vertical: 28, horizontal: 24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isDark
                        ? [const Color(0xFF00E5FF), const Color(0xFF00B4D8)]
                        : [const Color(0xFF00B4D8), const Color(0xFF00ACC1)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: (isDark
                              ? const Color(0xFF00E5FF)
                              : const Color(0xFF00B4D8))
                          .withOpacity(0.4),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child:
                          const Icon(Icons.nfc, color: Colors.white, size: 40),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'INICIAR VISITA',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.5,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Escanea el activo del cliente',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.9),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.arrow_forward,
                          color: Colors.white, size: 28),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // ACCIONES RÁPIDAS - SIMPLIFICADO
            Text('ACCIONES RÁPIDAS',
                style: TextStyle(
                    color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2)),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                    child: _buildQuickAction(Icons.bar_chart, 'Métricas',
                        isDark, () => context.push('/metrics'))),
                const SizedBox(width: 12),
                Expanded(
                    child: _buildQuickAction(Icons.map, 'Mapa', isDark,
                        () => context.push('/customer-map'))),
              ],
            ),

            const SizedBox(height: 24),

            // --- SECCIÓN: RUTA DEL DÍA (ACTUALIZADO CON DATOS VIVOS) ---
            FutureBuilder<List<Map<String, dynamic>>>(
              future: ApiService().obtenerMinoristasMapa(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Container(
                    height: 120,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF131B2A) : const Color(0xFF1A2232),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Center(
                      child: CircularProgressIndicator(
                        color: isDark ? const Color(0xFF00E5FF) : Colors.white,
                      ),
                    ),
                  );
                }

                final locales = snapshot.data ?? [];
                
                // Mientras falte la tabla de ruta, todos son pendientes
                final int pendientes = locales.length;

                return InkWell(
                  onTap: () => context.push('/daily-route'),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF131B2A) : const Color(0xFF1A2232),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.circle,
                                    color: isDark ? const Color(0xFF00E5FF) : Colors.white,
                                    size: 8),
                                const SizedBox(width: 8),
                                const Text('Ruta del Día',
                                    style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16)),
                              ],
                            ),
                            Text('$pendientes pendientes',
                                style: TextStyle(color: Colors.grey.shade400, fontSize: 12)),
                          ],
                        ),
                        const SizedBox(height: 16),

                        if (locales.isEmpty)
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: isDark ? const Color(0xFF1E2A38) : Colors.white.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.white.withOpacity(0.05)),
                            ),
                            child: Center(
                              child: Text('No hay rutas asignadas para hoy',
                                  style: TextStyle(color: Colors.grey.shade400, fontSize: 13)),
                            ),
                          )
                        else
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: isDark ? const Color(0xFF1E2A38) : Colors.white.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.white.withOpacity(0.05)),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF00E5FF).withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(Icons.storefront,
                                      color: Color(0xFF00E5FF), size: 20),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(locales.first['name'] ?? 'Local Desconocido',
                                          style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14)),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          const Icon(Icons.access_time,
                                              color: Color(0xFF00E5FF), size: 12),
                                          const SizedBox(width: 4),
                                          Text('Sin horario',
                                              style: TextStyle(
                                                  color: Colors.grey.shade300,
                                                  fontSize: 11)),
                                          const SizedBox(width: 8),
                                          Text('• Próxima Visita',
                                              style: TextStyle(
                                                  color: Colors.grey.shade500,
                                                  fontSize: 11)),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(Icons.arrow_forward_ios,
                                    color: Colors.white54, size: 14),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
            // --- FIN SECCIÓN RUTA DEL DÍA ---

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickAction(
      IconData icon, String label, bool isDark, VoidCallback onTap) {
    final primaryCyan =
        isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF131B2A) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color:
                isDark ? Colors.white.withOpacity(0.1) : Colors.grey.shade200,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: primaryCyan.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: primaryCyan, size: 28),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                color: isDark ? Colors.white : const Color(0xFF1E232C),
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricCard(String title, String value, String subtitle,
      bool isArrowUp, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF131B2A) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: isDark
            ? Border.all(color: Colors.white.withOpacity(0.05))
            : Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5)),
          const SizedBox(height: 8),
          Text(value,
              style: TextStyle(
                  color: isDark
                      ? const Color(0xFF00E5FF)
                      : const Color(0xFF00E5FF),
                  fontSize: 24,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(isArrowUp ? Icons.trending_up : Icons.check_circle_outline,
                  color: const Color(0xFF10B981), size: 14),
              const SizedBox(width: 4),
              Text(subtitle,
                  style: const TextStyle(
                      color: Color(0xFF10B981),
                      fontSize: 10,
                      fontWeight: FontWeight.bold)),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildActionCard(
      String title, String subtitle, IconData icon, bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF131B2A) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: isDark
            ? Border.all(color: Colors.white.withOpacity(0.05))
            : Border.all(color: Colors.grey.shade200),
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: isDark
                ? const Color(0xFF00E5FF).withOpacity(0.1)
                : const Color(0xFF00E5FF).withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon,
              color:
                  isDark ? const Color(0xFF00E5FF) : const Color(0xFF00E5FF)),
        ),
        title: Text(title,
            style: TextStyle(
                color: isDark ? Colors.white : const Color(0xFF1E232C),
                fontWeight: FontWeight.bold,
                fontSize: 15)),
        subtitle: Text(subtitle,
            style: const TextStyle(color: Colors.grey, fontSize: 12)),
        trailing: Icon(Icons.arrow_forward_ios,
            size: 14, color: isDark ? Colors.grey : Colors.grey.shade400),
      ),
    );
  }
}
