import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class CatalogScreen extends StatefulWidget {
  final String clientName;

  const CatalogScreen({
    super.key,
    this.clientName = 'Distribuidora Sol',
  });

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  // Lista dinámica para simular el estado del carrito
  final List<Map<String, dynamic>> _products = [
    {
      'name': 'Cucurucho Vainilla',
      'price': 2500,
      'qty': 0,
      'image': Icons
          .icecream, // Usamos íconos temporales hasta que tengas imágenes reales
    },
    {
      'name': 'Casata Napolitana',
      'price': 12000,
      'qty': 2,
      'image': Icons.kitchen,
    },
    {
      'name': 'Tarta Almendrada',
      'price': 4500,
      'qty': 0,
      'image': Icons.pie_chart,
    },
    {
      'name': 'Paleta Choco-Dark',
      'price': 1800,
      'qty': 1,
      'image': Icons.icecream_outlined,
    },
    {
      'name': 'Copa Fresa Natural',
      'price': 3200,
      'qty': 0,
      'image': Icons.local_cafe,
    },
    {
      'name': 'Sundae de Caramelo',
      'price': 5900,
      'qty': 0,
      'image': Icons.icecream_rounded,
    },
  ];

  String _selectedCategory = 'Todos';
  final List<String> _categories = ['Todos', 'Helados', 'Casatas', 'Postres'];

  void _incrementQty(int index) {
    setState(() {
      _products[index]['qty']++;
    });
  }

  void _decrementQty(int index) {
    setState(() {
      if (_products[index]['qty'] > 0) {
        _products[index]['qty']--;
      }
    });
  }

  // Cálculos para la barra inferior
  int get _totalItems {
    return _products.fold(0, (sum, item) => sum + (item['qty'] as int));
  }

  int get _totalPrice {
    return _products.fold(0,
        (sum, item) => sum + ((item['qty'] as int) * (item['price'] as int)));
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
    final inputBgColor = isDark ? const Color(0xFF1E2A38) : Colors.white;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16.0),
          child: Icon(Icons.icecream, color: primaryCyan, size: 28),
        ),
        title: Text(
          'Catálogo de\nProductos',
          style: TextStyle(
              color: textColor,
              fontSize: 16,
              fontWeight: FontWeight.bold,
              height: 1.1),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.close, color: textColor),
            onPressed: () => context.pop(),
          ),
        ],
      ),
      body: Column(
        children: [
          // 1. BUSCADOR
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
            child: TextField(
              style: TextStyle(color: textColor),
              decoration: InputDecoration(
                hintText: 'Buscar helados, casatas, postres...',
                hintStyle: TextStyle(color: subtitleColor, fontSize: 14),
                prefixIcon: Icon(Icons.search, color: subtitleColor, size: 20),
                filled: true,
                fillColor: inputBgColor,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide.none),
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),

          // 2. FILTROS DE CATEGORÍA
          SizedBox(
            height: 40,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              itemCount: _categories.length,
              itemBuilder: (context, index) {
                final category = _categories[index];
                final isSelected = category == _selectedCategory;
                return GestureDetector(
                  onTap: () => setState(() => _selectedCategory = category),
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4.0),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? primaryCyan
                          : (isDark ? const Color(0xFF1E2A38) : Colors.white),
                      borderRadius: BorderRadius.circular(20),
                      border: isDark || isSelected
                          ? null
                          : Border.all(color: Colors.grey.shade300),
                    ),
                    child: Center(
                      child: Text(
                        category,
                        style: TextStyle(
                          color: isSelected ? Colors.white : subtitleColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),

          // 3. GRILLA DE PRODUCTOS
          Expanded(
            child: GridView.builder(
              padding:
                  const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.65, // Ajusta la proporción de la tarjeta
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              itemCount: _products.length,
              itemBuilder: (context, index) {
                final product = _products[index];
                return _buildProductCard(
                    product, index, cardColor, textColor, primaryCyan, isDark);
              },
            ),
          ),
        ],
      ),

      // 4. BARRA INFERIOR (CARRITO)
      bottomNavigationBar: _totalItems > 0
          ? Container(
              padding: const EdgeInsets.all(20),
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
                    // Botón Ver Pedido
                    InkWell(
                      onTap: () {
                        context.push('/order-summary');
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 16),
                        decoration: BoxDecoration(
                            color: primaryCyan,
                            borderRadius: BorderRadius.circular(30)),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.shopping_cart_outlined,
                                    color: Colors.white, size: 24),
                                const SizedBox(width: 12),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('$_totalItems PRODUCTOS',
                                        style: const TextStyle(
                                            color: Colors.white70,
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold)),
                                    const Text('Ver Pedido',
                                        style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold)),
                                  ],
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                const Text('Total',
                                    style: TextStyle(
                                        color: Colors.white70, fontSize: 10)),
                                Text('\$${_totalPrice}',
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Botón Cancelar Pedido
                    TextButton(
                      onPressed: () => context.pop(),
                      style: TextButton.styleFrom(
                        backgroundColor: isDark
                            ? const Color(0xFF3A0000)
                            : const Color(0xFFFF0000),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30)),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        minimumSize: const Size(double.infinity, 50),
                      ),
                      child: const Text('Cancelar Pedido',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14)),
                    )
                  ],
                ),
              ),
            )
          : const SizedBox.shrink(), // Ocultar si no hay productos
    );
  }

  // WIDGET DE TARJETA DE PRODUCTO
  Widget _buildProductCard(Map<String, dynamic> product, int index,
      Color cardColor, Color textColor, Color primaryCyan, bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: isDark ? null : Border.all(color: Colors.grey.shade200),
        boxShadow: isDark
            ? []
            : [
                BoxShadow(
                    color: Colors.black.withOpacity(0.02),
                    blurRadius: 10,
                    offset: const Offset(0, 5))
              ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Espacio para la imagen
          Expanded(
            child: Container(
              width: double.infinity,
              color: isDark ? const Color(0xFF1E2A38) : const Color(0xFFE2E8F0),
              child: Icon(product['image'] as IconData,
                  size: 60, color: Colors.grey.shade400),
            ),
          ),
          // Detalles
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product['name'],
                  style: TextStyle(
                      color: textColor,
                      fontSize: 12,
                      fontWeight: FontWeight.bold),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  '\$${product['price']}',
                  style: TextStyle(
                      color: isDark ? primaryCyan : primaryCyan,
                      fontSize: 14,
                      fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),

                // Controles de cantidad
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    InkWell(
                      onTap: () => _decrementQty(index),
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: isDark
                              ? Colors.transparent
                              : Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(Icons.remove,
                            color: isDark ? primaryCyan : Colors.grey.shade600,
                            size: 20),
                      ),
                    ),
                    Text(
                      '${product['qty']}',
                      style: TextStyle(
                          color: textColor,
                          fontSize: 14,
                          fontWeight: FontWeight.bold),
                    ),
                    InkWell(
                      onTap: () => _incrementQty(index),
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                            color: primaryCyan,
                            borderRadius: BorderRadius.circular(8)),
                        child: const Icon(Icons.add,
                            color: Colors.white, size: 20),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
