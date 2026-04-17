import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'technician_visit_provider.dart';
import 'package:FrioCheck/features/shared/presentation/widgets/app_dashboard_widgets.dart';
import 'package:FrioCheck/features/shared/domain/route_stop_model.dart';

class TechnicianDailyRouteScreen extends ConsumerStatefulWidget {
  const TechnicianDailyRouteScreen({super.key});

  @override
  ConsumerState<TechnicianDailyRouteScreen> createState() =>
      _TechnicianDailyRouteScreenState();
}

class _TechnicianDailyRouteScreenState
    extends ConsumerState<TechnicianDailyRouteScreen> {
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
    
    final primaryCyan = isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8);
    final cardColor = isDark ? const Color(0xFF131B2A) : Colors.white;
    final primaryText = isDark ? Colors.white : const Color(0xFF1E232C);
    final secondaryText = isDark ? Colors.grey.shade400 : Colors.grey.shade600;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF09101C) : const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text('Ruta del Día'),
        actions: [
          IconButton(
            icon: const Icon(Icons.map_outlined),
            onPressed: () => context.push('/technician-map'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: combinedAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.red),
              const SizedBox(height: 16),
              Text('Error al cargar la ruta: $err'),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => ref.refresh(combinedTechnicianDataProvider),
                child: const Text('Reintentar'),
              ),
            ],
          ),
        ),
        data: (allData) {
          final filtered = allData.where((stop) {
            final q = _searchQuery.toLowerCase();
            return stop.name.toLowerCase().contains(q) ||
                   stop.address.toLowerCase().contains(q);
          }).toList();

          final pendingTickets = filtered.where((t) => t.type != RouteStopType.visit && t.status != RouteStopStatus.completed).toList();
          final completedTickets = filtered.where((t) => t.status == RouteStopStatus.completed).toList();
          final sectors = filtered.where((t) => t.type == RouteStopType.visit && t.status != RouteStopStatus.completed).toList();

          // UNIFICACIÓN DE CONTADORES: Todas las paradas (Tickets + Sectores)
          int totales = allData.length;
          int completadosCount = allData.where((t) => t.status == RouteStopStatus.completed).length;
          
          double progress = totales > 0 ? completadosCount / totales : 0.0;

          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. TARJETA DE PROGRESO (PARIDAD 1:1 CON VENDEDOR)
                _buildProgressCard(isDark, cardColor, secondaryText, primaryText, primaryCyan, completadosCount, totales, progress, pendingTickets.length),
                const SizedBox(height: 28),

                // 2. BUSCADOR
                _buildSearchBar(isDark, cardColor, secondaryText),
                const SizedBox(height: 32),

                // 3. SECCIONES DE TAREAS
                if (pendingTickets.isNotEmpty) ...[
                  _buildSectionHeader('TICKETS PENDIENTES', pendingTickets.length, primaryCyan),
                  const SizedBox(height: 12),
                  ...pendingTickets.map((item) => _buildVisitCard(context, item, isDark, cardColor, primaryText, secondaryText, primaryCyan)),
                  const SizedBox(height: 24),
                ],

                if (sectors.isNotEmpty) ...[
                  _buildSectionHeader('LOCALES EN TU ZONA', sectors.length, Colors.blueAccent),
                  const SizedBox(height: 12),
                  ...sectors.map((item) => _buildVisitCard(context, item, isDark, cardColor, primaryText, secondaryText, Colors.blueAccent)),
                  const SizedBox(height: 24),
                ],

                if (completedTickets.isNotEmpty) ...[
                  _buildSectionHeader('TRABAJOS COMPLETADOS', completedTickets.length, Colors.green),
                  const SizedBox(height: 12),
                  ...completedTickets.map((item) => _buildVisitCard(context, item, isDark, cardColor, primaryText, secondaryText, Colors.green)),
                ],

                if (filtered.isEmpty)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(40.0),
                      child: Column(
                        children: [
                          Icon(Icons.search_off, size: 64, color: secondaryText.withOpacity(0.5)),
                          const SizedBox(height: 16),
                          Text('No se encontraron locales o tickets', style: TextStyle(color: secondaryText)),
                        ],
                      ),
                    ),
                  ),

                const SizedBox(height: 40),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 1, // Siempre en rura
        onTap: (index) {
          if (index == 0) context.go('/technician-dashboard');
          if (index == 2) context.go('/technician-inventory');
        },
        selectedItemColor: primaryCyan,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined), label: 'INICIO'),
          BottomNavigationBarItem(icon: Icon(Icons.route), label: 'RUTA'),
          BottomNavigationBarItem(icon: Icon(Icons.handyman_outlined), label: 'REPUESTOS'),
        ],
      ),
    );
  }

  Widget _buildProgressCard(bool isDark, Color cardColor, Color secondaryText, Color primaryText, Color primaryCyan, int visitados, int total, double progress, int pendientes) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade200),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(isDark ? 0.2 : 0.05), blurRadius: 20, offset: const Offset(0, 10))
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Progreso del Día', style: TextStyle(color: secondaryText, fontSize: 13, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 4),
                  Text('$visitados de $total paradas', style: TextStyle(color: primaryText, fontSize: 20, fontWeight: FontWeight.bold)),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: primaryCyan.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                child: Text('${(progress * 100).toInt()}%', style: TextStyle(color: primaryCyan, fontWeight: FontWeight.bold, fontSize: 13)),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade100,
              valueColor: AlwaysStoppedAnimation<Color>(primaryCyan),
              minHeight: 10,
            ),
          ),
          if (pendientes > 0) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                Icon(Icons.info_outline, size: 14, color: secondaryText),
                const SizedBox(width: 6),
                Text('Tienes $pendientes tickets técnicos por atender', style: TextStyle(color: secondaryText, fontSize: 12)),
              ],
            ),
          ]
        ],
      ),
    );
  }

  Widget _buildSearchBar(bool isDark, Color cardColor, Color secondaryText) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade200),
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (val) => setState(() => _searchQuery = val),
        decoration: InputDecoration(
          hintText: 'Buscar local o dirección...',
          hintStyle: TextStyle(color: secondaryText.withOpacity(0.7), fontSize: 14),
          icon: Icon(Icons.search, color: secondaryText),
          border: InputBorder.none,
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, int count, Color color) {
    return Row(
      children: [
        Container(width: 4, height: 16, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2))),
        const SizedBox(width: 8),
        Text(title, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
        const Spacer(),
        Text('$count locales', style: TextStyle(fontSize: 10, color: Colors.grey.shade500, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildVisitCard(BuildContext context, RouteStop stop, bool isDark, Color cardColor, Color primaryText, Color secondaryText, Color primaryCyan) {
    final bool isService = stop.type != RouteStopType.visit;
    // Distancia se extrae del rawData o se calcula en el provider si fuera necesario.
    // Por ahora, como quitamos el cálculo dinámico en el provider para limpiar, mostraremos '---' 
    // o el valor que venga en rawData si existe.
    final String distance = stop.rawData?['distance'] ?? '---';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade200),
      ),
      child: InkWell(
        onTap: () => context.push('/technician-map', extra: stop.name),
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: primaryCyan.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                    child: Icon(!isService ? Icons.storefront : Icons.build_circle_outlined, color: primaryCyan, size: 24),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(child: Text(stop.name, style: TextStyle(color: primaryText, fontWeight: FontWeight.bold, fontSize: 16), maxLines: 1, overflow: TextOverflow.ellipsis)),
                            Text(distance, style: TextStyle(color: primaryCyan, fontWeight: FontWeight.bold, fontSize: 13)),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(stop.address, style: TextStyle(color: secondaryText, fontSize: 13), maxLines: 1, overflow: TextOverflow.ellipsis),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade100, borderRadius: BorderRadius.circular(12)),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(!isService ? 'MOTIVO' : 'FALLA REPORTADA', style: TextStyle(color: secondaryText, fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 1)),
                          const SizedBox(height: 4),
                          Text(stop.description ?? 'Detalles de visita', style: TextStyle(color: primaryText, fontSize: 13, fontWeight: FontWeight.w500)),
                        ],
                      ),
                    ),
                    const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: _getStatusColor(stop.status).withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                    child: Text(stop.status.displayName.toUpperCase(), style: TextStyle(color: _getStatusColor(stop.status), fontSize: 9, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getStatusColor(RouteStopStatus status) {
    switch (status) {
      case RouteStopStatus.completed:
        return Colors.green;
      case RouteStopStatus.inProgress:
        return Colors.blueAccent;
      case RouteStopStatus.pending:
        return Colors.orange;
      case RouteStopStatus.failed:
        return Colors.red;
    }
  }
}
