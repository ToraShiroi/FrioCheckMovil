import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class TechnicianDailyRouteScreen extends StatefulWidget {
  const TechnicianDailyRouteScreen({super.key});

  @override
  State<TechnicianDailyRouteScreen> createState() => _TechnicianDailyRouteScreenState();
}

class _TechnicianDailyRouteScreenState extends State<TechnicianDailyRouteScreen> {
  final bool _isLoading = false;
  List<Map<String, dynamic>> _pendingVisits = [];
  List<Map<String, dynamic>> _completedVisits = [];
  final List<Map<String, dynamic>> _outOfRouteVisits = [];

  @override
  void initState() {
    super.initState();
    _cargarRutaLocal();
  }

  void _cargarRutaLocal() {
    // Datos estáticos simulando la ruta del técnico
    final locales = [
      {
        'id': 'ACT-55102',
        'name': 'Supermercado Central',
        'address': 'Av. Recoleta 4500, Huechuraba',
        'issue': 'Falla panel LED',
        'urgency': 'URGENTE',
        'status': 'PENDIENTE',
        'time': '09:00 AM',
        'lat': -33.3820,
        'lng': -70.6400,
      },
      {
        'id': 'ACT-30411',
        'name': 'Almacén Don Tito',
        'address': 'Pedro Fontova 7200, Huechuraba',
        'issue': 'Mantenimiento',
        'urgency': 'PROGRAMADO',
        'status': 'COMPLETADO',
        'time': '11:30 AM',
        'lat': -33.3650,
        'lng': -70.6650,
      },
      {
        'id': 'ACT-11990',
        'name': 'Botillería El Rápido',
        'address': 'Américo Vespucio 1200, Huechuraba',
        'issue': 'Ruido compresor',
        'urgency': 'URGENTE',
        'status': 'PENDIENTE',
        'time': '14:00 PM',
        'lat': -33.3710,
        'lng': -70.6300,
      }
    ];

    setState(() {
      _pendingVisits = locales.where((l) => l['status'] == 'PENDIENTE').toList();
      _completedVisits = locales.where((l) => l['status'] == 'COMPLETADO').toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final backgroundColor = isDark ? const Color(0xFF09101C) : const Color(0xFFF8F9FA);
    final cardColor = isDark ? const Color(0xFF131B2A) : Colors.white;
    final primaryText = isDark ? Colors.white : const Color(0xFF1E232C);
    final secondaryText = isDark ? Colors.grey.shade400 : Colors.grey.shade600;
    
    // Color principal cyan para técnico
    final primaryCyan = isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8);
    final greenColor = const Color(0xFF10B981);
    final inputBgColor = isDark ? const Color(0xFF1E2A38) : Colors.white;

    int totales = _pendingVisits.length + _completedVisits.length;
    int completados = _completedVisits.length;
    double progress = totales > 0 ? (completados / totales) : 0.0;

    return Scaffold(
      backgroundColor: backgroundColor,
      // Se omite AppDrawer y SellerBottomNav para el técnico, usando AppBar clásico con back
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Builder(
          builder: (context) => IconButton(
            icon: Icon(Icons.arrow_back_ios_new, color: primaryCyan),
            onPressed: () => context.pop(),
          ),
        ),
        title: Text('Ruta Técnica del Día',
            style: TextStyle(color: primaryText, fontSize: 18, fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. TARJETA DE PROGRESO
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(16),
                border: isDark
                    ? Border.all(color: Colors.white.withOpacity(0.05))
                    : Border.all(color: Colors.grey.shade200),
                boxShadow: isDark
                    ? []
                    : [
                        BoxShadow(
                            color: Colors.black.withOpacity(0.04),
                            blurRadius: 10,
                            offset: const Offset(0, 4))
                      ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('PROGRESO DE VISITAS',
                      style: TextStyle(
                          color: secondaryText,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1)),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text('$completados',
                              style: TextStyle(
                                  color: primaryText,
                                  fontSize: 32,
                                  fontWeight: FontWeight.bold)),
                          Text(' / $totales',
                              style: TextStyle(
                                  color: secondaryText,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold)),
                        ],
                      ),
                      Text('${(progress * 100).toInt()}% Completado',
                          style: TextStyle(
                              color: primaryCyan,
                              fontSize: 12,
                              fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: progress,
                      backgroundColor: isDark ? const Color(0xFF2A3441) : Colors.grey.shade200,
                      valueColor: AlwaysStoppedAnimation<Color>(primaryCyan),
                      minHeight: 8,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text('Te quedan ${_pendingVisits.length} mantenciones de ruta hoy.',
                      style: TextStyle(color: secondaryText, fontSize: 12)),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // 2. BUSCADOR
            TextField(
              style: TextStyle(color: primaryText, fontSize: 14),
              decoration: InputDecoration(
                hintText: 'Buscar local o ticket...',
                hintStyle: TextStyle(color: secondaryText, fontSize: 14),
                prefixIcon: Icon(Icons.search, color: secondaryText, size: 20),
                filled: true,
                fillColor: inputBgColor,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: isDark ? BorderSide.none : BorderSide(color: Colors.grey.shade300),
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
            const SizedBox(height: 32),

            if (_isLoading)
               Center(child: CircularProgressIndicator(color: primaryCyan))
            else ...[
              // 3. PRÓXIMAS VISITAS
              if (_pendingVisits.isNotEmpty) ...[
                _buildSectionTitle('PRÓXIMAS MANTENCIONES', secondaryText),
                ..._pendingVisits.map((visit) => _buildVisitCard(context, visit,
                    isDark, primaryCyan, primaryText, secondaryText, cardColor)),
                const SizedBox(height: 24),
              ],

              // 4. COMPLETADOS
              if (_completedVisits.isNotEmpty) ...[
                _buildSectionTitle('COMPLETADOS', secondaryText),
                ..._completedVisits.map((visit) => _buildVisitCard(context, visit,
                    isDark, greenColor, primaryText, secondaryText, cardColor)),
                const SizedBox(height: 24),
              ],

              // 5. FUERA DE RUTA
              if (_outOfRouteVisits.isNotEmpty) ...[
                _buildSectionTitle('FUERA DE RUTA', secondaryText),
                ..._outOfRouteVisits.map((visit) => _buildVisitCard(context, visit,
                    isDark, secondaryText, primaryText, secondaryText, cardColor)),
              ],
               
              if (_pendingVisits.isEmpty && _completedVisits.isEmpty)
                Center(
                  child: Text('No hay inspecciones asignadas hoy',
                    style: TextStyle(color: secondaryText)),
                ),
            ],

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  // WIDGETS AUXILIARES
  Widget _buildSectionTitle(String title, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Text(
        title,
        style: TextStyle(
            color: color,
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5),
      ),
    );
  }

  // TARJETA DE VISITA
  Widget _buildVisitCard(
      BuildContext context,
      Map<String, dynamic> visit,
      bool isDark,
      Color accentColor,
      Color primaryText,
      Color secondaryText,
      Color cardColor) {
    final String status = visit['status']?.toString() ?? '';
    final String timeStr = visit['time']?.toString() ?? '';
    final String name = visit['name']?.toString() ?? '';
    final String address = visit['address']?.toString() ?? '';
    final String urgency = visit['urgency']?.toString() ?? '';
    final String issue = visit['issue']?.toString() ?? '';
    final String ticketId = visit['id']?.toString() ?? '';

    final bool isCompleted = status == 'COMPLETADO';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade200,
          width: 1.0,
        ),
        boxShadow: isDark
            ? []
            : [
                BoxShadow(
                    color: Colors.black.withOpacity(0.03),
                    blurRadius: 10,
                    offset: const Offset(0, 4))
              ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            // NAVEGACIÓN A VENTANA SIMPLE (solo datos, no bitácora activa)
            context.push('/simple-profile');
          },
          child: Container(
            decoration: BoxDecoration(
              border: Border(
                left: BorderSide(color: accentColor, width: 4.0),
              ),
            ),
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header (Badge + Hora)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: accentColor.withOpacity(isDark ? 0.15 : 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            status,
                            style: TextStyle(
                                color: accentColor,
                                fontSize: 10,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (urgency == 'URGENTE')
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.red.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text('URGENTE',
                              style: TextStyle(color: Colors.redAccent, fontSize: 10, fontWeight: FontWeight.bold)),
                          )
                      ],
                    ),
                    if (timeStr.isNotEmpty)
                      Text(timeStr,
                          style: TextStyle(
                              color: secondaryText,
                              fontSize: 12,
                              fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 16),

                // Nombre y Dirección
                Text(name,
                    style: TextStyle(
                        color: primaryText,
                        fontSize: 18,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                
                // Tema a reparar (Issue)
                Text(issue,
                    style: TextStyle(
                        color: isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8),
                        fontSize: 13,
                        fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.location_on_outlined,
                        color: secondaryText, size: 16),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        address,
                        style: TextStyle(
                            color: secondaryText, fontSize: 13, height: 1.3),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Footer (Ver resumen y Botón Mapa)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    InkWell(
                      onTap: () {
                        // Dirigir al perfil simple (solo ver datos de contacto)
                        context.push('/simple-profile');
                      },
                      child: Row(
                        children: [
                          Text(
                            isCompleted ? 'Ver bitácora' : 'Perfil del cliente',
                            style: TextStyle(
                                color: isDark
                                    ? const Color(0xFF00E5FF)
                                    : const Color(0xFF00B4D8),
                                fontSize: 14,
                                fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(width: 4),
                          Icon(Icons.arrow_forward,
                              size: 16,
                              color: isDark
                                  ? const Color(0xFF00E5FF)
                                  : const Color(0xFF00B4D8)),
                        ],
                      ),
                    ),

                    // BOTÓN DEL MAPA: Lleva al mapa general del técnico filtrando el local
                    InkWell(
                      onTap: () {
                        // Usamos Uri.encodeComponent para enviar el nombre sin problemas de URL
                        final encodedName = Uri.encodeComponent(name);
                        context.push('/technician-map?name=$encodedName');
                      },
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF1E2A38)
                              : Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(Icons.map_outlined,
                            color: isDark ? Colors.white : Colors.grey.shade800,
                            size: 20),
                      ),
                    ),
                  ],
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
