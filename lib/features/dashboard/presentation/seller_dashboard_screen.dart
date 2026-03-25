import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/services.dart';
import 'credential_widget.dart';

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
      const Center(child: Text('Pantalla de Rutas')),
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
                  backgroundColor: isDark ? const Color(0xFF131B2A) : Colors.white,
                  title: Text('Salir de FrioCheck',
                      style: TextStyle(
                          color: isDark ? Colors.white : const Color(0xFF1E232C),
                          fontWeight: FontWeight.bold)),
                  content: Text('¿Estás seguro que deseas cerrar la aplicación?',
                      style: TextStyle(color: isDark ? Colors.grey.shade400 : Colors.grey.shade700)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      child: const Text('Cancelar', style: TextStyle(color: Colors.grey)),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(true),
                      child: const Text('Salir',
                          style: TextStyle(color: const Color(0xFFE85D04), fontWeight: FontWeight.bold)),
                    ),
                  ],
                );
              },
            ) ?? false;

        if (shouldPop) {
          SystemNavigator.pop(); 
        }
      },
      child: Scaffold(
        backgroundColor: isDark ? const Color(0xFF09101C) : const Color(0xFFF8F9FA),
        body: IndexedStack(
          index: _selectedIndex,
          children: pages,
        ),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: (index) => setState(() => _selectedIndex = index),
          backgroundColor: isDark ? const Color(0xFF09101C) : Colors.white,
          selectedItemColor: const Color(0xFFE85D04),
          unselectedItemColor: Colors.grey,
          type: BottomNavigationBarType.fixed,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: 'Inicio'),
            BottomNavigationBarItem(icon: Icon(Icons.map_outlined), label: 'Rutas'),
            BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Credencial'),
          ],
        ),
      ),
    );
  }
}

class _SellerDashboardBody extends StatelessWidget {
  const _SellerDashboardBody();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          automaticallyImplyLeading: false,
          title: Text('Panel de Vendedor',
              style: TextStyle(color: colorScheme.onSurface, fontSize: 18, fontWeight: FontWeight.bold)),
          actions: [
            IconButton(
              icon: Icon(Icons.notifications_none, color: isDark ? Colors.grey : const Color(0xFF1E232C)),
              onPressed: () {},
            ),
            GestureDetector(
              onTap: () => context.push('/profile'),
              child: Container(
                margin: const EdgeInsets.only(right: 16, left: 8),
                child: const CircleAvatar(
                  radius: 16,
                  backgroundColor: Color(0xFFFA8B3B),
                  child: Text('JD',
                      style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                ),
              ),
            )
          ],
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('¡Hola, Juan Delgado!',
                    style: TextStyle(
                        color: isDark ? const Color(0xFF1CB4D5) : Colors.grey.shade600,
                        fontSize: 12,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text('Resumen de Actividad',
                    style: TextStyle(color: colorScheme.onSurface, fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(child: _buildMetricCard('VENTAS HOY', '\$1.250', '^+12% vs ayer', true, isDark)),
                    const SizedBox(width: 16),
                    Expanded(child: _buildMetricCard('OBJETIVO MENSUAL', '85%', '^+5% avance', false, isDark)),
                  ],
                ),
                const SizedBox(height: 20),
                Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                        colors: [Color(0xFFFA8B3B), Color(0xFFE85D04)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                          color: const Color(0xFFE85D04).withOpacity(0.3),
                          blurRadius: 15,
                          offset: const Offset(0, 5))
                    ],
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    leading: Container(
                      padding: const EdgeInsets.all(12),
                      decoration:
                          BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(12)),
                      child: const Icon(Icons.play_arrow, color: Colors.white),
                    ),
                    title: const Text('Iniciar Visita',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
                    subtitle: Text('Comenzar atención y registro de pedidos',
                        style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 12)),
                    trailing: const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 16),
                    onTap: () => context.push('/nfc-scan'),
                  ),
                ),
                const SizedBox(height: 16),
                InkWell(
                  onTap: () => context.push('/metrics'),
                  borderRadius: BorderRadius.circular(16),
                  child: _buildActionCard('Métricas de Cartera', 'Rendimiento y cobranza', Icons.bar_chart, isDark),
                ),
                const SizedBox(height: 24),
                
                // --- SECCIÓN: MAPA DE CLIENTES ---
                InkWell(
                  onTap: () => context.push('/customer-map'),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    height: 130,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: isDark
                          ? const LinearGradient(colors: [Color(0xFF1E2A38), Color(0xFF131B2A)])
                          : const LinearGradient(colors: [Color(0xFFF0B892), Color(0xFFE2D1C3)]),
                    ),
                    child: Stack(
                      children: [
                        Positioned(
                          left: 20,
                          top: 20,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Mapa de Clientes',
                                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
                              const SizedBox(height: 4),
                              Text('Planifica tu ruta de hoy',
                                  style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 12)),
                              const SizedBox(height: 16),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                decoration: BoxDecoration(
                                  color: isDark ? const Color(0xFF1CB4D5) : Colors.white,
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: isDark ? [const BoxShadow(color: Color(0xFF1CB4D5), blurRadius: 10)] : [],
                                ),
                                child: Text('VER MAPA',
                                    style: TextStyle(
                                        color: isDark ? Colors.black : const Color(0xFFE85D04),
                                        fontWeight: FontWeight.bold,
                                        fontSize: 10)),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // --- FIN SECCIÓN MAPA ---

                const SizedBox(height: 16),
                
                // --- SECCIÓN: RUTA DEL DÍA (ACTUALIZADO CON DATOS SIMULADOS) ---
                InkWell(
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
                                Icon(Icons.circle, color: isDark ? const Color(0xFF1CB4D5) : Colors.white, size: 8),
                                const SizedBox(width: 8),
                                const Text('Ruta del Día',
                                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                              ],
                            ),
                            Text('8 pendientes', style: TextStyle(color: Colors.grey.shade400, fontSize: 12)),
                          ],
                        ),
                        const SizedBox(height: 16),
                        
                        // PRÓXIMA VISITA (DATOS SIMULADOS PARA BASE DE DATOS)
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
                                  color: const Color(0xFFFA8B3B).withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(Icons.storefront, color: Color(0xFFFA8B3B), size: 20),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('Mini Market Los Pinos', 
                                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        const Icon(Icons.access_time, color: Color(0xFF1CB4D5), size: 12),
                                        const SizedBox(width: 4),
                                        Text('10:30 AM', style: TextStyle(color: Colors.grey.shade300, fontSize: 11)),
                                        const SizedBox(width: 8),
                                        Text('• A 2.5 km', style: TextStyle(color: Colors.grey.shade500, fontSize: 11)),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(Icons.arrow_forward_ios, color: Colors.white54, size: 14),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // --- FIN SECCIÓN RUTA DEL DÍA ---
                
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMetricCard(String title, String value, String subtitle, bool isArrowUp, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF131B2A) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: isDark ? Border.all(color: Colors.white.withOpacity(0.05)) : Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
          const SizedBox(height: 8),
          Text(value,
              style: TextStyle(
                  color: isDark ? const Color(0xFFFA8B3B) : const Color(0xFFE85D04),
                  fontSize: 24,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(isArrowUp ? Icons.trending_up : Icons.check_circle_outline, color: const Color(0xFF10B981), size: 14),
              const SizedBox(width: 4),
              Text(subtitle, style: const TextStyle(color: Color(0xFF10B981), fontSize: 10, fontWeight: FontWeight.bold)),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildActionCard(String title, String subtitle, IconData icon, bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF131B2A) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: isDark ? Border.all(color: Colors.white.withOpacity(0.05)) : Border.all(color: Colors.grey.shade200),
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1CB4D5).withOpacity(0.1) : const Color(0xFFE85D04).withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: isDark ? const Color(0xFF1CB4D5) : const Color(0xFFE85D04)),
        ),
        title: Text(title,
            style: TextStyle(
                color: isDark ? Colors.white : const Color(0xFF1E232C), fontWeight: FontWeight.bold, fontSize: 15)),
        subtitle: Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 12)),
        trailing: Icon(Icons.arrow_forward_ios, size: 14, color: isDark ? Colors.grey : Colors.grey.shade400),
      ),
    );
  }
}