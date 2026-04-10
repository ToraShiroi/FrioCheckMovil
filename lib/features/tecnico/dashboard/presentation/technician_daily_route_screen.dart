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
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: primaryCyan),
          onPressed: () => context.pop(),
        ),
        title: Text('Ruta Técnica del Día',
            style: TextStyle(color: primaryText, fontSize: 18, fontWeight: FontWeight.bold)),
      ),
      body: combinedAsync.when(
        loading: () => Center(child: CircularProgressIndicator(color: primaryCyan)),
        error: (err, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, color: Colors.red, size: 48),
              const SizedBox(height: 16),
              Text('Error al cargar la ruta: $err', style: TextStyle(color: primaryText)),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => ref.refresh(combinedTechnicianDataProvider),
                child: const Text('Reintentar'),
              )
            ],
          ),
        ),
        data: (allData) {
          // Filtrar por búsqueda
          final filtered = allData.where((item) {
            final query = _searchQuery.toLowerCase();
            return item['name'].toString().toLowerCase().contains(query) ||
                   item['issue'].toString().toLowerCase().contains(query) ||
                   item['id'].toString().toLowerCase().contains(query);
          }).toList();

          final pendingTickets = filtered.where((t) => t['type'] == 'ticket' && t['status'] != 'COMPLETADO' && t['status'] != 'CLOSED').toList();
          final completedTickets = filtered.where((t) => t['type'] == 'ticket' && (t['status'] == 'COMPLETADO' || t['status'] == 'CLOSED')).toList();
          final sectors = filtered.where((t) => t['type'] == 'sector').toList();

          return _buildBody(context, pendingTickets, completedTickets, sectors, isDark, primaryCyan, primaryText);
        },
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
    final blueColor = Colors.blue;

    // Solo contamos tickets para el progreso de la ruta obligatoria
    int totales = pending.length + completed.length;
    int completadosCount = completed.length;
    double progress = totales > 0 ? (completadosCount / totales) : 0.0;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. TARJETA DE PROGRESO (Solo si hay tickets)
          if (totales > 0) ...[
            _buildProgressCard(isDark, cardColor, secondaryText, primaryText, primaryCyan, completadosCount, totales, progress, pending.length),
            const SizedBox(height: 24),
          ],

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

          // 3. PRÓXIMAS VISITAS (TICKETS PENDIENTES)
          if (pending.isNotEmpty) ...[
            _buildSectionTitle('TICKETS PENDIENTES', secondaryText),
            ...pending.map((visit) => _buildVisitCard(context, visit, isDark, primaryCyan, primaryText, secondaryText, cardColor)),
            const SizedBox(height: 24),
          ],

          // 4. LOCALES REGISTRADOS (SECTORES)
          if (sectors.isNotEmpty) ...[
            _buildSectionTitle('TODOS LOS LOCALES (REGISTROS)', secondaryText),
            ...sectors.map((visit) => _buildVisitCard(context, visit, isDark, blueColor, primaryText, secondaryText, cardColor)),
            const SizedBox(height: 24),
          ],

          // 5. COMPLETADOS
          if (completed.isNotEmpty) ...[
            _buildSectionTitle('TRABAJOS COMPLETADOS', secondaryText),
            ...completed.map((visit) => _buildVisitCard(context, visit, isDark, greenColor, primaryText, secondaryText, cardColor)),
            const SizedBox(height: 24),
          ],
           
          if (pending.isEmpty && completed.isEmpty && sectors.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.only(top: 40),
                child: Text('No hay registros cargados',
                  style: TextStyle(color: secondaryText)),
              ),
            ),

          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildProgressCard(bool isDark, Color cardColor, Color secondaryText, Color primaryText, Color primaryCyan, int completados, int totales, double progress, int pendientesCount) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: isDark
            ? Border.all(color: Colors.white.withOpacity(0.05))
            : Border.all(color: Colors.grey.shade200),
        boxShadow: isDark ? [] : [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('PROGRESO DE VISITAS', style: TextStyle(color: secondaryText, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1)),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text('$completados', style: TextStyle(color: primaryText, fontSize: 32, fontWeight: FontWeight.bold)),
                  Text(' / $totales', style: TextStyle(color: secondaryText, fontSize: 18, fontWeight: FontWeight.bold)),
                ],
              ),
              Text('${(progress * 100).toInt()}% Completado', style: TextStyle(color: primaryCyan, fontSize: 12, fontWeight: FontWeight.bold)),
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
          Text('Te quedan $pendientesCount mantenciones de ruta hoy.', style: TextStyle(color: secondaryText, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Text(
        title,
        style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.5),
      ),
    );
  }

  Widget _buildVisitCard(BuildContext context, Map<String, dynamic> visit, bool isDark, Color accentColor, Color primaryText, Color secondaryText, Color cardColor) {
    final String status = visit['status']?.toString() ?? '';
    final String timeStr = visit['time']?.toString() ?? '';
    final String name = visit['name']?.toString() ?? '';
    final String address = visit['address']?.toString() ?? '';
    final String urgency = visit['urgency']?.toString() ?? '';
    final String issue = visit['issue']?.toString() ?? '';
    final String type = visit['type']?.toString() ?? 'ticket';

    final bool isCompleted = status == 'COMPLETADO' || status == 'CLOSED';
    final bool isSector = type == 'sector';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade200, width: 1.0),
        boxShadow: isDark ? [] : [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => context.push('/simple-profile'),
          child: Container(
            decoration: BoxDecoration(border: Border(left: BorderSide(color: accentColor, width: 4.0))),
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(color: accentColor.withOpacity(isDark ? 0.15 : 0.1), borderRadius: BorderRadius.circular(8)),
                          child: Text(status, style: TextStyle(color: accentColor, fontSize: 10, fontWeight: FontWeight.bold)),
                        ),
                        const SizedBox(width: 8),
                        if (!isSector && (urgency == 'URGENTE' || urgency == 'HIGH'))
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                            decoration: BoxDecoration(color: Colors.red.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                            child: const Text('URGENTE', style: TextStyle(color: Colors.redAccent, fontSize: 10, fontWeight: FontWeight.bold)),
                          )
                      ],
                    ),
                    if (timeStr.isNotEmpty)
                      Text(timeStr, style: TextStyle(color: secondaryText, fontSize: 12, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(name, style: TextStyle(color: primaryText, fontSize: 18, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                          Text(issue, style: TextStyle(color: isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8), fontSize: 13, fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                    if (visit['distance'] != null && visit['distance'] != '---')
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: accentColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(visit['distance'], 
                          style: TextStyle(color: accentColor, fontSize: 11, fontWeight: FontWeight.bold)),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.location_on_outlined, color: secondaryText, size: 16),
                    const SizedBox(width: 6),
                    Expanded(child: Text(address, style: TextStyle(color: secondaryText, fontSize: 13, height: 1.3))),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    InkWell(
                      onTap: () => context.push('/simple-profile'),
                      child: Row(
                        children: [
                          Text(isCompleted ? 'Ver bitácora' : 'Perfil del cliente', style: TextStyle(color: isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8), fontSize: 14, fontWeight: FontWeight.bold)),
                          const SizedBox(width: 4),
                          Icon(Icons.arrow_forward, size: 16, color: isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8)),
                        ],
                      ),
                    ),
                    InkWell(
                      onTap: () {
                        final encodedName = Uri.encodeComponent(name);
                        context.push('/technician-map?name=$encodedName');
                      },
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(color: isDark ? const Color(0xFF1E2A38) : Colors.grey.shade100, borderRadius: BorderRadius.circular(10)),
                        child: Icon(Icons.map_outlined, color: isDark ? Colors.white : Colors.grey.shade800, size: 20),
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
