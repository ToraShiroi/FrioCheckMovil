import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class OrderSummaryScreen extends StatefulWidget {
  const OrderSummaryScreen({super.key});

  @override
  State<OrderSummaryScreen> createState() => _OrderSummaryScreenState();
}

class _OrderSummaryScreenState extends State<OrderSummaryScreen> {
  // Datos locales simulados del carrito (lo que el cliente agregó)
  final List<Map<String, dynamic>> _cartItems = [
    {
      'name': 'Paleta de Fresa Cream',
      'price': 2500,
      'qty': 2,
      'imageColor': const Color(0xFF7A1B29),
    },
    {
      'name': 'Casata Triple Chocolate (1L)',
      'price': 6500,
      'qty': 1,
      'imageColor': const Color(0xFFE8D3C3),
    },
  ];

  void _incrementQty(int index) {
    setState(() {
      _cartItems[index]['qty']++;
    });
  }

  void _decrementQty(int index) {
    setState(() {
      if (_cartItems[index]['qty'] > 1) {
        _cartItems[index]['qty']--;
      } else {
        // Si llega a 0, lo eliminamos del carrito local
        _cartItems.removeAt(index);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Paleta de colores FrioCheck
    final backgroundColor =
        isDark ? const Color(0xFF09101C) : const Color(0xFFF8F9FA);
    final cardColor = isDark ? const Color(0xFF131B2A) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF1E232C);
    final subtitleColor =
        isDark ? Colors.grey.shade400 : const Color(0xFF5A5A5A);
    final primaryCyan =
        isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8);

    // Cálculos dinámicos
    double subtotal =
        _cartItems.fold(0, (sum, item) => sum + (item['price'] * item['qty']));
    double shipping = _cartItems.isEmpty ? 0 : 1500; // Envío fijo simulado
    double taxes = subtotal * 0.19; // 19% IVA
    double total = subtotal + shipping + taxes;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon:
              Icon(Icons.arrow_back, color: isDark ? primaryCyan : primaryCyan),
          onPressed: () => context.pop(), // Vuelve al catálogo
        ),
        title: Text(
          'Resumen del Pedido',
          style: TextStyle(
              color: textColor, fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
      body: _cartItems.isEmpty
          ? Center(
              child: Text(
                'Tu pedido está vacío',
                style: TextStyle(color: subtitleColor, fontSize: 16),
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. LISTA DE PRODUCTOS
                  ...List.generate(_cartItems.length, (index) {
                    final item = _cartItems[index];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(16),
                        border: isDark
                            ? Border.all(color: Colors.white.withOpacity(0.05))
                            : Border.all(color: Colors.grey.shade200),
                      ),
                      child: Row(
                        children: [
                          // Imagen simulada
                          Container(
                            width: 70,
                            height: 70,
                            decoration: BoxDecoration(
                              color: item['imageColor'],
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.icecream,
                                color: Colors.white54, size: 30),
                          ),
                          const SizedBox(width: 16),

                          // Detalles y Controles
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item['name'],
                                  style: TextStyle(
                                      color: textColor,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '\$${item['price']}',
                                      style: TextStyle(
                                          color: primaryCyan,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16),
                                    ),

                                    // Controles de Cantidad
                                    Row(
                                      children: [
                                        InkWell(
                                          onTap: () => _decrementQty(index),
                                          child: Container(
                                            padding: const EdgeInsets.all(4),
                                            decoration: BoxDecoration(
                                              color: isDark
                                                  ? const Color(0xFF1E2A38)
                                                  : Colors.grey.shade100,
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                            child: Icon(Icons.remove,
                                                color: isDark
                                                    ? primaryCyan
                                                    : Colors.grey.shade600,
                                                size: 18),
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 12.0),
                                          child: Text(
                                            '${item['qty']}',
                                            style: TextStyle(
                                                color: textColor,
                                                fontSize: 14,
                                                fontWeight: FontWeight.bold),
                                          ),
                                        ),
                                        InkWell(
                                          onTap: () => _incrementQty(index),
                                          child: Container(
                                            padding: const EdgeInsets.all(4),
                                            decoration: BoxDecoration(
                                              color: primaryCyan,
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                            child: const Icon(Icons.add,
                                                color: Colors.white, size: 18),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                  const SizedBox(height: 24),

                  // 2. RESUMEN DE COSTOS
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
                      children: [
                        _buildCostRow(
                            'Subtotal',
                            '\$${subtotal.toStringAsFixed(0)}',
                            subtitleColor,
                            textColor),
                        const SizedBox(height: 12),
                        _buildCostRow(
                            'Envío',
                            '\$${shipping.toStringAsFixed(0)}',
                            subtitleColor,
                            textColor),
                        const SizedBox(height: 12),
                        _buildCostRow(
                            'Impuestos (19%)',
                            '\$${taxes.toStringAsFixed(0)}',
                            subtitleColor,
                            textColor),
                        const SizedBox(height: 16),
                        Divider(
                            color: isDark
                                ? Colors.white.withOpacity(0.05)
                                : Colors.grey.shade200),
                        const SizedBox(height: 16),
                        _buildCostRow('Total', '\$${total.toStringAsFixed(0)}',
                            textColor, primaryCyan,
                            isBold: true, fontSize: 20),
                      ],
                    ),
                  ),
                  const SizedBox(height: 100), // Espacio para botones flotantes
                ],
              ),
            ),

      // 3. BOTONES INFERIORES
      bottomNavigationBar: _cartItems.isEmpty
          ? null
          : Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: backgroundColor,
                border: Border(
                    top: BorderSide(
                        color: isDark
                            ? Colors.white.withOpacity(0.05)
                            : Colors.grey.shade200)),
              ),
              child: SafeArea(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Botón Confirmar Pedido
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton(
                        // --- AQUÍ CONECTAMOS LA FIRMA DIGITAL ---
                        onPressed: () async {
                          // Abrimos la pantalla de firma esperando un true o false
                          final bool? isSigned = await context
                              .push<bool>('/digital-signature', extra: {
                            'title': 'Firma del Pedido',
                            'documentId': 'Orden de Compra'
                          });

                          // Si el cliente firmó y se guardó exitosamente
                          if (isSigned == true && mounted) {
                            // 1. Vaciamos el carrito
                            setState(() {
                              _cartItems.clear();
                            });

                            // 2. Mostramos mensaje de éxito total
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                    'Pedido procesado y firmado correctamente.'),
                                backgroundColor: Color(0xFF10B981),
                              ),
                            );

                            // 3. Devolvemos al vendedor al Perfil del Cliente
                            // Como abrimos Catálogo -> Resumen, hacemos pop dos veces
                            context.pop(); // Cierra esta pantalla (Resumen)
                            context
                                .pop(); // Cierra la pantalla anterior (Catálogo)
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryCyan,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16)),
                        ),
                        child: const Text('Confirmar Pedido',
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 16)),
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Botón Seguir Agregando
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: OutlinedButton(
                        onPressed: () => context
                            .pop(), // <-- Esto te devuelve directo al Catálogo
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: primaryCyan, width: 2),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16)),
                        ),
                        child: Text('Seguir Agregando',
                            style: TextStyle(
                                color: primaryCyan,
                                fontWeight: FontWeight.bold,
                                fontSize: 16)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  // Helper visual para filas de costo
  Widget _buildCostRow(
      String label, String value, Color labelColor, Color valueColor,
      {bool isBold = false, double fontSize = 14}) {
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
