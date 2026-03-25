import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class MermasManagementScreen extends StatelessWidget {
  // Puedes pasar el nombre del cliente como parámetro más adelante
  final String clientName; 
  
  const MermasManagementScreen({
    super.key, 
    this.clientName = 'Distribuidora Sol', // Valor por defecto para pruebas
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    // Paleta de colores FrioCheck / Mockup
    final backgroundColor = isDark ? const Color(0xFF09101C) : const Color(0xFFF8F9FA);
    final orangeColor = const Color(0xFFE85D04);
    final darkOrangeBorder = const Color(0xFF9E3600); // Borde oscuro de las tarjetas
    final textColor = isDark ? Colors.white : const Color(0xFF1E232C);
    final subtitleColor = isDark ? Colors.grey.shade400 : const Color(0xFF5A5A5A);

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
          'Gestión de Mermas',
          style: TextStyle(color: orangeColor, fontSize: 22, fontWeight: FontWeight.bold),
        ),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            // 1. TARJETA DE CLIENTE ACTUAL
            Container(
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF131B2A) : const Color(0xFFF2F2F2),
                borderRadius: BorderRadius.circular(12),
              ),
              clipBehavior: Clip.antiAlias,
              child: IntrinsicHeight(
                child: Row(
                  children: [
                    Container(width: 6, color: darkOrangeBorder),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 24.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'CLIENTE ACTUAL',
                              style: TextStyle(color: subtitleColor, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.5),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              clientName,
                              style: TextStyle(color: textColor, fontSize: 24, fontWeight: FontWeight.bold, height: 1.2),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Icon(Icons.location_on, color: darkOrangeBorder, size: 16),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    'Sucursal Norte, Sector 4',
                                    style: TextStyle(color: subtitleColor, fontSize: 13),
                                  ),
                                ),
                              ],
                            )
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // 2. BOTÓN: REPORTAR NUEVA MERMA
            Container(
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1A2232) : Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: isDark ? [] : [
                  BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 15, offset: const Offset(0, 8))
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () {
                    // --- NAVEGACIÓN A NUEVO REPORTE ---
                    context.push('/mermas/new');
                  },
                  child: IntrinsicHeight(
                    child: Row(
                      children: [
                        Container(width: 6, color: darkOrangeBorder),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 32.0, horizontal: 24.0),
                            child: Column(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: darkOrangeBorder,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.add, color: Colors.white, size: 32),
                                ),
                                const SizedBox(height: 20),
                                Text(
                                  'Reportar Nueva Merma',
                                  style: TextStyle(color: textColor, fontSize: 18, fontWeight: FontWeight.bold),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 8),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                                  child: Text(
                                    'Inicia un nuevo registro de producto dañado o vencido.',
                                    style: TextStyle(color: subtitleColor, fontSize: 13, height: 1.4),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // 3. BOTÓN: VER HISTORIAL DE MERMAS
            Container(
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF131B2A) : const Color(0xFFF5F5F5),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () {
                    // --- NAVEGACIÓN A HISTORIAL ---
                    context.push('/mermas/history');
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 32.0, horizontal: 24.0),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFF1E2A38) : const Color(0xFFE0E0E0),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.history, 
                            color: isDark ? Colors.grey.shade400 : const Color(0xFF5A5A5A), 
                            size: 32
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          'Ver Historial de Mermas',
                          style: TextStyle(color: textColor, fontSize: 18, fontWeight: FontWeight.bold),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          child: Text(
                            'Consulta reportes anteriores de esta sucursal.',
                            style: TextStyle(color: subtitleColor, fontSize: 13, height: 1.4),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ),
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