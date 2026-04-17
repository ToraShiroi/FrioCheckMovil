import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:FrioCheck/features/shared/presentation/app_drawer.dart';
import '../../../../services/api_service.dart';
import 'package:FrioCheck/features/shared/domain/route_stop_model.dart';

class DailyRouteScreen extends StatefulWidget {
  const DailyRouteScreen({super.key});

  @override
  State<DailyRouteScreen> createState() => _DailyRouteScreenState();
}

class _DailyRouteScreenState extends State<DailyRouteScreen> {
  bool _isLoading = true;
  List<RouteStop> _pendingVisits = [];
  final List<RouteStop> _completedVisits = [];

  @override
  void initState() {
    super.initState();
    _cargarRuta();
  }

  Future<void> _cargarRuta() async {
    try {
      final stops = await ApiService().obtenerMinoristasMapa();
      if (mounted) {
        setState(() {
          _pendingVisits = stops.where((s) => s.status != RouteStopStatus.completed).toList();
          _completedVisits.clear();
          _completedVisits.addAll(stops.where((s) => s.status == RouteStopStatus.completed));
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final backgroundColor = isDark ? const Color(0xFF09101C) : const Color(0xFFF8F9FA);
    final cardColor = isDark ? const Color(0xFF131B2A) : Colors.white;
    final primaryText = isDark ? Colors.white : const Color(0xFF1E232C);
    final secondaryText = isDark ? Colors.grey.shade400 : Colors.grey.shade600;
    final primaryCyan = isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8);

    int totales = _pendingVisits.length + _completedVisits.length;
    int completadosCount = _completedVisits.length;
    double progress = totales > 0 ? (completadosCount / totales) : 0.0;

    return Scaffold(
      backgroundColor: backgroundColor,
      drawer: const AppDrawer(currentRoute: '/daily-route'),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Builder(
          builder: (context) => IconButton(
            icon: Icon(Icons.menu_rounded, color: primaryCyan),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        title: Text('Ruta del Día', style: TextStyle(color: primaryText, fontSize: 18, fontWeight: FontWeight.bold)),
      ),
      body: _isLoading 
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   _buildProgressCard(isDark, cardColor, secondaryText, primaryText, primaryCyan, completadosCount, totales, progress),
                   const SizedBox(height: 32),

                   // 2. BUSCADOR SIMPLIFICADO
                   Container(
                     padding: const EdgeInsets.symmetric(horizontal: 16),
                     decoration: BoxDecoration(
                       color: cardColor,
                       borderRadius: BorderRadius.circular(12),
                       border: Border.all(color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade200),
                     ),
                     child: TextField(
                       decoration: InputDecoration(
                         icon: Icon(Icons.search, color: secondaryText, size: 20),
                         hintText: 'Buscar local o dirección...',
                         hintStyle: TextStyle(color: secondaryText, fontSize: 13),
                         border: InputBorder.none,
                       ),
                     ),
                   ),
                   const SizedBox(height: 32),

                   if (_pendingVisits.isNotEmpty) ...[
                     _buildSectionLabel('VISITAS PENDIENTES', _pendingVisits.length, secondaryText),
                     const SizedBox(height: 16),
                     ..._pendingVisits.asMap().entries.map((entry) => 
                       _buildVisitCard(context, entry.value, entry.key, isDark, cardColor, primaryText, secondaryText, primaryCyan, false)),
                   ],

                   if (_completedVisits.isNotEmpty) ...[
                     const SizedBox(height: 32),
                     _buildSectionLabel('VISITAS COMPLETADAS', _completedVisits.length, secondaryText),
                     const SizedBox(height: 16),
                     ..._completedVisits.asMap().entries.map((entry) => 
                       _buildVisitCard(context, entry.value, entry.key, isDark, cardColor, primaryText, secondaryText, primaryCyan, true)),
                   ],

                   if (_pendingVisits.isEmpty && _completedVisits.isEmpty)
                     Center(
                       child: Padding(
                         padding: const EdgeInsets.all(40.0),
                         child: Text('No hay clientes asignados en tu ruta de hoy',
                           style: TextStyle(color: secondaryText)),
                       ),
                     ),
                   
                   const SizedBox(height: 40),
                ],
              ),
            ),
    );
  }

  Widget _buildProgressCard(bool isDark, Color cardColor, Color secondaryText, Color primaryText, Color primaryCyan, int visitados, int total, double progress) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Progreso de Hoy', style: TextStyle(color: secondaryText, fontSize: 13, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 4),
                  Text('$visitados de $total locales', style: TextStyle(color: primaryText, fontSize: 20, fontWeight: FontWeight.bold)),
                ],
              ),
              Text('${(progress * 100).toInt()}%', style: TextStyle(color: primaryCyan, fontWeight: FontWeight.bold, fontSize: 18)),
            ],
          ),
          const SizedBox(height: 20),
          LinearProgressIndicator(value: progress, backgroundColor: isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade100, valueColor: AlwaysStoppedAnimation<Color>(primaryCyan), minHeight: 8),
        ],
      ),
    );
  }

  Widget _buildSectionLabel(String label, int count, Color color) {
    return Row(
      children: [
        Text(label, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
        const Spacer(),
        Text('$count locales', style: TextStyle(color: color.withOpacity(0.5), fontSize: 10)),
      ],
    );
  }

  Widget _buildVisitCard(BuildContext context, RouteStop stop, int index, bool isDark, Color cardColor, Color primaryText, Color secondaryText, Color primaryCyan, bool isCompleted) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade200),
      ),
      child: InkWell(
        onTap: () => context.push('/simple-profile'),
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: (isCompleted ? Colors.green : primaryCyan).withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                    child: Text(isCompleted ? 'COMPLETADO' : 'PENDIENTE', style: TextStyle(color: isCompleted ? Colors.green : primaryCyan, fontSize: 9, fontWeight: FontWeight.bold)),
                  ),
                  Text(stop.scheduledTime ?? 'Sin horario', style: TextStyle(color: secondaryText, fontSize: 11)),
                ],
              ),
              const SizedBox(height: 16),
              Text(stop.name, style: TextStyle(color: primaryText, fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(stop.address, style: TextStyle(color: secondaryText, fontSize: 13), maxLines: 1, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Ver perfil', style: TextStyle(color: primaryCyan, fontWeight: FontWeight.bold, fontSize: 14)),
                  IconButton(
                    icon: Icon(Icons.map_outlined, color: primaryCyan),
                    onPressed: () {
                       if (stop.latitude != 0 && stop.longitude != 0) {
                          final encodedName = Uri.encodeComponent(stop.name);
                          context.push('/customer-map?lat=${stop.latitude}&lng=${stop.longitude}&name=$encodedName');
                       } else {
                          context.push('/customer-map');
                       }
                    },
                  )
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}
