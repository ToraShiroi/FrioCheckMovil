import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../shared/presentation/app_drawer.dart';
import '../../../shared/presentation/seller_bottom_nav.dart';

class PortfolioMetricsScreen extends StatelessWidget {
  const PortfolioMetricsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Paleta de colores Horvex
    final backgroundColor =
        isDark ? const Color(0xFF09101C) : const Color(0xFFF8F9FA);
    final cardColor = isDark ? const Color(0xFF131B2A) : Colors.white;
    final primaryText = isDark ? Colors.white : const Color(0xFF1E232C);
    final secondaryText = isDark ? Colors.grey.shade400 : Colors.grey.shade600;
    final primaryCyan =
        isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8);
    final greenColor = const Color(0xFF10B981);
    final redColor = const Color(0xFFEF4444);

    // Datos Simulados
    const double metaMensual = 15000000;
    const double ventasActuales = 12750000;
    const double porcentajeAvance = ventasActuales / metaMensual;

    final List<Map<String, dynamic>> clientesConDeuda = [
      {
        'nombre': 'Bodega El Sol',
        'factura': 'FAC-0992',
        'monto': 125000,
        'dias_retraso': 5
      },
      {
        'nombre': 'Minimarket Los Pinos',
        'factura': 'FAC-0841',
        'monto': 45000,
        'dias_retraso': 12
      },
      {
        'nombre': 'Comercial La Estrella',
        'factura': 'FAC-0773',
        'monto': 320000,
        'dias_retraso': 2
      },
    ];

    return Scaffold(
      backgroundColor: backgroundColor,
      drawer: const AppDrawer(currentRoute: '/metrics'),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        leading: Builder(
          builder: (context) => IconButton(
            icon: Icon(Icons.menu_rounded, color: primaryCyan),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        title: Text('Métricas de Cartera',
            style: TextStyle(
                color: primaryText, fontSize: 18, fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. RENDIMIENTO Y METAS
            Text('RENDIMIENTO MENSUAL',
                style: TextStyle(
                    color: secondaryText,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5)),
            const SizedBox(height: 12),
            Container(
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
                            color: Colors.black.withOpacity(0.03),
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
                      Text('Ventas Octubre',
                          style: TextStyle(color: secondaryText, fontSize: 14)),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: greenColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text('+15% vs mes anterior',
                            style: TextStyle(
                                color: greenColor,
                                fontSize: 10,
                                fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text('\$12.750.000',
                      style: TextStyle(
                          color: primaryText,
                          fontSize: 32,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Progreso de Meta',
                          style: TextStyle(
                              color: secondaryText,
                              fontSize: 12,
                              fontWeight: FontWeight.bold)),
                      Text('${(porcentajeAvance * 100).toInt()}%',
                          style: TextStyle(
                              color: primaryCyan,
                              fontSize: 14,
                              fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: porcentajeAvance,
                      backgroundColor: isDark
                          ? const Color(0xFF2A3441)
                          : Colors.grey.shade200,
                      valueColor: AlwaysStoppedAnimation<Color>(primaryCyan),
                      minHeight: 8,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text('Faltan \$2.250.000 para alcanzar la meta de \$15M.',
                      style: TextStyle(color: secondaryText, fontSize: 11)),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // 2. RESUMEN DE COBRANZA
            Text('ESTADO DE COBRANZA',
                style: TextStyle(
                    color: secondaryText,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5)),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildMetricMiniCard(
                      'Cobrado Hoy',
                      '\$350.000',
                      Icons.check_circle_outline,
                      greenColor,
                      cardColor,
                      primaryText,
                      secondaryText,
                      isDark),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildMetricMiniCard(
                      'Por Cobrar',
                      '\$490.000',
                      Icons.warning_amber_rounded,
                      redColor,
                      cardColor,
                      primaryText,
                      secondaryText,
                      isDark),
                ),
              ],
            ),
            const SizedBox(height: 32),

            // 3. CLIENTES CON DEUDA (Accionable)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('ATENCIÓN REQUERIDA',
                    style: TextStyle(
                        color: secondaryText,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.5)),
                Text('Ver todos',
                    style: TextStyle(
                        color: isDark ? primaryCyan : primaryCyan,
                        fontSize: 12,
                        fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 12),
            ...clientesConDeuda.map((cliente) {
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                      color: isDark
                          ? Colors.white.withOpacity(0.05)
                          : Colors.grey.shade200),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: redColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child:
                          Icon(Icons.receipt_long, color: redColor, size: 24),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(cliente['nombre'],
                              style: TextStyle(
                                  color: primaryText,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                          Text(
                              '${cliente['factura']} • Atraso: ${cliente['dias_retraso']} días',
                              style: TextStyle(
                                  color: redColor,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('\$${cliente['monto']}',
                            style: TextStyle(
                                color: primaryText,
                                fontSize: 16,
                                fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Icon(Icons.chevron_right,
                            color: secondaryText, size: 16),
                      ],
                    ),
                  ],
                ),
              );
            }).toList(),
            const SizedBox(height: 40),
          ],
        ),
      ),
      bottomNavigationBar: const SellerBottomNav(
        currentScreen: 'metrics',
      ),
    );
  }

  // Tarjetitas pequeñas para cobranza
  Widget _buildMetricMiniCard(
      String title,
      String amount,
      IconData icon,
      Color accentColor,
      Color cardColor,
      Color primaryText,
      Color secondaryText,
      bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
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
                    blurRadius: 8,
                    offset: const Offset(0, 4))
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: accentColor, size: 16),
              const SizedBox(width: 6),
              Text(title,
                  style: TextStyle(
                      color: secondaryText,
                      fontSize: 12,
                      fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 12),
          Text(amount,
              style: TextStyle(
                  color: primaryText,
                  fontSize: 20,
                  fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
