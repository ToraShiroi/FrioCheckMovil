import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/presentation/app_drawer.dart';

class CarrierTruckScreen extends ConsumerWidget {
  const CarrierTruckScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    final backgroundColor =
        isDark ? const Color(0xFF09101C) : const Color(0xFFF8F9FA);
    final cardColor = isDark ? const Color(0xFF131B2A) : Colors.white;
    final primaryText = isDark ? Colors.white : const Color(0xFF1E232C);
    final secondaryText = isDark ? Colors.grey.shade400 : Colors.grey.shade600;
    
    final cyanColor =
        isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8);

    return Scaffold(
      backgroundColor: backgroundColor,
      drawer: AppDrawer(currentRoute: '/carrier-truck'),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text('Mi Vehículo',
            style: TextStyle(
                color: primaryText,
                fontSize: 18,
                fontWeight: FontWeight.bold)),
        leading: Builder(
          builder: (context) => IconButton(
            icon: Icon(Icons.menu_rounded, color: cyanColor),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Text(
                'Características del camión asignado a su ruta actual.',
                style: TextStyle(color: secondaryText, fontSize: 13, height: 1.4)),
            const SizedBox(height: 24),

            // --- TARJETA DE CARACTERÍSTICAS DEL CAMIÓN ---
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                    color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade200),
                boxShadow: [
                  BoxShadow(
                    color: isDark ? Colors.black.withOpacity(0.2) : Colors.black.withOpacity(0.05),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  )
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: cyanColor.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(Icons.airport_shuttle_rounded, color: cyanColor, size: 28),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Pegaso 700 - Frigorífico',
                                style: TextStyle(
                                    color: primaryText,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold)),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: isDark ? Colors.white.withOpacity(0.1) : Colors.grey.shade200,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text('PATENTE: FX-RZ-44',
                                  style: TextStyle(
                                      color: primaryText,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 1.0)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildTruckAttribute(Icons.ac_unit, 'Temperatura', '-18°C', cyanColor, primaryText, secondaryText),
                      _buildTruckAttribute(Icons.fitness_center, 'Capacidad', '3.5 Ton', cyanColor, primaryText, secondaryText),
                      _buildTruckAttribute(Icons.inventory_2_outlined, 'Ocupación', '85%', Colors.orange, primaryText, secondaryText),
                    ],
                  )
                ],
              ),
            ),
            
            const SizedBox(height: 32),

            // --- SECCIÓN DE CARGA ---
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('MANIFIESTO DE CARGA',
                    style: TextStyle(
                        color: cyanColor,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.5)),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: cyanColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text('14 Equipos',
                      style: TextStyle(
                          color: cyanColor,
                          fontSize: 10,
                          fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Lista de items
            _buildCargoItem(context, 'Freezer Horizontal M-200', 'Cliente: Market La Esquina', 'ID: ACT-55102', 'EN RUTA', Colors.orange, cardColor, cyanColor, primaryText, secondaryText, isDark),
            _buildCargoItem(context, 'Cooler Vertical Ventus', 'Cliente: Botillería Oasis', 'ID: ACT-30411', 'EN RUTA', Colors.orange, cardColor, cyanColor, primaryText, secondaryText, isDark),
            _buildCargoItem(context, 'Vitrina Refrigerada V-10', 'Cliente: Supermercado Rey', 'ID: ACT-11990', 'ENTREGADO', Colors.green, cardColor, cyanColor, primaryText, secondaryText, isDark),
            _buildCargoItem(context, 'Freezer Horizontal M-150', 'Retiro por Falla', 'ID: ACT-88221', 'A BORDO (RET)', Colors.redAccent, cardColor, cyanColor, primaryText, secondaryText, isDark),
            
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildTruckAttribute(IconData icon, String label, String value, Color iconColor, Color primaryText, Color secondaryText) {
    return Column(
      children: [
        Icon(icon, color: iconColor, size: 20),
        const SizedBox(height: 8),
        Text(value, style: TextStyle(color: primaryText, fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 2),
        Text(label, style: TextStyle(color: secondaryText, fontSize: 11)),
      ],
    );
  }

  Widget _buildCargoItem(BuildContext context, String title, String subtitle, String id, String status, Color statusColor, Color cardColor, Color cyanColor, Color primaryText, Color secondaryText, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade200),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade100,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(Icons.kitchen_rounded, color: cyanColor, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                 Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(title,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: primaryText, fontSize: 14, fontWeight: FontWeight.bold)),
                    ),
                    Container(
                      margin: const EdgeInsets.only(left: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(status,
                          style: TextStyle(color: statusColor, fontSize: 9, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(subtitle, style: TextStyle(color: secondaryText, fontSize: 12)),
                const SizedBox(height: 6),
                Text(id, style: TextStyle(color: cyanColor, fontSize: 11, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}