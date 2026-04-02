import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class CustomerHistoryScreen extends StatelessWidget {
  final String clientName;

  const CustomerHistoryScreen({
    super.key,
    this.clientName = 'Distribuidora Sol',
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Paleta de colores
    final backgroundColor =
        isDark ? const Color(0xFF09101C) : const Color(0xFFF8F9FA);
    final cardColor = isDark ? const Color(0xFF131B2A) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF1E232C);
    final subtitleColor =
        isDark ? Colors.grey.shade400 : const Color(0xFF5A5A5A);
    final primaryCyan =
        isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8);

    // Datos simulados de pedidos
    final List<Map<String, dynamic>> orders = [
      {
        'id': '#ORD-7721',
        'date': '24 Oct, 2023 • 14:30',
        'status': 'ENTREGADO',
        'type': 'TOTAL PAGADO',
        'amount': '\$15,470.00',
      },
      {
        'id': '#ORD-7690',
        'date': '18 Oct, 2023 • 09:15',
        'status': 'EN PROCESO',
        'type': 'TOTAL ESTIMADO',
        'amount': '\$890.50',
      },
      {
        'id': '#ORD-7512',
        'date': '05 Oct, 2023 • 11:45',
        'status': 'ENTREGADO',
        'type': 'TOTAL PAGADO',
        'amount': '\$2,100.00',
      },
    ];

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon:
              Icon(Icons.arrow_back, color: isDark ? primaryCyan : primaryCyan),
          onPressed: () => context.pop(),
        ),
        title: Text(
          'Historial del Cliente',
          style: TextStyle(
              color: textColor, fontSize: 18, fontWeight: FontWeight.bold),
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
            // 1. CABECERA DEL CLIENTE
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? cardColor : Colors.transparent,
                borderRadius: BorderRadius.circular(16),
                border: isDark
                    ? Border.all(color: Colors.white.withOpacity(0.05))
                    : null,
              ),
              child: Row(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: const Color(0xFF6B705C), // Color oliva del logo
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: isDark
                          ? [
                              BoxShadow(
                                  color: primaryCyan.withOpacity(0.2),
                                  blurRadius: 10)
                            ]
                          : [],
                    ),
                    child: const Icon(Icons.local_florist,
                        color: Color(0xFFE2E8F0), size: 30),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(clientName,
                            style: TextStyle(
                                color: textColor,
                                fontSize: 18,
                                fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(Icons.qr_code_scanner,
                                size: 12,
                                color: isDark ? primaryCyan : primaryCyan),
                            const SizedBox(width: 4),
                            Text('Último escaneo: 25 Oct 2023',
                                style: TextStyle(
                                    color: isDark ? primaryCyan : primaryCyan,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold)),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text('ID Cliente: #88291 • Miembro desde 2021',
                            style:
                                TextStyle(color: subtitleColor, fontSize: 10)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // 2. TARJETAS DE RESUMEN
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
                        Text('TOTAL PEDIDOS',
                            style: TextStyle(
                                color: subtitleColor,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.0)),
                        const SizedBox(height: 8),
                        Text('45',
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
                        Text('PUNTOS',
                            style: TextStyle(
                                color: subtitleColor,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.0)),
                        const SizedBox(height: 8),
                        Text('1,250',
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

            // 3. TÍTULO PEDIDOS RECIENTES
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    if (isDark) ...[
                      Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                              color: primaryCyan, shape: BoxShape.circle)),
                      const SizedBox(width: 8),
                    ],
                    Text('Pedidos Recientes',
                        style: TextStyle(
                            color: textColor,
                            fontSize: 16,
                            fontWeight: FontWeight.bold)),
                  ],
                ),
                if (isDark)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    decoration: BoxDecoration(
                        color: const Color(0xFF131B2A),
                        borderRadius: BorderRadius.circular(16),
                        border:
                            Border.all(color: primaryCyan.withOpacity(0.3))),
                    child: Text('Filtrar',
                        style: TextStyle(
                            color: primaryCyan,
                            fontSize: 12,
                            fontWeight: FontWeight.bold)),
                  )
                else
                  Text('Filtrar',
                      style: TextStyle(
                          color: primaryCyan,
                          fontSize: 14,
                          fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 16),

            // 4. LISTA DE PEDIDOS
            ...orders.map((order) {
              final isDelivered = order['status'] == 'ENTREGADO';

              // Colores dinámicos para los badges de estado
              final statusBgLight = isDelivered
                  ? const Color(0xFFD1FAE5)
                  : const Color(0xFFFFEDD5);
              final statusTextLight = isDelivered
                  ? const Color(0xFF065F46)
                  : const Color(0xFFC2410C);
              final statusBgDark = isDelivered
                  ? const Color(0xFF064E3B)
                  : const Color(0xFF431407);
              final statusTextDark = isDelivered
                  ? const Color(0xFF34D399)
                  : const Color(0xFFFB923C);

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
                            Text('Pedido ${order['id']}',
                                style: TextStyle(
                                    color: textColor,
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold)),
                            const SizedBox(height: 4),
                            Text(order['date'],
                                style: TextStyle(
                                    color: subtitleColor, fontSize: 12)),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: isDark ? statusBgDark : statusBgLight,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            order['status'],
                            style: TextStyle(
                                color:
                                    isDark ? statusTextDark : statusTextLight,
                                fontSize: 10,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Divider(
                        color: isDark
                            ? Colors.white.withOpacity(0.05)
                            : Colors.grey.shade200,
                        height: 1),
                    const SizedBox(height: 16),

                    // Fila inferior: Monto y Botón
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(order['type'],
                                style: TextStyle(
                                    color: subtitleColor,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold)),
                            const SizedBox(height: 4),
                            Text(order['amount'],
                                style: TextStyle(
                                    color: textColor,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold)),
                          ],
                        ),

                        // Botón "Ver detalle >" modificado para incluir la navegación
                        _buildDetailButton(context, isDark, isDelivered,
                            primaryCyan, order['id']),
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

  // Lógica separada para renderizar el botón inferior según el diseño exacto CON NAVEGACIÓN
  Widget _buildDetailButton(BuildContext context, bool isDark, bool isDelivered,
      Color primaryCyan, String orderId) {
    if (isDark) {
      // MODO OSCURO: Botón sólido Cyan o Naranja
      return InkWell(
        onTap: () {
          final cleanId = orderId.replaceAll('#', '');
          context.push('/order-detail/$cleanId');
        },
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: isDelivered ? primaryCyan : primaryCyan,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              Text('Ver detalle',
                  style: TextStyle(
                      color:
                          isDelivered ? const Color(0xFF09101C) : Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold)),
              const SizedBox(width: 4),
              Icon(Icons.chevron_right,
                  size: 14,
                  color: isDelivered ? const Color(0xFF09101C) : Colors.white),
            ],
          ),
        ),
      );
    } else {
      // MODO CLARO: Botón con fondo crema y texto naranja suave para todos
      return InkWell(
        onTap: () {
          final cleanId = orderId.replaceAll('#', '');
          context.push('/order-detail/$cleanId');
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
              Text('Ver detalle',
                  style: TextStyle(
                      color: primaryCyan,
                      fontSize: 12,
                      fontWeight: FontWeight.bold)),
              const SizedBox(width: 4),
              Icon(Icons.chevron_right, size: 14, color: primaryCyan),
            ],
          ),
        ),
      );
    }
  }
}
