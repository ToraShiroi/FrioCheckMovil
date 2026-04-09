import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Importa aquí tus pantallas reales
import 'carrier_identity_screen.dart';
import 'carrier_truck_screen.dart';
import 'carrier_route_screen.dart';
import '../../shared/presentation/app_drawer.dart';
import '../../auth/providers/auth_provider.dart';

class DriverDashboardScreen extends ConsumerStatefulWidget {
  const DriverDashboardScreen({super.key});

  @override
  ConsumerState<DriverDashboardScreen> createState() => _DriverDashboardScreenState();
}

class _DriverDashboardScreenState extends ConsumerState<DriverDashboardScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8);
    final backgroundColor = isDark ? const Color(0xFF09101C) : const Color(0xFFF8F9FA);
    
    final userName = ref.watch(userNameProvider) ?? 'Transportista';
    final initials = userName.isNotEmpty 
        ? userName.trim().split(' ').map((e) => e.isNotEmpty ? e[0].toUpperCase() : '').take(2).join() 
        : 'T';

    // VISTAS DEL MENÚ INFERIOR
    final List<Widget> pages = [
      _DriverHomeBody(onTapMap: () => setState(() => _selectedIndex = 1)),
      const CarrierRouteScreen(), 
      const CarrierTruckScreen(), 
      const CarrierIdentityScreen(),
    ];

    return Scaffold(
      backgroundColor: backgroundColor,
      drawer: const AppDrawer(currentRoute: '/carrier-dashboard'),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        leading: Builder(
          builder: (context) => IconButton(
            icon: Icon(Icons.menu_rounded, color: primaryColor),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('FrioCheck Logística',
                style: TextStyle(color: primaryColor, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.0)),
          ],
        ),
        actions: [
          GestureDetector(
            onTap: () => context.push('/driver-profile'),
            child: Container(
              margin: const EdgeInsets.only(right: 20),
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: primaryColor, width: 2),
              ),
              child: CircleAvatar(
                radius: 16,
                backgroundColor: primaryColor.withOpacity(0.2),
                child: Text(initials, style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold, fontSize: 14)),
              ),
            ),
          ),
        ],
      ),
      body: IndexedStack(index: _selectedIndex, children: pages),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        backgroundColor: isDark ? const Color(0xFF09101C) : Colors.white,
        selectedItemColor: primaryColor,
        unselectedItemColor: Colors.blueGrey.shade300,
        selectedFontSize: 10,
        unselectedFontSize: 10,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined), activeIcon: Icon(Icons.home), label: 'INICIO'),
          BottomNavigationBarItem(icon: Icon(Icons.route_outlined), activeIcon: Icon(Icons.route), label: 'RUTA'),
          BottomNavigationBarItem(icon: Icon(Icons.local_shipping_outlined), activeIcon: Icon(Icons.local_shipping), label: 'CAMIÓN'),
          BottomNavigationBarItem(icon: Icon(Icons.badge_outlined), activeIcon: Icon(Icons.badge), label: 'CREDENCIAL'),
        ],
      ),
    );
  }
}

class _DriverHomeBody extends ConsumerWidget {
  final VoidCallback onTapMap;
  _DriverHomeBody({required this.onTapMap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? const Color(0xFF131B2A) : Colors.white;
    final primaryText = isDark ? Colors.white : const Color(0xFF1E232C);
    final secondaryText = isDark ? Colors.grey.shade400 : Colors.grey.shade600;
    final primaryColor = isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8);
    final userName = ref.watch(userNameProvider) ?? 'Transportista';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Hola, $userName', style: TextStyle(color: primaryText, fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text('Tienes una nueva jornada logística hoy.', style: TextStyle(color: secondaryText, fontSize: 14)),
          
          const SizedBox(height: 32),

          // BOTÓN PRINCIPAL: ESCANEO NFC
          InkWell(
            onTap: () => context.push('/nfc-scan', extra: {'role': 'DRIVER', 'isEndingVisit': false}),
            borderRadius: BorderRadius.circular(20),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isDark ? [const Color(0xFF005C7A), const Color(0xFF00B4D8)] : [primaryColor, const Color(0xFF0077B6)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(color: primaryColor.withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 8))],
              ),
              child: const Column(
                children: [
                  Icon(Icons.nfc, color: Colors.white, size: 48),
                  SizedBox(height: 12),
                  Text('Escanear Activo / Pedido', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                  Text('Usa NFC para validar carga o realizar entrega', style: TextStyle(color: Colors.white70, fontSize: 12)),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // OPCIÓN: MAPA DE CLIENTE
          _buildActionCard(context, 'Mapa de Cliente', 'Visualiza tu ubicación y entregas', Icons.map_outlined, primaryColor, cardColor, primaryText, secondaryText, onTapMap),

          const SizedBox(height: 12),

          // OPCIÓN: RUTA DEL DÍA (Nueva Vista Independiente con Progreso)
          _buildActionCard(
            context, 
            'Ruta del Día', 
            'Progreso: 1 de 5 paradas completadas', 
            Icons.route_outlined, 
            primaryColor, 
            cardColor, 
            primaryText, 
            secondaryText, 
            () => context.push('/carrier-route-list'),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(color: primaryColor.withOpacity(0.1), borderRadius: BorderRadius.circular(6)),
              child: Text('20%', style: TextStyle(color: primaryColor, fontSize: 10, fontWeight: FontWeight.bold)),
            ),
          ),

          const SizedBox(height: 40),
          
          Text('INDICADORES DE TURNO', 
               style: TextStyle(color: secondaryText, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
          const SizedBox(height: 16),
          Row(
            children: [
              _buildMiniStat(context, 'Kilómetros', '42.5 km', Icons.speed, primaryColor, cardColor, primaryText, secondaryText),
              const SizedBox(width: 12),
              _buildMiniStat(context, 'Entregas', '1/5', Icons.inventory_2, primaryColor, cardColor, primaryText, secondaryText),
            ],
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildActionCard(BuildContext context, String title, String subtitle, IconData icon, Color primaryColor, Color cardColor, Color primaryText, Color secondaryText, VoidCallback onTap, {Widget? trailing}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: primaryColor.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: primaryColor.withOpacity(0.1), shape: BoxShape.circle),
              child: Icon(icon, color: primaryColor, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(color: primaryText, fontSize: 16, fontWeight: FontWeight.bold)),
                  Text(subtitle, style: TextStyle(color: secondaryText, fontSize: 12)),
                ],
              ),
            ),
            if (trailing != null) trailing,
            Icon(Icons.chevron_right, color: secondaryText),
          ],
        ),
      ),
    );
  }

  Widget _buildMiniStat(BuildContext context, String label, String value, IconData icon, Color primaryColor, Color cardColor, Color primaryText, Color secondaryText) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(16)),
        child: Column(
          children: [
            Icon(icon, color: primaryColor, size: 20),
            const SizedBox(height: 8),
            Text(value, style: TextStyle(color: primaryText, fontSize: 16, fontWeight: FontWeight.bold)),
            Text(label, style: TextStyle(color: secondaryText, fontSize: 10)),
          ],
        ),
      ),
    );
  }
}
