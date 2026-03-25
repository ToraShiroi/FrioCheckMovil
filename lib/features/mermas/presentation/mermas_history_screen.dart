import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class MermasHistoryScreen extends StatelessWidget {
  final String clientName;

  const MermasHistoryScreen({
    super.key,
    this.clientName = 'Distribuidora Sol', // Actualizado al cliente correcto
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Paleta de colores FrioCheck
    final backgroundColor = isDark ? const Color(0xFF09101C) : const Color(0xFFF8F9FA);
    final cardColor = isDark ? const Color(0xFF131B2A) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF1E232C);
    final subtitleColor = isDark ? Colors.grey.shade400 : const Color(0xFF5A5A5A);
    final orangeColor = const Color(0xFFE85D04);
    final darkOrangeBtn = const Color(0xFFB54500); // Naranja oscuro para botones
    final totalContainerColor = isDark ? const Color(0xFF2A1C14) : const Color(0xFFFDECE3);
    final inputBgColor = isDark ? const Color(0xFF1E2A38) : const Color(0xFFEFEFEF);

    // Datos simulados
    final List<Map<String, dynamic>> mermasData = [
      {
        'title': 'Helado Chocolate 1L',
        'date': '24 Oct, 2023',
        'reason': 'Vencimiento',
        'highlight': true,
      },
      {
        'title': 'Paleta de Fresa Artesanal',
        'date': '22 Oct, 2023',
        'reason': 'Pérdida de Frío',
        'highlight': false,
      },
      {
        'title': 'Cono de Vainilla Pack x6',
        'date': '15 Oct, 2023',
        'reason': 'Vencimiento',
        'highlight': false,
      },
      {
        'title': 'Casata Napolitana 2L',
        'date': '12 Oct, 2023',
        'reason': 'Cadena de Frío',
        'highlight': false,
      },
    ];

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: orangeColor),
          onPressed: () => context.pop(),
        ),
        title: Text(
          'Historial de Mermas', // Título corregido
          style: TextStyle(color: orangeColor, fontSize: 18, fontWeight: FontWeight.bold),
        ),
        centerTitle: false,
      ),
      body: Stack(
        children: [
          // MARCA DE AGUA (OPCIONAL, como se ve en el fondo de tu diseño)
          Positioned(
            bottom: -20,
            left: -20,
            right: -20,
            child: Text(
              'HISTORIAL',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 80,
                fontWeight: FontWeight.w900,
                color: isDark ? Colors.white.withOpacity(0.02) : orangeColor.withOpacity(0.05),
              ),
            ),
          ),

          // CONTENIDO PRINCIPAL
          SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // CABECERA DEL CLIENTE
                Text('HISTORIAL DE CLIENTE', style: TextStyle(color: subtitleColor, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                const SizedBox(height: 4),
                Text(clientName, style: TextStyle(color: textColor, fontSize: 28, fontWeight: FontWeight.bold, height: 1.1)),
                const SizedBox(height: 16),

                // TARJETA TOTAL REGISTROS
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  decoration: BoxDecoration(
                    color: totalContainerColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('TOTAL REGISTROS', style: TextStyle(color: isDark ? Colors.grey.shade400 : Colors.black54, fontSize: 10, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text('24 Mermas', style: TextStyle(color: textColor, fontSize: 20, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // BUSCADOR CON BOTÓN FILTRAR
                Container(
                  padding: const EdgeInsets.only(left: 16, right: 8, top: 6, bottom: 6),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(30),
                    border: isDark ? Border.all(color: Colors.white.withOpacity(0.05)) : null,
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.search, color: subtitleColor, size: 20),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          style: TextStyle(color: textColor, fontSize: 14),
                          decoration: InputDecoration(
                            hintText: 'Buscar producto o f',
                            hintStyle: TextStyle(color: subtitleColor, fontSize: 14),
                            border: InputBorder.none,
                            isDense: true,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        decoration: BoxDecoration(
                          color: darkOrangeBtn,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text('Filtrar', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                      )
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // FILTROS RÁPIDOS
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: inputBgColor,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.calendar_today, color: textColor, size: 14),
                            const SizedBox(width: 8),
                            Text('Este Mes', style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 13)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: inputBgColor,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.filter_list, color: textColor, size: 20),
                    )
                  ],
                ),
                const SizedBox(height: 24),

                // LISTA DE MERMAS
                ...mermasData.map((merma) {
                  return Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(16),
                      border: isDark ? Border.all(color: Colors.white.withOpacity(0.05)) : null,
                      boxShadow: !isDark ? [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))] : [],
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: IntrinsicHeight(
                      child: Row(
                        children: [
                          if (merma['highlight'])
                            Container(width: 4, color: darkOrangeBtn)
                          else
                            const SizedBox(width: 4),
                          
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Column(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: inputBgColor,
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: Icon(Icons.icecream, color: darkOrangeBtn, size: 24),
                                      ),
                                      const SizedBox(height: 12),
                                      Container(
                                        padding: const EdgeInsets.all(6),
                                        decoration: BoxDecoration(color: inputBgColor, shape: BoxShape.circle),
                                        child: Icon(Icons.chevron_right, color: subtitleColor, size: 16),
                                      )
                                    ],
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const SizedBox(height: 4),
                                        Text(
                                          merma['title'],
                                          style: TextStyle(color: textColor, fontSize: 16, fontWeight: FontWeight.bold, height: 1.2),
                                        ),
                                        const SizedBox(height: 12),
                                        Row(
                                          children: [
                                            Icon(Icons.calendar_today, color: subtitleColor, size: 10),
                                            const SizedBox(width: 4),
                                            Text(merma['date'], style: TextStyle(color: subtitleColor, fontSize: 11)),
                                            const SizedBox(width: 8),
                                            Container(width: 4, height: 4, decoration: BoxDecoration(color: totalContainerColor, shape: BoxShape.circle)),
                                            const SizedBox(width: 8),
                                            Expanded(child: Text(merma['reason'], style: TextStyle(color: subtitleColor, fontSize: 11), maxLines: 1, overflow: TextOverflow.ellipsis)),
                                          ],
                                        )
                                      ],
                                    ),
                                  )
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 100),
              ],
            ),
          ),
        ],
      ),
      
      // BOTÓN FLOTANTE INFERIOR
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        decoration: BoxDecoration(
          color: backgroundColor,
          border: Border(top: BorderSide(color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade200)),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('¿Necesitas reportar una nueva merma?', style: TextStyle(color: textColor, fontSize: 12)),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton.icon(
                  onPressed: () {
                    context.push('/mermas/new');
                  },
                  icon: const Icon(Icons.add_circle, color: Colors.white),
                  label: const Text('Nuevo Reporte de Merma', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: darkOrangeBtn,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}