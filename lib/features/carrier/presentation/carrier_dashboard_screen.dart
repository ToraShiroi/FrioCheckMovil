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
    final primaryColor =
        isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8);
    final backgroundColor =
        isDark ? const Color(0xFF09101C) : const Color(0xFFF8F9FA);
    final primaryText = isDark ? Colors.white : const Color(0xFF1E232C);
    
    final userName = ref.watch(userNameProvider) ?? 'Transportista';
    final initials = userName.isNotEmpty 
        ? userName.trim().split(' ').map((e) => e.isNotEmpty ? e[0].toUpperCase() : '').take(2).join() 
        : 'T';

    // VISTAS DEL MENÚ INFERIOR
    final List<Widget> pages = [
      const _DriverHomeBody(),
      const CarrierRouteScreen(), // <--- Nueva pestaña del mapa de ruta
      const CarrierTruckScreen(), // <--- Nueva pestaña del camión
      const CarrierIdentityScreen(), // <--- La credencial ahora vive aquí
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
                style: TextStyle(
                    color: primaryColor,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.0)),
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
                child: Text(
                  initials,
                  style: TextStyle(
                    color: primaryColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: pages,
      ),
      // ... dentro del BottomNavigationBar ...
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
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'INICIO',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.route_outlined),
            activeIcon: Icon(Icons.route),
            label: 'RUTA',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.local_shipping_outlined),
            activeIcon: Icon(Icons.local_shipping),
            label: 'CAMIÓN',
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

class _DriverHomeBody extends ConsumerWidget {
  const _DriverHomeBody();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? const Color(0xFF131B2A) : Colors.white;
    final primaryText = isDark ? Colors.white : const Color(0xFF1E232C);
    final secondaryText = isDark ? Colors.grey.shade400 : Colors.grey.shade600;
    final primaryColor =
        isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8);
    final userName = ref.watch(userNameProvider) ?? 'Transportista';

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
          Text('Tienes 5 paradas programadas para hoy.',
              style: TextStyle(color: secondaryText, fontSize: 14)),
          const SizedBox(height: 32),

          // BOTÓN PRINCIPAL: ESCANEO NFC
          InkWell(
            onTap: () => context.push('/nfc-scan',
                extra: {'role': 'DRIVER', 'isEndingVisit': false}),
            borderRadius: BorderRadius.circular(20),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isDark
                      ? [const Color(0xFF005C7A), const Color(0xFF00B4D8)]
                      : [primaryColor, const Color(0xFF0077B6)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                      color: primaryColor.withOpacity(0.3),
                      blurRadius: 15,
                      offset: const Offset(0, 8))
                ],
              ),
              child: const Column(
                children: [
                  Icon(Icons.nfc, color: Colors.white, size: 48),
                  SizedBox(height: 12),
                  Text('Escanear Activo / Pedido',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold)),
                  SizedBox(height: 4),
                  Text('Usa NFC para validar carga o realizar entrega',
                      style: TextStyle(color: Colors.white70, fontSize: 12)),
                ],
              ),
            ),
          ),

          const SizedBox(height: 32),
          Text('PRÓXIMAS ENTREGAS',
              style: TextStyle(
                  color: secondaryText,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5)),
          const SizedBox(height: 16),

          _buildDeliveryCard(
            context: context,
            clientId: 'C-7721',
            clientName: 'Market La Esquina',
            task: 'Entrega: 1 Freezer + 5 Cajas',
            status: 'EN RUTA',
            statusColor: Colors.orange,
            primaryColor: primaryColor,
            cardColor: cardColor,
            primaryText: primaryText,
            secondaryText: secondaryText,
            isDark: isDark,
          ),

          _buildDeliveryCard(
            context: context,
            clientId: 'R-4410',
            clientName: 'Botillería Oasis',
            task: 'Retiro: 2 Máquinas (Mermas)',
            status: 'PENDIENTE',
            statusColor: Colors.redAccent,
            primaryColor: primaryColor,
            cardColor: cardColor,
            primaryText: primaryText,
            secondaryText: secondaryText,
            isDark: isDark,
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildDeliveryCard({
    required BuildContext context,
    required String clientId,
    required String clientName,
    required String task,
    required String status,
    required Color statusColor,
    required Color primaryColor,
    required Color cardColor,
    required Color primaryText,
    required Color secondaryText,
    required bool isDark,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color:
                isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(status,
                    style: TextStyle(
                        color: statusColor,
                        fontSize: 10,
                        fontWeight: FontWeight.bold)),
              ),
              const Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.storefront, color: primaryColor, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(clientName,
                        style: TextStyle(
                            color: primaryText,
                            fontSize: 15,
                            fontWeight: FontWeight.bold)),
                    Text('ID Cliente: $clientId',
                        style: TextStyle(color: secondaryText, fontSize: 12)),
                    const SizedBox(height: 4),
                    Text(task,
                        style: TextStyle(
                            color: primaryColor,
                            fontSize: 12,
                            fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () =>
                  context.push('/driver-delivery-detail/$clientId'),
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: primaryColor.withOpacity(0.5)),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Gestionar Entrega',
                  style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }
}
