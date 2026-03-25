import 'package:flutter/material.dart';

class TechnicianInventoryScreen extends StatefulWidget {
  const TechnicianInventoryScreen({super.key});

  @override
  State<TechnicianInventoryScreen> createState() => _TechnicianInventoryScreenState();
}

class _TechnicianInventoryScreenState extends State<TechnicianInventoryScreen> {
  String _searchQuery = '';

  // MOCK DATA: Inventario del vehículo del técnico
  final List<Map<String, dynamic>> _inventory = [
    {'sku': 'REP-1001', 'name': 'Termostato K50', 'qty': 12, 'min': 5, 'category': 'Eléctrico'},
    {'sku': 'REP-2045', 'name': 'Motor Compresor 1/4 HP', 'qty': 2, 'min': 2, 'category': 'Mecánico'},
    {'sku': 'REP-3012', 'name': 'Ventilador Evaporador 220V', 'qty': 5, 'min': 3, 'category': 'Eléctrico'},
    {'sku': 'REP-4401', 'name': 'Gas Refrigerante R134a (Cilindro)', 'qty': 0, 'min': 1, 'category': 'Insumo'},
    {'sku': 'REP-5022', 'name': 'Filtro Deshidratador', 'qty': 18, 'min': 10, 'category': 'Mecánico'},
    {'sku': 'REP-6010', 'name': 'Tira LED Blanca 120cm', 'qty': 8, 'min': 5, 'category': 'Iluminación'},
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final backgroundColor = isDark ? const Color(0xFF09101C) : const Color(0xFFF8F9FA);
    final cardColor = isDark ? const Color(0xFF131B2A) : Colors.white;
    final primaryText = isDark ? Colors.white : const Color(0xFF1E232C);
    final secondaryText = isDark ? Colors.grey.shade400 : Colors.grey.shade600;
    
    final cyanColor = isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8);
    final greenColor = const Color(0xFF10B981);
    final redColor = const Color(0xFFEF4444);
    final orangeColor = const Color(0xFFF59E0B); // Amarillo/Naranja para advertencias

    // Filtrar lista de acuerdo al buscador
    final filteredInventory = _inventory.where((item) {
      final nameLower = item['name'].toString().toLowerCase();
      final skuLower = item['sku'].toString().toLowerCase();
      final searchLower = _searchQuery.toLowerCase();
      return nameLower.contains(searchLower) || skuLower.contains(searchLower);
    }).toList();

    return Scaffold(
      backgroundColor: backgroundColor,
      // SafeArea para que no se superponga con el notch del teléfono
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- CABECERA Y BUSCADOR ---
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Mi Inventario Móvil', style: TextStyle(color: primaryText, fontSize: 24, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text('Consulta las piezas y repuestos disponibles en tu vehículo.', style: TextStyle(color: secondaryText, fontSize: 14)),
                  const SizedBox(height: 24),
                  
                  // Buscador
                  TextField(
                    onChanged: (value) => setState(() => _searchQuery = value),
                    style: TextStyle(color: primaryText, fontSize: 14),
                    decoration: InputDecoration(
                      hintText: 'Buscar por nombre o SKU...',
                      hintStyle: TextStyle(color: secondaryText),
                      prefixIcon: Icon(Icons.search, color: cyanColor),
                      filled: true,
                      fillColor: cardColor,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade300)),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade300)),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: cyanColor)),
                    ),
                  ),
                ],
              ),
            ),

            // --- LISTADO DE REPUESTOS ---
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
                itemCount: filteredInventory.length,
                itemBuilder: (context, index) {
                  final item = filteredInventory[index];
                  final int qty = item['qty'];
                  final int min = item['min'];
                  
                  // Lógica de colores según el stock
                  Color stockColor;
                  String stockText;
                  IconData stockIcon;

                  if (qty == 0) {
                    stockColor = redColor;
                    stockText = 'AGOTADO';
                    stockIcon = Icons.error_outline;
                  } else if (qty <= min) {
                    stockColor = orangeColor;
                    stockText = 'BAJO STOCK';
                    stockIcon = Icons.warning_amber_rounded;
                  } else {
                    stockColor = greenColor;
                    stockText = 'DISPONIBLE';
                    stockIcon = Icons.check_circle_outline;
                  }

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade200),
                      boxShadow: isDark ? [] : [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 8, offset: const Offset(0, 4))],
                    ),
                    child: Row(
                      children: [
                        // Icono de categoría
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(color: cyanColor.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                          child: Icon(
                            item['category'] == 'Eléctrico' ? Icons.electrical_services 
                            : item['category'] == 'Iluminación' ? Icons.lightbulb_outline 
                            : Icons.settings_applications, 
                            color: cyanColor, 
                            size: 24
                          ),
                        ),
                        const SizedBox(width: 16),
                        
                        // Información del repuesto
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item['name'], style: TextStyle(color: primaryText, fontSize: 14, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 4),
                              Text('SKU: ${item['sku']}', style: TextStyle(color: secondaryText, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Icon(stockIcon, color: stockColor, size: 14),
                                  const SizedBox(width: 4),
                                  Text(stockText, style: TextStyle(color: stockColor, fontSize: 10, fontWeight: FontWeight.bold)),
                                ],
                              ),
                            ],
                          ),
                        ),
                        
                        // Cantidad
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text('Cant.', style: TextStyle(color: secondaryText, fontSize: 11)),
                            const SizedBox(height: 2),
                            Text(
                              qty.toString(), 
                              style: TextStyle(
                                color: qty == 0 ? redColor : primaryText, 
                                fontSize: 24, 
                                fontWeight: FontWeight.bold
                              )
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

            // --- BOTÓN FLOTANTE INFERIOR (Solicitar Repuestos) ---
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: backgroundColor,
                border: Border(top: BorderSide(color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade200)),
              ),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton.icon(
                  onPressed: () {
                    // TODO: Abrir formulario para pedir repuestos a bodega
                  },
                  icon: Icon(Icons.add_shopping_cart, color: cyanColor, size: 20),
                  label: Text('Solicitar Repuestos a Bodega', style: TextStyle(color: cyanColor, fontWeight: FontWeight.bold)),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: cyanColor, width: 1.5),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}