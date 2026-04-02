import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class RetailerOrdersScreen extends StatelessWidget {
  const RetailerOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final backgroundColor =
        isDark ? const Color(0xFF09101C) : const Color(0xFFF8F9FA);
    final cardColor = isDark ? const Color(0xFF131B2A) : Colors.white;
    final primaryText = isDark ? Colors.white : const Color(0xFF1E232C);
    final secondaryText = isDark ? Colors.grey.shade400 : Colors.grey.shade600;

    final primaryCyan =
        isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8);
    final greenColor = const Color(0xFF10B981);

    // MOCK DATA: Historial de pedidos
    final List<Map<String, dynamic>> activeOrders = [
      {
        'id': 'ORD-7721',
        'date': '23 Mar 2026',
        'status': 'EN CAMINO',
        'items': 12,
        'total': 45000,
      }
    ];

    final List<Map<String, dynamic>> pastOrders = [
      {
        'id': 'ORD-7650',
        'date': '10 Mar 2026',
        'status': 'ENTREGADO',
        'items': 8,
        'total': 32500,
      },
      {
        'id': 'ORD-7512',
        'date': '25 Feb 2026',
        'status': 'ENTREGADO',
        'items': 15,
        'total': 68000,
      }
    ];

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading:
            false, // Sin flecha de atrás porque está en el menú inferior
        title: Text('Mis Pedidos',
            style: TextStyle(
                color: primaryText, fontSize: 20, fontWeight: FontWeight.bold)),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- PEDIDOS EN CURSO ---
            if (activeOrders.isNotEmpty) ...[
              Text('PEDIDO EN CURSO',
                  style: TextStyle(
                      color: primaryCyan,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5)),
              const SizedBox(height: 16),
              ...activeOrders.map((order) => _buildOrderCard(context, order,
                  primaryCyan, cardColor, primaryText, secondaryText, isDark)),
              const SizedBox(height: 32),
            ],

            // --- HISTORIAL ---
            Text('HISTORIAL DE COMPRAS',
                style: TextStyle(
                    color: secondaryText,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5)),
            const SizedBox(height: 16),
            ...pastOrders.map((order) => _buildOrderCard(context, order,
                greenColor, cardColor, primaryText, secondaryText, isDark)),

            const SizedBox(
                height:
                    80), // Espacio extra para que no lo tape la barra inferior
          ],
        ),
      ),
    );
  }

  Widget _buildOrderCard(
      BuildContext context,
      Map<String, dynamic> order,
      Color statusColor,
      Color cardColor,
      Color primaryText,
      Color secondaryText,
      bool isDark) {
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
              Text('Pedido #${order['id']}',
                  style: TextStyle(
                      color: primaryText,
                      fontSize: 16,
                      fontWeight: FontWeight.bold)),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(order['status'],
                    style: TextStyle(
                        color: statusColor,
                        fontSize: 10,
                        fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Icon(Icons.calendar_today_outlined,
                  color: secondaryText, size: 16),
              const SizedBox(width: 8),
              Text(order['date'],
                  style: TextStyle(color: secondaryText, fontSize: 13)),
              const SizedBox(width: 16),
              Icon(Icons.inventory_2_outlined, color: secondaryText, size: 16),
              const SizedBox(width: 8),
              Text('${order['items']} productos',
                  style: TextStyle(color: secondaryText, fontSize: 13)),
            ],
          ),
          const SizedBox(height: 20),
          const Divider(height: 1),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Total',
                      style: TextStyle(color: secondaryText, fontSize: 11)),
                  Text('\$${order['total']}',
                      style: TextStyle(
                          color: primaryText,
                          fontSize: 18,
                          fontWeight: FontWeight.bold)),
                ],
              ),
              OutlinedButton(
                // Esto llevará al detalle del pedido (lo haremos a continuación)
                onPressed: () => context.push('/order-detail/${order['id']}'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: isDark
                      ? const Color(0xFF00E5FF)
                      : const Color(0xFF00B4D8),
                  side: BorderSide(
                      color: isDark
                          ? const Color(0xFF00E5FF)
                          : const Color(0xFF00B4D8)),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Ver Detalle',
                    style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          )
        ],
      ),
    );
  }
}
