import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'technician_map_screen.dart';
import 'technician_inventory_screen.dart';
import 'technician_credential_screen.dart';
import '../../../shared/presentation/app_drawer.dart';
import '../../../auth/providers/auth_provider.dart';

class TechnicianDashboardScreen extends StatefulWidget {
  const TechnicianDashboardScreen({super.key});

  @override
  State<TechnicianDashboardScreen> createState() =>
      _TechnicianDashboardScreenState();
}

class _TechnicianDashboardScreenState extends State<TechnicianDashboardScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cyanColor =
        isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8);
    final backgroundColor =
        isDark ? const Color(0xFF09101C) : const Color(0xFFF8F9FA);
    final primaryText = isDark ? Colors.white : const Color(0xFF1E232C);

    // VISTAS DEL MENÚ INFERIOR
    final List<Widget> pages = [
      const _TechnicianHomeBody(),
      const TechnicianInventoryScreen(),
      const TechnicianCredentialScreen(),
    ];

    return Scaffold(
      backgroundColor: backgroundColor,
      drawer: const AppDrawer(currentRoute: '/technician-dashboard'),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        leading: Builder(
          builder: (context) => IconButton(
            icon: Icon(Icons.menu_rounded, color: cyanColor),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        title: Text('FrioCheck Técnico',
            style: TextStyle(
                color: cyanColor,
                fontSize: 18,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.0)),
        actions: [
          GestureDetector(
            onTap: () {
              context.push('/technician-profile');
            },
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
        onTap: (index) => setState(() => _selectedIndex = index),
        backgroundColor: isDark ? const Color(0xFF09101C) : Colors.white,
        selectedItemColor: cyanColor,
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
    final cardColor = isDark ? const Color(0xFF131B2A) : Colors.white;
    final primaryText = isDark ? Colors.white : const Color(0xFF1E232C);
    final secondaryText = isDark ? Colors.grey.shade400 : Colors.grey.shade600;
    final cyanColor =
        isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8);
    final redAlertColor = const Color(0xFFEF4444);
    final userName = ref.watch(userNameProvider) ?? 'Técnico';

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
          Text('Tienes 3 visitas programadas para hoy.',
              style: TextStyle(color: secondaryText, fontSize: 14)),
          const SizedBox(height: 32),

          // BOTÓN PRINCIPAL: ESCANEO NFC (Ajustado para Check-in Genérico)
          InkWell(
            onTap: () {
              context.push('/nfc-scan', extra: {
                'isEndingVisit': false,
                'role': 'technician',
                // Este botón permite escanear cualquier local para iniciar visita
              });
            },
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
                boxShadow: [
                  BoxShadow(
                      color: cyanColor.withOpacity(0.3),
                      blurRadius: 15,
                      offset: const Offset(0, 8))
                ],
              ),
              child: const Column(
                children: [
                  Icon(Icons.nfc, color: Colors.white, size: 48),
                  SizedBox(height: 12),
                  Text('Check-in / Escanear Local',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold)),
                  SizedBox(height: 4),
                  Text('Inicia tu visita técnica escaneando el tag del local',
                      style: TextStyle(color: Colors.white70, fontSize: 12)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // TARJETA: MAPA DE CLIENTES
          InkWell(
            onTap: () => context.push('/technician-map'),
            borderRadius: BorderRadius.circular(16),
            child: Container(
              height: 130,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: isDark
                    ? const LinearGradient(
                        colors: [Color(0xFF1E2A38), Color(0xFF131B2A)])
                    : const LinearGradient(
                        colors: [Color(0xFFFDECE3), Color(0xFFFDF4EE)]),
              ),
              child: Stack(
                children: [
                  Positioned(
                    left: 20,
                    top: 20,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Mapa de Clientes',
                            style: TextStyle(
                                color: isDark
                                    ? Colors.white
                                    : const Color(0xFF1E232C),
                                fontWeight: FontWeight.bold,
                                fontSize: 18)),
                        const SizedBox(height: 4),
                        Text('Ver ubicaciones de tus clientes',
                            style: TextStyle(
                                color: isDark
                                    ? Colors.white70
                                    : Colors.grey.shade600,
                                fontSize: 12)),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: isDark ? cyanColor : const Color(0xFF00E5FF),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: isDark
                                ? [
                                    BoxShadow(
                                        color: cyanColor.withOpacity(0.4),
                                        blurRadius: 10)
                                  ]
                                : [],
                          ),
                          child: Text('VER MAPA',
                              style: TextStyle(
                                  color: isDark ? Colors.black : Colors.white,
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

          const SizedBox(height: 24),

          // TARJETA: RUTAS DEL DÍA
          InkWell(
            onTap: () => context.push('/technician-route'),
            borderRadius: BorderRadius.circular(16),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color:
                    isDark ? const Color(0xFF131B2A) : const Color(0xFF1A2232),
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
                          Icon(Icons.circle, color: cyanColor, size: 8),
                          const SizedBox(width: 8),
                          Text('Rutas del Día',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16)),
                        ],
                      ),
                      Text('3 clientes',
                          style: TextStyle(
                              color: Colors.grey.shade400, fontSize: 12)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF1E2A38)
                          : Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white.withOpacity(0.05)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: cyanColor.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(Icons.storefront,
                              color: cyanColor, size: 20),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Mini Market Los Pinos',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14)),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Icon(Icons.access_time,
                                      color: cyanColor, size: 12),
                                  const SizedBox(width: 4),
                                  Text('10:30 AM',
                                      style: TextStyle(
                                          color: Colors.grey.shade300,
                                          fontSize: 11)),
                                  const SizedBox(width: 8),
                                  Text('• A 2.5 km',
                                      style: TextStyle(
                                          color: Colors.grey.shade500,
                                          fontSize: 11)),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Icon(Icons.arrow_forward_ios,
                            color: Colors.white54, size: 14),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('TICKETS DE HOY',
                  style: TextStyle(
                      color: secondaryText,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5)),
              Text('Ver todos',
                  style: TextStyle(
                      color: cyanColor,
                      fontSize: 12,
                      fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 16),

          _buildTicketCard(
            context: context,
            machineId: '88291', // ID del local para el ticket
            clientName: 'Mini Market Los Pinos',
            issue: 'Máquina no enfría / Bota agua',
            status: 'URGENTE',
            statusColor: redAlertColor,
            iconColor: cyanColor,
            cardColor: cardColor,
            primaryText: primaryText,
            secondaryText: secondaryText,
            isDark: isDark,
          ),

          _buildTicketCard(
            context: context,
            machineId: '99102',
            clientName: 'Almacén Don Tito',
            issue: 'Mantenimiento Preventivo (Limpieza)',
            status: 'PROGRAMADO',
            statusColor: Colors.blueAccent,
            iconColor: cyanColor,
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
        boxShadow: isDark
            ? []
            : [
                BoxShadow(
                    color: Colors.black.withOpacity(0.02),
                    blurRadius: 10,
                    offset: const Offset(0, 4))
              ],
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
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5)),
              ),
              Icon(Icons.more_horiz, color: secondaryText),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isDark
                      ? iconColor.withOpacity(0.1)
                      : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.kitchen_outlined, color: iconColor, size: 28),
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
                    const SizedBox(height: 4),
                    Text('Ref Local: $machineId',
                        style: TextStyle(color: secondaryText, fontSize: 12)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.build_circle_outlined,
                            color: statusColor, size: 14),
                        const SizedBox(width: 4),
                        Expanded(
                            child: Text(issue,
                                style: TextStyle(
                                    color: statusColor,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold))),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Divider(height: 1),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: TextButton(
              onPressed: () {
                // FLUJO DE CHECK-IN PARA TÉCNICO HACIA EL PERFIL DEL LOCAL
                context.push('/nfc-scan', extra: {
                  'isEndingVisit': false,
                  'expectedNfcId': machineId,
                  'role': 'technician',
                  'nextRoute': '/technician-visit/$machineId'
                });
              },
              style: TextButton.styleFrom(
                foregroundColor: iconColor,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Iniciar Visita / Check-in',
                  style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }
}
