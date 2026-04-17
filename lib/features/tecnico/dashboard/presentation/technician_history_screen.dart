import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:FrioCheck/features/shared/presentation/app_drawer.dart';

class TechnicianHistoryScreen extends StatelessWidget {
  const TechnicianHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Paleta de colores ajustada para técnico
    final backgroundColor = isDark ? const Color(0xFF09101C) : const Color(0xFFF8F9FA);
    final cardColor = isDark ? const Color(0xFF131B2A) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF1E232C);
    final subtitleColor = isDark ? Colors.grey.shade400 : const Color(0xFF5A5A5A);
    final primaryCyan = isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8);

    // Datos simulados de mantenciones realizadas
    final List<Map<String, dynamic>> visits = [
      {
        'id': '#MNT-8821',
        'date': '08 Abr, 2026 • 11:30',
        'status': 'REPARADO',
        'type': 'MANTENIMIENTO CORRECTIVO',
        'client': 'Mini Market Los Pinos',
      },
      {
        'id': '#MNT-8810',
        'date': '07 Abr, 2026 • 15:15',
        'status': 'EN SEGUIMIENTO',
        'type': 'INSPECCIÓN GENERAL',
        'client': 'Supermercado Central',
      },
      {
        'id': '#MNT-8795',
        'date': '02 Abr, 2026 • 09:45',
        'status': 'REPARADO',
        'type': 'CAMBIO COMPRESOR',
        'client': 'Almacén Don Tito',
      },
      {
        'id': '#MNT-8750',
        'date': '29 Mar, 2026 • 14:00',
        'status': 'REPROGRAMADO',
        'type': 'FALTA RESPUESTO',
        'client': 'Botillería El Rápido',
      },
    ];

    return Scaffold(
      backgroundColor: backgroundColor,
      drawer: const AppDrawer(currentRoute: '/technician-history'),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Builder(
          builder: (context) => IconButton(
            icon: Icon(Icons.menu_rounded, color: primaryCyan),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        title: Text(
          'Historial de Visitas',
          style: TextStyle(color: textColor, fontSize: 18, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.search,
                color: isDark ? Colors.grey.shade400 : const Color(0xFF1E232C)),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. TARJETAS DE RESUMEN
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(12),
                      border: isDark
                          ? Border.all(color: Colors.white.withOpacity(0.05))
                          : Border.all(color: Colors.grey.shade200),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('VISITAS MES',
                            style: TextStyle(
                                color: subtitleColor,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.0)),
                        const SizedBox(height: 8),
                        Text('14',
                            style: TextStyle(
                                color: textColor,
                                fontSize: 24,
                                fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(12),
                      border: isDark
                          ? Border.all(color: primaryCyan.withOpacity(0.3))
                          : Border.all(color: Colors.grey.shade200),
                      boxShadow: isDark
                          ? [
                              BoxShadow(
                                  color: primaryCyan.withOpacity(0.1),
                                  blurRadius: 10)
                            ]
                          : [],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('EFECTIVIDAD',
                            style: TextStyle(
                                color: subtitleColor,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.0)),
                        const SizedBox(height: 8),
                        Text('92%',
                            style: TextStyle(
                                color: primaryCyan,
                                fontSize: 24,
                                fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),

            // 2. TÍTULO HISTORIAL RECIENTE
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    if (isDark) ...[
                      Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(color: primaryCyan, shape: BoxShape.circle)),
                      const SizedBox(width: 8),
                    ],
                    Text('Registros de Mantención',
                        style: TextStyle(color: textColor, fontSize: 16, fontWeight: FontWeight.bold)),
                  ],
                ),
                if (isDark)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    decoration: BoxDecoration(
                        color: const Color(0xFF131B2A),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: primaryCyan.withOpacity(0.3))),
                    child: Text('Filtrar',
                        style: TextStyle(color: primaryCyan, fontSize: 12, fontWeight: FontWeight.bold)),
                  )
                else
                  Text('Filtrar',
                      style: TextStyle(color: primaryCyan, fontSize: 14, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 16),

            // 3. LISTA DE VISITAS
            ...visits.map((visit) {
              final isRepaired = visit['status'] == 'REPARADO';

              // Colores dinámicos para los badges de estado
              final statusBgLight = isRepaired ? const Color(0xFFD1FAE5) : const Color(0xFFFFEDD5);
              final statusTextLight = isRepaired ? const Color(0xFF065F46) : const Color(0xFFC2410C);
              final statusBgDark = isRepaired ? const Color(0xFF064E3B) : const Color(0xFF431407);
              final statusTextDark = isRepaired ? const Color(0xFF34D399) : const Color(0xFFFB923C);

              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(12),
                  border: isDark
                      ? Border.all(color: Colors.white.withOpacity(0.05))
                      : Border.all(color: Colors.grey.shade200),
                ),
                child: Column(
                  children: [
                    // Fila superior: ID y Estado
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Folio ${visit['id']}',
                                style: TextStyle(color: textColor, fontSize: 14, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 4),
                            Text(visit['date'],
                                style: TextStyle(color: subtitleColor, fontSize: 12)),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: isDark ? statusBgDark : statusBgLight,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            visit['status'],
                            style: TextStyle(
                                color: isDark ? statusTextDark : statusTextLight,
                                fontSize: 10,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Divider(
                        color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade200, height: 1),
                    const SizedBox(height: 16),

                    // Fila inferior: Cliente/Tipo y Botón
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(visit['type'],
                                  style: TextStyle(
                                      color: subtitleColor,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold)),
                              const SizedBox(height: 4),
                              Text(visit['client'],
                                  style: TextStyle(
                                      color: primaryCyan,
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),

                        // Botón "Ver bitácora"
                        _buildDetailButton(context, isDark, isRepaired, primaryCyan, visit['id']),
                      ],
                    ),
                  ],
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailButton(BuildContext context, bool isDark, bool isRepaired, Color primaryCyan, String visitId) {
    if (isDark) {
      return InkWell(
        onTap: () {
          final cleanId = visitId.replaceAll('#', '');
          context.push('/technician-visit-summary/$cleanId'); 
        },
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: isRepaired ? primaryCyan : primaryCyan,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              Text('Ver resumen',
                  style: TextStyle(
                      color: isRepaired ? const Color(0xFF09101C) : Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold)),
              const SizedBox(width: 4),
              Icon(Icons.chevron_right, size: 14, color: isRepaired ? const Color(0xFF09101C) : Colors.white),
            ],
          ),
        ),
      );
    } else {
      return InkWell(
        onTap: () {
          final cleanId = visitId.replaceAll('#', '');
          context.push('/technician-visit-summary/$cleanId');
        },
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFFFEEDE5),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Text('Ver resumen',
                  style: TextStyle(color: primaryCyan, fontSize: 12, fontWeight: FontWeight.bold)),
              const SizedBox(width: 4),
              Icon(Icons.chevron_right, size: 14, color: primaryCyan),
            ],
          ),
        ),
      );
    }
  }
}
