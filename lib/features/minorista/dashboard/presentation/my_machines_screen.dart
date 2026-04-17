import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:FrioCheck/features/shared/presentation/widgets/app_user_avatar.dart';

class MyMachinesScreen extends StatelessWidget {
  const MyMachinesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final backgroundColor =
        isDark ? const Color(0xFF09101C) : const Color(0xFFF8F9FA);
    final cardColor = isDark ? const Color(0xFF131B2A) : Colors.white;
    final primaryText = isDark ? Colors.white : const Color(0xFF1E232C);
    final secondaryText = isDark ? Colors.grey.shade400 : Colors.grey.shade600;

    // Colores de estado
    final greenColor = const Color(0xFF10B981); // Operativa
    final warningColor = const Color(0xFFFACC15); // Mantenimiento (Amarillo)
    final primaryCyan = isDark
        ? const Color(0xFF00E5FF)
        : const Color(0xFF00B4D8); // Acción tecnológica

    // MOCK DATA: Inventario de máquinas FrioCheck del minorista
    final List<Map<String, dynamic>> myMachines = [
      {
        'id': 'ACT-55102',
        'type': 'Congeladora Horizontal 500L',
        'model': 'FrioMax Pro',
        'serial': 'SN-88219',
        'status': 'OPERATIVA',
        'lastMaintenance': '15 Ene 2026',
      },
      {
        'id': 'ACT-55103',
        'type': 'Vitrina Vertical Bebidas',
        'model': 'CoolerTech V2',
        'serial': 'SN-99102',
        'status': 'EN REVISIÓN',
        'lastMaintenance': '10 Mar 2026',
      }
    ];

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back,
              color: primaryCyan),
          onPressed: () => context.pop(),
        ),
        title: Text('Mis Máquinas FrioCheck',
            style: TextStyle(
                color: primaryText, fontSize: 18, fontWeight: FontWeight.bold)),
        actions: [
          AppUserAvatar(),
          const SizedBox(width: 16),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- TARJETA DE RESUMEN ---
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: isDark
                    ? const LinearGradient(
                        colors: [Color(0xFF1E2A38), Color(0xFF131B2A)])
                    : LinearGradient(
                        colors: [primaryCyan.withOpacity(0.1), Colors.white]),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: primaryCyan.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                        color: primaryCyan.withOpacity(0.2),
                        shape: BoxShape.circle),
                    child: Icon(Icons.kitchen, color: primaryCyan, size: 32),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('EQUIPOS INSTALADOS',
                            style: TextStyle(
                                color: secondaryText,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.0)),
                        const SizedBox(height: 4),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text('${myMachines.length}',
                                style: TextStyle(
                                    color: primaryText,
                                    fontSize: 32,
                                    fontWeight: FontWeight.bold)),
                            Text(' Unidades',
                                style: TextStyle(
                                    color: secondaryText,
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // --- LISTADO DE MÁQUINAS ---
            Text('DETALLE DE EQUIPOS',
                style: TextStyle(
                    color: secondaryText,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5)),
            const SizedBox(height: 16),

            ...myMachines.map((machine) {
              final isOperative = machine['status'] == 'OPERATIVA';
              final statusColor = isOperative ? greenColor : warningColor;

              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(20),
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
                              blurRadius: 10,
                              offset: const Offset(0, 4))
                        ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header de la tarjeta (Estado y Serie)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: statusColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                  isOperative
                                      ? Icons.check_circle
                                      : Icons.build_circle,
                                  color: statusColor,
                                  size: 12),
                              const SizedBox(width: 4),
                              Text(machine['status'],
                                  style: TextStyle(
                                      color: statusColor,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                        Text('S/N: ${machine['serial']}',
                            style: TextStyle(
                                color: secondaryText,
                                fontSize: 12,
                                fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Info de la máquina
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isDark
                                ? Colors.white.withOpacity(0.05)
                                : Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(Icons.kitchen_outlined,
                              color: secondaryText, size: 32),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(machine['type'],
                                  style: TextStyle(
                                      color: primaryText,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold)),
                              const SizedBox(height: 4),
                              Text('Modelo: ${machine['model']}',
                                  style: TextStyle(
                                      color: secondaryText, fontSize: 13)),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Icon(Icons.calendar_month_outlined,
                                      color: secondaryText, size: 12),
                                  const SizedBox(width: 4),
                                  Text(
                                      'Última mantención: ${machine['lastMaintenance']}',
                                      style: TextStyle(
                                          color: secondaryText, fontSize: 11)),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    const Divider(height: 1),
                    const SizedBox(height: 16),

                    // Botón de acción
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        // Aquí conectamos con la pantalla de soporte que ya creamos
                        onPressed: () => context.push('/request-support'),
                        icon: Icon(Icons.build_circle_outlined,
                            size: 18, color: primaryCyan),
                        label: Text('Solicitar Soporte Técnico',
                            style: TextStyle(
                                color: primaryCyan,
                                fontWeight: FontWeight.bold)),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          side: BorderSide(color: primaryCyan.withOpacity(0.5)),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
