import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class OrderDetailScreen extends StatelessWidget {
  final String orderId;

  const OrderDetailScreen({
    super.key,
    required this.orderId,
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
    final successColor = const Color(0xFF10B981);

    // SIMULACIÓN DE BASE DE DATOS:
    // Aquí a futuro usarás Riverpod para buscar el pedido usando widget.orderId
    final Map<String, dynamic> orderData = {
      'id': orderId,
      'status': 'Entregado',
      'statusMessage':
          'El repartidor entregó tu pedido el 15 de Octubre a las 14:30',
      'date': '24 de Octubre, 2023',
      'delivery': {
        'name': 'Juan Pérez',
        'address': 'Calle las Flores 123, Depto 402',
        'city': 'Santiago, Chile',
      },
      'products': [
        {
          'name': 'Paleta de Fresa Cream',
          'qty': 2,
          'unitPrice': 2500,
          'totalPrice': 5000,
          'imageColor': const Color(0xFF7A1B29), // Simula la imagen
        },
        {
          'name': 'Casata Triple Chocolate (1L)',
          'qty': 1,
          'unitPrice': 6500,
          'totalPrice': 6500,
          'imageColor': const Color(0xFFE8D3C3), // Simula la imagen
        },
      ],
      'paymentMethod': 'Visa **** 4412',
      'subtotal': 11500,
      'shipping': 1500,
      'taxes': 2470,
      'total': 15470,
    };

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back,
              color: isDark ? Colors.white : const Color(0xFF1E232C)),
          onPressed: () => context.pop(),
        ),
        title: Text(
          'Detalle del Pedido',
          style: TextStyle(
              color: textColor, fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. TARJETA DE ESTADO
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(16),
                border: isDark
                    ? Border.all(color: Colors.white.withOpacity(0.05))
                    : Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Text('Estado: ',
                              style: TextStyle(
                                  color: textColor,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14)),
                          Text(orderData['status'],
                              style: TextStyle(
                                  color: primaryCyan,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14)),
                        ],
                      ),
                      Icon(Icons.check_circle_outline,
                          color: successColor, size: 20),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Barra de progreso naranja
                  Container(
                    height: 6,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: primaryCyan,
                      borderRadius: BorderRadius.circular(3),
                      boxShadow: isDark
                          ? [
                              BoxShadow(
                                  color: primaryCyan.withOpacity(0.4),
                                  blurRadius: 8)
                            ]
                          : [],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    orderData['statusMessage'],
                    style: TextStyle(
                        color: subtitleColor, fontSize: 12, height: 1.4),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // 2. INFO DEL PEDIDO
            _buildInfoRow('ID del Pedido', orderData['id'], textColor,
                isDark ? primaryCyan : textColor, isDark),
            const SizedBox(height: 16),
            _buildInfoRow(
                'Fecha', orderData['date'], textColor, textColor, isDark),
            const SizedBox(height: 32),

            // 3. RESUMEN DE ENTREGA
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
                Text('Resumen de Entrega',
                    style: TextStyle(
                        color: textColor,
                        fontSize: 16,
                        fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color:
                    isDark ? const Color(0xFF1A2232) : const Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.location_on_outlined,
                      color: isDark ? primaryCyan : primaryCyan, size: 24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(orderData['delivery']['name'],
                            style: TextStyle(
                                color: textColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 14)),
                        const SizedBox(height: 4),
                        Text(orderData['delivery']['address'],
                            style:
                                TextStyle(color: subtitleColor, fontSize: 12)),
                        Text(orderData['delivery']['city'],
                            style:
                                TextStyle(color: subtitleColor, fontSize: 12)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // 4. PRODUCTOS
            Text('Productos',
                style: TextStyle(
                    color: textColor,
                    fontSize: 16,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            ...List.generate(orderData['products'].length, (index) {
              final product = orderData['products'][index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 16.0),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color:
                        isDark ? const Color(0xFF131B2A) : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      // Imagen simulada
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: product['imageColor'],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child:
                            const Icon(Icons.icecream, color: Colors.white54),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(product['name'],
                                style: TextStyle(
                                    color: textColor,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13)),
                            const SizedBox(height: 4),
                            Text(
                                'Cantidad: ${product['qty']} x \$${product['unitPrice']}',
                                style: TextStyle(
                                    color: subtitleColor, fontSize: 11)),
                            const SizedBox(height: 4),
                            Text('\$${product['totalPrice']}',
                                style: TextStyle(
                                    color: primaryCyan,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: 24),

            // 5. MÉTODO DE PAGO
            Container(
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                border: Border.symmetric(
                    horizontal: BorderSide(
                        color: isDark
                            ? Colors.white.withOpacity(0.05)
                            : Colors.grey.shade200,
                        style: BorderStyle.solid)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Método de pago',
                      style: TextStyle(color: subtitleColor, fontSize: 13)),
                  Row(
                    children: [
                      Icon(Icons.credit_card,
                          color: isDark ? primaryCyan : subtitleColor,
                          size: 18),
                      const SizedBox(width: 8),
                      Text(orderData['paymentMethod'],
                          style: TextStyle(
                              color: textColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 13)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // 6. RESUMEN DE COSTOS
            _buildCostRow('Subtotal', '\$${orderData['subtotal']}',
                subtitleColor, textColor),
            const SizedBox(height: 12),
            _buildCostRow('Envío', '\$${orderData['shipping']}', subtitleColor,
                textColor),
            const SizedBox(height: 12),
            _buildCostRow('Impuestos (19%)', '\$${orderData['taxes']}',
                subtitleColor, textColor),
            const SizedBox(height: 16),
            Divider(
                color: isDark
                    ? Colors.white.withOpacity(0.05)
                    : Colors.grey.shade200),
            const SizedBox(height: 16),
            _buildCostRow(
                'Total', '\$${orderData['total']}', textColor, primaryCyan,
                isBold: true, fontSize: 18),
            const SizedBox(height: 40),

            // 7. BOTÓN VOLVER
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton.icon(
                onPressed: () => context.pop(),
                icon: const Icon(Icons.history, color: Colors.white, size: 20),
                label: const Text('Volver al historial',
                    style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryCyan,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  elevation: 0,
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  // Helpers visuales
  Widget _buildInfoRow(String label, String value, Color labelColor,
      Color valueColor, bool isDark) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(color: labelColor, fontSize: 13)),
        Text(value,
            style: TextStyle(
                color: valueColor, fontWeight: FontWeight.bold, fontSize: 13)),
      ],
    );
  }

  Widget _buildCostRow(
      String label, String value, Color labelColor, Color valueColor,
      {bool isBold = false, double fontSize = 13}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: TextStyle(
                color: labelColor,
                fontSize: fontSize,
                fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
        Text(value,
            style: TextStyle(
                color: valueColor,
                fontWeight: FontWeight.bold,
                fontSize: fontSize)),
      ],
    );
  }
}
