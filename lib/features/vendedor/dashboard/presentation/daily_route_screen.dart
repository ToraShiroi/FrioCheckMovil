import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../shared/presentation/app_drawer.dart';
import '../../../shared/presentation/seller_bottom_nav.dart';
import '../../../../services/api_service.dart';

class DailyRouteScreen extends StatefulWidget {
  const DailyRouteScreen({super.key});

  @override
  State<DailyRouteScreen> createState() => _DailyRouteScreenState();
}

class _DailyRouteScreenState extends State<DailyRouteScreen> {
  bool _isLoading = true;
  List<Map<String, dynamic>> _pendingVisits = [];
  final List<Map<String, dynamic>> _completedVisits = [];
  final List<Map<String, dynamic>> _outOfRouteVisits = [];

  @override
  void initState() {
    super.initState();
    _cargarRuta();
  }

  Future<void> _cargarRuta() async {
    final locales = await ApiService().obtenerMinoristasMapa();
    
    // Convertimos lo recuperado por el API a pending visits
    final mappedLocales = locales.map((l) {
      return {
        'name': l['name'],
        'address': l['address'],
        'time': 'Sin horario asignado', // No hay info en BD aun
        'status': 'PENDIENTE',
        'lat': l['lat'],
        'lng': l['lng'],
      };
    }).toList();

    if (mounted) {
      setState(() {
        _pendingVisits = mappedLocales;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Colores absolutos garantizados
    final backgroundColor =
        isDark ? const Color(0xFF09101C) : const Color(0xFFF8F9FA);
    final cardColor = isDark ? const Color(0xFF131B2A) : Colors.white;
    final primaryText = isDark ? Colors.white : const Color(0xFF1E232C);
    final secondaryText = isDark ? Colors.grey.shade400 : Colors.grey.shade600;
    final primaryCyan =
        isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8);
    final greenColor = const Color(0xFF10B981);
    final inputBgColor = isDark ? const Color(0xFF1E2A38) : Colors.white;

    int totales = _pendingVisits.length + _completedVisits.length;
    int completados = _completedVisits.length;
    double progress = totales > 0 ? (completados / totales) : 0.0;

    return Scaffold(
      backgroundColor: backgroundColor,
      drawer: const AppDrawer(currentRoute: '/daily-route'),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        leading: Builder(
          builder: (context) => IconButton(
            icon: Icon(Icons.menu_rounded,
                color: isDark ? primaryCyan : const Color(0xFF00B4D8)),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        title: Text('Ruta del Día',
            style: TextStyle(
                color: primaryText, fontSize: 18, fontWeight: FontWeight.bold)),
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
                              color: isDark ? primaryCyan : primaryCyan,
                              fontSize: 12,
                              fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: progress,
                      backgroundColor: isDark
                          ? const Color(0xFF2A3441)
                          : Colors.grey.shade200,
                      valueColor: AlwaysStoppedAnimation<Color>(primaryCyan),
                      minHeight: 8,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text('Te quedan ${_pendingVisits.length} clientes por visitar hoy.',
                      style: TextStyle(color: secondaryText, fontSize: 12)),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // 2. BUSCADOR
            TextField(
              style: TextStyle(color: primaryText, fontSize: 14),
              decoration: InputDecoration(
                hintText: 'Buscar cliente o dirección...',
                hintStyle: TextStyle(color: secondaryText, fontSize: 14),
                prefixIcon: Icon(Icons.search, color: secondaryText, size: 20),
                filled: true,
                fillColor: inputBgColor,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: isDark
                      ? BorderSide.none
                      : BorderSide(color: Colors.grey.shade300),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: isDark
                      ? BorderSide.none
                      : BorderSide(color: Colors.grey.shade300),
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
            const SizedBox(height: 32),

            if (_isLoading)
               Center(
                 child: CircularProgressIndicator(color: primaryCyan),
               )
            else ...[
              // 3. PRÓXIMAS VISITAS
              if (_pendingVisits.isNotEmpty) ...[
                _buildSectionTitle('PRÓXIMAS VISITAS', secondaryText),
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
                  child: Text('No hay clientes asignados en tu ruta de hoy',
                    style: TextStyle(color: secondaryText)),
                ),
            ],

            const SizedBox(height: 40),
          ],
        ),
      ),
      bottomNavigationBar: const SellerBottomNav(
        currentScreen: 'route',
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

    // Coordenadas
    final double? lat = visit['lat'];
    final double? lng = visit['lng'];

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
            // NAVEGACIÓN AL PERFIL SIMPLIFICADO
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
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: isDark
                            ? accentColor.withOpacity(0.15)
                            : accentColor.withOpacity(0.1),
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
                    Row(
                      children: [
                        Text(
                          isCompleted ? 'Ver resumen' : 'Ir al perfil',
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

                    // BOTÓN DEL MAPA (CONECTADO)
                    InkWell(
                      onTap: () {
                        // Si tenemos coordenadas, las enviamos en la ruta al mapa
                        if (lat != null && lng != null) {
                          // Usamos Uri.encodeComponent para que los espacios en el nombre no rompan la URL
                          final encodedName = Uri.encodeComponent(name);
                          context.push(
                              '/customer-map?lat=$lat&lng=$lng&name=$encodedName');
                        } else {
                          // Si por alguna razón no hay coordenadas, abre el mapa genérico
                          context.push('/customer-map');
                        }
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
