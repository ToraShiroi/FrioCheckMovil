import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'technician_map_screen.dart';
import 'technician_inventory_screen.dart';
import 'technician_credential_screen.dart';

class TechnicianDashboardScreen extends StatefulWidget {
  final int initialTab;
  const TechnicianDashboardScreen({super.key, this.initialTab = 0});

  @override
  State<TechnicianDashboardScreen> createState() => _TechnicianDashboardScreenState();
}

class _TechnicianDashboardScreenState extends State<TechnicianDashboardScreen> {
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialTab;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cyanColor = isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8);
    final backgroundColor = isDark ? const Color(0xFF09101C) : const Color(0xFFF8F9FA);
    final primaryText = isDark ? Colors.white : const Color(0xFF1E232C);

    // Capturamos los datos extras enviados por GoRouter (lat/lng del ticket)
    final extraData = GoRouterState.of(context).extra as Map<String, dynamic>?;

    final List<Widget> pages = [
      const _TechnicianHomeBody(),
      // Pasamos las coordenadas al mapa si existen en el extra
      TechnicianMapScreen(
        targetLat: extraData?['targetLat'],
        targetLng: extraData?['targetLng'],
      ),
      const TechnicianInventoryScreen(),
      const TechnicianCredentialScreen(),
    ];

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('FrioCheck Técnico', 
              style: TextStyle(color: cyanColor, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.0)),
            Text('Panel de Control', 
              style: TextStyle(color: primaryText, fontSize: 18, fontWeight: FontWeight.bold)),
          ],
        ),
        actions: [
          GestureDetector(
            onTap: () => context.push('/technician-profile'),
            child: Container(
              margin: const EdgeInsets.only(right: 20),
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: cyanColor, width: 2),
              ),
              child: const CircleAvatar(
                radius: 16,
                backgroundColor: Colors.grey,
                child: Icon(Icons.person, size: 20, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        backgroundColor: isDark ? const Color(0xFF09101C) : Colors.white,
        selectedItemColor: cyanColor,
        unselectedItemColor: Colors.blueGrey.shade300,
        selectedFontSize: 10,
        unselectedFontSize: 10,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined), activeIcon: Icon(Icons.home), label: 'INICIO'),
          BottomNavigationBarItem(icon: Icon(Icons.map_outlined), activeIcon: Icon(Icons.map), label: 'MAPA'),
          BottomNavigationBarItem(icon: Icon(Icons.handyman_outlined), activeIcon: Icon(Icons.handyman), label: 'REPUESTOS'),
          BottomNavigationBarItem(icon: Icon(Icons.badge_outlined), activeIcon: Icon(Icons.badge), label: 'CREDENCIAL'),
        ],
      ),
    );
  }
}

class _TechnicianHomeBody extends StatelessWidget {
  const _TechnicianHomeBody();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? const Color(0xFF131B2A) : Colors.white;
    final primaryText = isDark ? Colors.white : const Color(0xFF1E232C);
    final secondaryText = isDark ? Colors.grey.shade400 : Colors.grey.shade600;
    final cyanColor = isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8);
    final redAlertColor = const Color(0xFFEF4444);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Hola, Roberto', style: TextStyle(color: primaryText, fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text('Tienes 3 visitas programadas para hoy.', style: TextStyle(color: secondaryText, fontSize: 14)),
          const SizedBox(height: 32),

          // BOTÓN PRINCIPAL: ESCANEO NFC
          InkWell(
            onTap: () => context.push('/nfc-scan', extra: {'isEndingVisit': false, 'role': 'TECHNICIAN'}),
            borderRadius: BorderRadius.circular(20),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isDark 
                      ? [const Color(0xFF005C7A), const Color(0xFF00B4D8)] 
                      : [cyanColor, const Color(0xFF0077B6)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(color: cyanColor.withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 8))],
              ),
              child: const Column(
                children: [
                  Icon(Icons.nfc, color: Colors.white, size: 48),
                  SizedBox(height: 12),
                  Text('Check-in Rápido', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                  Text('Escanear local para iniciar trabajo', style: TextStyle(color: Colors.white70, fontSize: 12)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 32),

          Text('TICKETS ASIGNADOS', style: TextStyle(color: secondaryText, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
          const SizedBox(height: 16),

          _buildTicketCard(
            context: context,
            machineId: '88291',
            clientName: 'Mini Market Los Pinos',
            issue: 'Máquina no enfría / Bota agua',
            status: 'URGENTE',
            statusColor: redAlertColor,
            iconColor: cyanColor,
            cardColor: cardColor,
            primaryText: primaryText,
            secondaryText: secondaryText,
            isDark: isDark,
            lat: -33.3820,
            lng: -70.6400,
          ),
          
          _buildTicketCard(
            context: context,
            machineId: '99102',
            clientName: 'Almacén Don Tito',
            issue: 'Mantenimiento Preventivo',
            status: 'PROGRAMADO',
            statusColor: Colors.blueAccent,
            iconColor: cyanColor,
            cardColor: cardColor,
            primaryText: primaryText,
            secondaryText: secondaryText,
            isDark: isDark,
            lat: -33.3650,
            lng: -70.6650,
          ),
        ],
      ),
    );
  }

  Widget _buildTicketCard({
    required BuildContext context,
    required String machineId,
    required String clientName,
    required String issue,
    required String status,
    required Color statusColor,
    required Color iconColor,
    required Color cardColor,
    required Color primaryText,
    required Color secondaryText,
    required bool isDark,
    required double lat,
    required double lng,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: () {
          context.push('/technician-ticket-detail', extra: {
            'id': machineId,
            'client': clientName,
            'issue': issue,
            'status': status,
            'lat': lat, // Asegúrate de que estos valores no sean nulos
            'lng': lng,
            'address': 'Av. Recoleta 5400, Huechuraba',
          });
        },
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade200),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.kitchen_outlined, color: iconColor, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Ref: $machineId', style: TextStyle(color: secondaryText, fontSize: 10, fontWeight: FontWeight.bold)),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(color: statusColor.withOpacity(0.1), borderRadius: BorderRadius.circular(6)),
                          child: Text(status, style: TextStyle(color: statusColor, fontSize: 9, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(clientName, style: TextStyle(color: primaryText, fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(issue, style: TextStyle(color: secondaryText, fontSize: 13), maxLines: 1, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios, size: 14, color: secondaryText.withOpacity(0.5)),
            ],
          ),
        ),
      ),
    );
  }
}