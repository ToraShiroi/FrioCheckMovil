import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'retailer_profile_screen.dart';
import 'retailer_orders_screen.dart';
import '../../../shared/presentation/app_drawer.dart';
import '../../../auth/providers/auth_provider.dart';

class RetailerDashboardScreen extends StatefulWidget {
  const RetailerDashboardScreen({super.key});

  @override
  State<RetailerDashboardScreen> createState() =>
      _RetailerDashboardScreenState();
}

class _RetailerDashboardScreenState extends State<RetailerDashboardScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Las 3 pantallas del menú inferior del minorista
    final List<Widget> pages = [
      const _RetailerDashboardBody(),
      RetailerOrdersScreen(),
      RetailerProfileScreen(),
    ];

    return Scaffold(
      backgroundColor:
          isDark ? const Color(0xFF09101C) : const Color(0xFFF8F9FA),
      drawer: const AppDrawer(currentRoute: '/retailer-dashboard'),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        leading: Builder(
          builder: (context) => IconButton(
            icon: Icon(Icons.menu_rounded,
                color:
                    isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8)),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        title: Text('FrioCheck Minorista',
            style: TextStyle(
                color:
                    isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8),
                fontSize: 18,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.0)),
        actions: [
          GestureDetector(
            onTap: () => context.push('/retailer-profile'),
            child: Container(
              margin: const EdgeInsets.only(right: 16, left: 8),
              child: const CircleAvatar(
                radius: 16,
                backgroundColor: Color(0xFF00E5FF),
                child: Icon(Icons.storefront, color: Colors.white, size: 16),
              ),
            ),
          )
        ],
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        backgroundColor: isDark ? const Color(0xFF09101C) : Colors.white,
        selectedItemColor:
            isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8),
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.home_filled), label: 'Inicio'),
          BottomNavigationBarItem(
              icon: Icon(Icons.receipt_long), label: 'Mis Pedidos'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Mi Perfil'),
        ],
      ),
    );
  }
}

class _RetailerDashboardBody extends ConsumerWidget {
  const _RetailerDashboardBody();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final cardColor = isDark ? const Color(0xFF131B2A) : Colors.white;
    final primaryText = isDark ? Colors.white : const Color(0xFF1E232C);
    final secondaryText = isDark ? Colors.grey.shade400 : Colors.grey.shade600;
    final primaryCyan =
        isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8);
    final cyanColor = const Color(0xFF00E5FF);
    final greenColor = const Color(0xFF10B981);
    final userName = ref.watch(userNameProvider) ?? 'Minorista';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Hola, $userName',
              style: TextStyle(
                  color: primaryText,
                  fontSize: 24,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text('Tu negocio',
              style: TextStyle(color: secondaryText, fontSize: 14)),
          const SizedBox(height: 24),
          // 2. BANNER DE PRÓXIMO EVENTO (Visita/Pedido)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: isDark
                  ? const LinearGradient(
                      colors: [Color(0xFF1E2A38), Color(0xFF131B2A)])
                  : const LinearGradient(
                      colors: [Color(0xFFFDECE3), Color(0xFFFDF4EE)]),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                  color: isDark
                      ? cyanColor.withOpacity(0.3)
                      : primaryCyan.withOpacity(0.3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.local_shipping_outlined,
                        color: isDark ? cyanColor : primaryCyan, size: 20),
                    const SizedBox(width: 8),
                    Text('LLEGADA DE PEDIDO',
                        style: TextStyle(
                            color: isDark ? cyanColor : primaryCyan,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.0)),
                  ],
                ),
                const SizedBox(height: 12),
                Text('Mañana, 10:30 AM - 12:30 PM',
                    style: TextStyle(
                        color: primaryText,
                        fontSize: 18,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text('El repartidor está preparando tu orden #ORD-7721.',
                    style: TextStyle(color: secondaryText, fontSize: 13)),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // 3. ACCIONES RÁPIDAS (Soporte y Vendedor)
          Row(
            children: [
              Expanded(
                child: _buildQuickActionButton('Solicitar\nVendedor',
                    Icons.person_add_alt_1_outlined, primaryCyan, isDark, () {
                  context.push('/request-seller');
                }),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildQuickActionButton(
                    'Soporte\nTécnico',
                    Icons.build_circle_outlined,
                    isDark ? cyanColor : const Color(0xFF00B4D8),
                    isDark, () {
                  context.push('/request-support');
                }),
              ),
            ],
          ),
          const SizedBox(height: 32),

          // 4. RESUMEN DE CUENTA Y MÁQUINAS
          Text('MI NEGOCIO',
              style: TextStyle(
                  color: secondaryText,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5)),
          const SizedBox(height: 16),

          // Tarjeta Estado de Cuenta
          _buildListCard(
              'Estado de Cuenta',
              'Tienes 1 factura pendiente por \$45.000',
              Icons.account_balance_wallet_outlined,
              Colors.red.shade400,
              cardColor,
              primaryText,
              secondaryText,
              isDark, onTap: () {
            context.push('/account-statement');
          }),
          const SizedBox(height: 12),

          // Tarjeta Mis Máquinas
          _buildListCard(
              'Mis Máquinas FrioCheck',
              '2 equipo instalado y operativo',
              Icons.kitchen_outlined,
              isDark ? cyanColor : primaryCyan,
              cardColor,
              primaryText,
              secondaryText,
              isDark, onTap: () {
            context.push('/my-machines');
          }),
          const SizedBox(height: 12),

          // Tarjeta Historial Rápido
          _buildListCard(
              'Último Pedido',
              'Entregado el 24 Octubre',
              Icons.history,
              greenColor,
              cardColor,
              primaryText,
              secondaryText,
              isDark, onTap: () {
            context.push('/order-detail/ORD-7650');
          }),

          const SizedBox(height: 40),
        ],
      ),
    );
  }

  // Helper para los botones cuadrados superiores
  Widget _buildQuickActionButton(String title, IconData icon, Color color,
      bool isDark, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF131B2A) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
              color: isDark
                  ? Colors.white.withOpacity(0.05)
                  : Colors.grey.shade200),
          boxShadow: isDark
              ? []
              : [
                  BoxShadow(
                      color: Colors.black.withOpacity(0.03),
                      blurRadius: 10,
                      offset: const Offset(0, 4))
                ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 16),
            Text(title,
                style: TextStyle(
                    color: isDark ? Colors.white : const Color(0xFF1E232C),
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    height: 1.2)),
          ],
        ),
      ),
    );
  }

  // Helper para las tarjetas de lista inferiores
  Widget _buildListCard(
      String title,
      String subtitle,
      IconData icon,
      Color iconColor,
      Color cardColor,
      Color primaryText,
      Color secondaryText,
      bool isDark,
      {required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
              color: isDark
                  ? Colors.white.withOpacity(0.05)
                  : Colors.grey.shade200),
          boxShadow: isDark
              ? []
              : [
                  BoxShadow(
                      color: Colors.black.withOpacity(0.02),
                      blurRadius: 8,
                      offset: const Offset(0, 4))
                ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isDark
                    ? iconColor.withOpacity(0.15)
                    : iconColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: TextStyle(
                          color: primaryText,
                          fontSize: 15,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(subtitle,
                      style: TextStyle(color: secondaryText, fontSize: 12)),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, size: 14, color: secondaryText),
          ],
        ),
      ),
    );
  }
}
