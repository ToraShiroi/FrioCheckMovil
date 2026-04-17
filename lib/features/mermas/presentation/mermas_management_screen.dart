import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:FrioCheck/features/shared/presentation/widgets/app_user_avatar.dart';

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
    final cyanColor = isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: const Text('Gestión de Mermas'),
        actions: [
          AppUserAvatar(),
          const SizedBox(width: 16),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            // 1. TARJETA DE CLIENTE ACTUAL
            Container(
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF131B2A) : Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: isDark ? [] : [
                  BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 4))
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: IntrinsicHeight(
                child: Row(
                  children: [
                    Container(width: 6, color: cyanColor),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 24.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'CLIENTE ACTUAL',
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.5),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              clientName,
                              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, height: 1.2),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Icon(Icons.location_on, color: cyanColor, size: 16),
                                const SizedBox(width: 6),
                                const Expanded(
                                  child: Text(
                                    'Sucursal Norte, Sector 4',
                                    style: TextStyle(fontSize: 13),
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
                        Container(width: 6, color: cyanColor),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 32.0, horizontal: 24.0),
                            child: Column(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: cyanColor,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.add, color: Colors.white, size: 32),
                                ),
                                const SizedBox(height: 20),
                                const Text(
                                  'Reportar Nueva Merma',
                                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 8),
                                const Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 16.0),
                                  child: Text(
                                    'Inicia un nuevo registro de producto dañado o vencido.',
                                    style: TextStyle(fontSize: 13, height: 1.4),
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
                color: isDark ? const Color(0xFF131B2A) : Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: isDark ? [] : [
                  BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 4))
                ],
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
                            color: isDark ? const Color(0xFF1E2A38) : const Color(0xFFF5F5F5),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.history, 
                            color: cyanColor, 
                            size: 32
                          ),
                        ),
                        const SizedBox(height: 20),
                        const Text(
                          'Ver Historial de Mermas',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16.0),
                          child: Text(
                            'Consulta reportes anteriores de esta sucursal.',
                            style: TextStyle(fontSize: 13, height: 1.4),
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
