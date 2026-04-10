import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'technician_visit_provider.dart';

class TechnicianDailyRouteScreen extends ConsumerStatefulWidget {
  const TechnicianDailyRouteScreen({super.key});

  @override
  ConsumerState<TechnicianDailyRouteScreen> createState() => _TechnicianDailyRouteScreenState();
}

class _TechnicianDailyRouteScreenState extends ConsumerState<TechnicianDailyRouteScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  int _bottomNavIndex = 0; // Para mantener la paridad de la barra inferior

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final combinedAsync = ref.watch(combinedTechnicianDataProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final backgroundColor = isDark ? const Color(0xFF09101C) : const Color(0xFFF8F9FA);
    final primaryCyan = isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8);
    final primaryText = isDark ? Colors.white : const Color(0xFF1E232C);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: primaryCyan),
          onPressed: () => context.pop(),
        ),
        title: Text('Ruta Técnica del Día',
            style: TextStyle(color: primaryText, fontSize: 18, fontWeight: FontWeight.bold)),
      ),
      body: combinedAsync.when(
        loading: () => Center(child: CircularProgressIndicator(color: primaryCyan)),
        error: (err, stack) => _buildErrorState(err.toString(), primaryText, primaryCyan),
        data: (allData) {
          final filtered = allData.where((item) {
            final query = _searchQuery.toLowerCase();
            return item['name'].toString().toLowerCase().contains(query) ||
                   item['issue'].toString().toLowerCase().contains(query);
          }).toList();

          final pendingTickets = filtered.where((t) => t['type'] == 'ticket' && t['status'] != 'COMPLETADO' && t['status'] != 'CLOSED').toList();
          final completedTickets = filtered.where((t) => t['type'] == 'ticket' && (t['status'] == 'COMPLETADO' || t['status'] == 'CLOSED')).toList();
          final sectors = filtered.where((t) => t['type'] == 'sector').toList();

          return _buildBody(context, pendingTickets, completedTickets, sectors, isDark, primaryCyan, primaryText);
        },
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _bottomNavIndex,
        onTap: (index) {
          setState(() => _bottomNavIndex = index);
          if (index == 0) context.go('/technician-dashboard');
          // En una app real esto navegaría a otras secciones del técnico
        },
        selectedItemColor: primaryCyan,
        backgroundColor: isDark ? const Color(0xFF131B2A) : Colors.white,
        selectedFontSize: 10,
        unselectedFontSize: 10,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined), activeIcon: Icon(Icons.home), label: 'INICIO'),
          BottomNavigationBarItem(icon: Icon(Icons.handyman_outlined), activeIcon: Icon(Icons.handyman), label: 'REPUESTOS'),
          BottomNavigationBarItem(icon: Icon(Icons.badge_outlined), activeIcon: Icon(Icons.badge), label: 'CREDENCIAL'),
        ],
      ),
    );
  }

  Widget _buildErrorState(String error, Color primaryText, Color primaryCyan) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.wifi_off_rounded, color: Colors.orange, size: 64),
            const SizedBox(height: 16),
            Text('No se pudo sincronizar la ruta', style: TextStyle(color: primaryText, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('Verifica tu conexión a internet o intenta de nuevo.', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey.shade500)),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => ref.refresh(combinedTechnicianDataProvider),
              style: ElevatedButton.styleFrom(backgroundColor: primaryCyan, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              child: const Text('Reintentar', style: TextStyle(color: Colors.white)),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context, 
    List<Map<String, dynamic>> pending, 
    List<Map<String, dynamic>> completed, 
    List<Map<String, dynamic>> sectors,
    bool isDark, 
    Color primaryCyan, 
    Color primaryText
  ) {
    final secondaryText = isDark ? Colors.grey.shade400 : Colors.grey.shade600;
    final cardColor = isDark ? const Color(0xFF131B2A) : Colors.white;
    final inputBgColor = isDark ? const Color(0xFF1E2A38) : Colors.white;
    final greenColor = const Color(0xFF10B981);
    final blueColor = isDark ? const Color(0xFF00E5FF) : Colors.blue;

    int totales = pending.length + completed.length;
    int completadosCount = completed.length;
    double progress = totales > 0 ? (completadosCount / totales) : 0.0;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. TARJETA DE PROGRESO (PARIDAD 1:1 CON VENDEDOR)
          _buildProgressCard(isDark, cardColor, secondaryText, primaryText, primaryCyan, completadosCount, totales, progress, pending.length),
          const SizedBox(height: 28),

          // 2. BUSCADOR
          TextField(
            controller: _searchController,
            onChanged: (val) => setState(() => _searchQuery = val),
            style: TextStyle(color: primaryText, fontSize: 14),
            decoration: InputDecoration(
              hintText: 'Buscar local o ticket...',
              hintStyle: TextStyle(color: secondaryText, fontSize: 14),
              prefixIcon: Icon(Icons.search, color: secondaryText, size: 20),
              filled: true,
              fillColor: inputBgColor,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: isDark ? BorderSide.none : BorderSide(color: Colors.grey.shade300)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: isDark ? BorderSide.none : BorderSide(color: Colors.grey.shade300)),
              contentPadding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
          const SizedBox(height: 36),

          // 3. PRÓXIMAS VISITAS
          if (pending.isNotEmpty) ...[
            _buildSectionTitle('TICKETS PENDIENTES', secondaryText),
            const SizedBox(height: 8),
            ...pending.map((visit) => _buildVisitCard(context, visit, isDark, primaryCyan, primaryText, secondaryText, cardColor)),
            const SizedBox(height: 28),
          ],

          // 4. LOCALES CERCANOS
          if (sectors.isNotEmpty) ...[
            _buildSectionTitle('LOCALES EN TU ZONA', secondaryText),
            const SizedBox(height: 8),
            ...sectors.map((visit) => _buildVisitCard(context, visit, isDark, blueColor, primaryText, secondaryText, cardColor)),
            const SizedBox(height: 28),
          ],

          // 5. TRABAJOS FINALIZADOS
          if (completed.isNotEmpty) ...[
            _buildSectionTitle('TRABAJOS COMPLETADOS', secondaryText),
            const SizedBox(height: 8),
            ...completed.map((visit) => _buildVisitCard(context, visit, isDark, greenColor, primaryText, secondaryText, cardColor)),
          ],
           
          if (pending.isEmpty && completed.isEmpty && sectors.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 80),
                child: Column(
                  children: [
                    Icon(Icons.map_outlined, color: Colors.grey.shade400, size: 64),
                    const SizedBox(height: 16),
                    Text('No hay visitas cargadas para hoy', style: TextStyle(color: secondaryText, fontSize: 16, fontWeight: FontWeight.w500)),
                    const SizedBox(height: 8),
                    Text('Tu zona está fuera del rango asignado.', style: TextStyle(color: Colors.grey.shade500, fontSize: 13)),
                  ],
                ),
              ),
            ),

          const SizedBox(height: 60),
        ],
      ),
    );
  }

  Widget _buildProgressCard(bool isDark, Color cardColor, Color secondaryText, Color primaryText, Color primaryCyan, int completados, int totales, double progress, int pendientesCount) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade200),
        boxShadow: isDark ? [] : [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15, offset: const Offset(0, 6))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('RESUMEN DE RUTA', style: TextStyle(color: secondaryText, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text('$completados', style: TextStyle(color: primaryText, fontSize: 36, fontWeight: FontWeight.bold)),
                  Text(' / $totales', style: TextStyle(color: secondaryText, fontSize: 20, fontWeight: FontWeight.bold)),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('${totales > 0 ? (progress * 100).toInt() : 0}%', style: TextStyle(color: primaryCyan, fontSize: 24, fontWeight: FontWeight.bold)),
                  Text('COMPLETADO', style: TextStyle(color: primaryCyan, fontSize: 9, fontWeight: FontWeight.bold)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: totales > 0 ? progress : 0.0,
              backgroundColor: isDark ? const Color(0xFF2A3441) : Colors.grey.shade200,
              valueColor: AlwaysStoppedAnimation<Color>(primaryCyan),
              minHeight: 10,
            ),
          ),
          const SizedBox(height: 16),
          Text(totales > 0 ? 'Faltan $pendientesCount puntos de mantenimiento.' : 'Explora la zona para encontrar locales.', style: TextStyle(color: secondaryText, fontSize: 12, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, Color color) {
    return Text(
      title,
      style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.8),
    );
  }

  Widget _buildVisitCard(BuildContext context, Map<String, dynamic> visit, bool isDark, Color accentColor, Color primaryText, Color secondaryText, Color cardColor) {
    final String status = visit['status']?.toString() ?? 'DESCONOCIDO';
    final String name = visit['name']?.toString() ?? 'Local';
    final String address = visit['address']?.toString() ?? 'Sin dirección';
    final String urgency = visit['urgency']?.toString() ?? 'LOW';
    final String issue = visit['issue']?.toString() ?? 'Revisión General';

    final bool isCompleted = status == 'COMPLETADO' || status == 'CLOSED';
    final bool isUrgente = urgency == 'URGENTE' || urgency == 'HIGH';

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade200),
        boxShadow: isDark ? [] : [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 8, offset: const Offset(0, 4))],
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/simple-profile'),
        child: Container(
          decoration: BoxDecoration(border: Border(left: BorderSide(color: accentColor, width: 6.0))),
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Badge de Status e Indicador de Distancia arriba (Layout más alto)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(color: accentColor.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                        child: Text(status, style: TextStyle(color: accentColor, fontSize: 10, fontWeight: FontWeight.bold)),
                      ),
                      if (isUrgente && !isCompleted) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(color: Colors.red.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                          child: const Text('PRIORIDAD ALTA', style: TextStyle(color: Colors.redAccent, fontSize: 10, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ],
                  ),
                  if (visit['distance'] != null && visit['distance'] != '---')
                    Text(visit['distance'], style: TextStyle(color: secondaryText, fontSize: 12, fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 20),
              
              // TÍTULO Y FALLA (STACKED VERTICALLY)
              Text(name, style: TextStyle(color: primaryText, fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              Text(issue, style: TextStyle(color: isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8), fontSize: 14, fontWeight: FontWeight.w600)),
              
              const SizedBox(height: 12),
              
              // DIRECCIÓN
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.location_on_outlined, color: secondaryText, size: 16),
                  const SizedBox(width: 6),
                  Expanded(child: Text(address, style: TextStyle(color: secondaryText, fontSize: 13, height: 1.4))),
                ],
              ),
              
              const SizedBox(height: 24),
              
              // ACCIONES (FOOTER MAS ESPACIADO)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Text(isCompleted ? 'Ver bitácora' : 'Ficha del Cliente', style: TextStyle(color: isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8), fontSize: 14, fontWeight: FontWeight.bold)),
                      const SizedBox(width: 6),
                      Icon(Icons.arrow_forward_rounded, size: 16, color: isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8)),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: isDark ? const Color(0xFF1E2A38) : Colors.grey.shade100, borderRadius: BorderRadius.circular(12)),
                    child: Icon(Icons.map_rounded, color: isDark ? Colors.white : Colors.grey.shade800, size: 20),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
