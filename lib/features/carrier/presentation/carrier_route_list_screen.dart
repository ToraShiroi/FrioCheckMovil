import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:FrioCheck/features/shared/presentation/app_drawer.dart';
import 'package:FrioCheck/features/shared/domain/route_stop_model.dart';

class CarrierRouteListScreen extends StatefulWidget {
  const CarrierRouteListScreen({super.key});

  @override
  State<CarrierRouteListScreen> createState() => _CarrierRouteListScreenState();
}

class _CarrierRouteListScreenState extends State<CarrierRouteListScreen> {
  // MOCK DATA: RUTA DEL DÍA (Basada en RouteStop)
  final List<RouteStop> _routeStops = [
    RouteStop(
      id: 'C-7721',
      name: 'Market La Esquina',
      address: 'Av. Pajaritos 1020, Maipú',
      description: 'Entrega: 1 Freezer + 5 Cajas',
      type: RouteStopType.delivery,
      status: RouteStopStatus.completed,
      scheduledTime: '08:30 AM',
      latitude: -33.5100,
      longitude: -70.7500,
    ),
    RouteStop(
      id: 'R-4410',
      name: 'Botillería Oasis',
      address: 'San Pablo 4400, Quinta Normal',
      description: 'Retiro: 2 Máquinas (Mermas)',
      type: RouteStopType.pickup,
      status: RouteStopStatus.inProgress,
      scheduledTime: '10:15 AM',
      latitude: -33.4350,
      longitude: -70.6900,
    ),
    RouteStop(
      id: 'C-2234',
      name: 'Supermercado Rey',
      address: 'Providencia 1200, Providencia',
      description: 'Entrega: Vitrina V-10',
      type: RouteStopType.delivery,
      status: RouteStopStatus.pending,
      scheduledTime: '11:45 AM',
      latitude: -33.4250,
      longitude: -70.6150,
    ),
    RouteStop(
      id: 'R-7733',
      name: 'Minimarket Los Andes',
      address: 'Irarrázaval 3000, Ñuñoa',
      description: 'Retiro por Falla',
      type: RouteStopType.pickup,
      status: RouteStopStatus.pending,
      scheduledTime: '02:30 PM',
      latitude: -33.4530,
      longitude: -70.5960,
    ),
    RouteStop(
      id: 'C-5566',
      name: 'Almacén Don Tito',
      address: 'Pedro Fontova 7200, Huechuraba',
      description: 'Entrega: 3 Cajas Repuestos',
      type: RouteStopType.delivery,
      status: RouteStopStatus.pending,
      scheduledTime: '04:15 PM',
      latitude: -33.3550,
      longitude: -70.6780,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final backgroundColor = isDark ? const Color(0xFF09101C) : const Color(0xFFF8F9FA);
    final cardColor = isDark ? const Color(0xFF131B2A) : Colors.white;
    final primaryText = isDark ? Colors.white : const Color(0xFF1E232C);
    final secondaryText = isDark ? Colors.grey.shade400 : Colors.grey.shade600;
    final primaryColor = isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8);

    int total = _routeStops.length;
    int completedCount = _routeStops.where((s) => s.status == RouteStopStatus.completed).length;
    double progress = total > 0 ? completedCount / total : 0.0;

    return Scaffold(
      backgroundColor: backgroundColor,
      drawer: AppDrawer(currentRoute: '/carrier-route-list'),
      appBar: AppBar(
        title: const Text('Ruta del Día', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Builder(
          builder: (context) => IconButton(
            icon: Icon(Icons.menu_rounded, color: primaryColor),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. TARJETA DE PROGRESO (Estilo Vendedor)
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade200),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15, offset: const Offset(0, 8))
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('PROGRESO DE RUTA', 
                         style: TextStyle(color: secondaryText, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text('$completedCount', style: TextStyle(color: primaryText, fontSize: 32, fontWeight: FontWeight.bold)),
                            Text(' / $total', style: TextStyle(color: secondaryText, fontSize: 16)),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(color: primaryColor.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
                          child: Text('${(progress * 100).toInt()}%', 
                                   style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold, fontSize: 14)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 8,
                        backgroundColor: isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade100,
                        valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildKpi('${total - completedCount}', 'Pendientes', secondaryText, primaryText),
                        _buildKpi('$completedCount', 'Completadas', secondaryText, primaryText),
                        _buildKpi('$total', 'Total Paradas', secondaryText, primaryText),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // 2. PRÓXIMAS PARADAS (Carrusel)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Text('PRÓXIMAS PARADAS', 
                   style: TextStyle(color: secondaryText, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 170,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _routeStops.where((s) => s.status != RouteStopStatus.completed).length,
                itemBuilder: (context, index) {
                  final stop = _routeStops.where((s) => s.status != RouteStopStatus.completed).toList()[index];
                  return _buildHorizontalCard(context, stop, primaryColor, cardColor, primaryText, secondaryText, isDark);
                },
              ),
            ),

            const SizedBox(height: 32),

            // 3. ITINERARIO VERTICAL
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Text('ITINERARIO COMPLETO', 
                   style: TextStyle(color: secondaryText, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
            ),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                children: List.generate(_routeStops.length, (index) {
                  return _buildTimelineItem(
                    context, _routeStops[index],
                    index == 0, index == _routeStops.length - 1,
                    primaryColor, primaryText, secondaryText, isDark,
                  );
                }),
              ),
            ),
            const SizedBox(height: 48),
          ],
        ),
      ),
    );
  }

  Widget _buildKpi(String value, String label, Color subtitleColor, Color valueColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value, style: TextStyle(color: valueColor, fontSize: 16, fontWeight: FontWeight.bold)),
        Text(label, style: TextStyle(color: subtitleColor, fontSize: 10)),
      ],
    );
  }

  Widget _buildHorizontalCard(BuildContext context, RouteStop stop, Color primaryColor, Color cardColor, Color primaryText, Color secondaryText, bool isDark) {
    final statusColor = stop.status == RouteStopStatus.inProgress ? (isDark ? Colors.amber.shade400 : Colors.amber.shade700) : primaryColor;
    return Container(
      width: 280,
      margin: const EdgeInsets.symmetric(horizontal: 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: statusColor.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                child: Text(stop.status == RouteStopStatus.inProgress ? 'EN PROCESO' : 'SIGUIENTE',
                    style: TextStyle(color: statusColor, fontSize: 9, fontWeight: FontWeight.bold)),
              ),
              Text(stop.scheduledTime ?? '---', style: TextStyle(color: secondaryText, fontSize: 10, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 16),
          Text(stop.name, style: TextStyle(color: primaryText, fontSize: 15, fontWeight: FontWeight.bold), maxLines: 1),
          Text(stop.description ?? 'Sin detalles', style: TextStyle(color: secondaryText, fontSize: 12), maxLines: 1),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            height: 36,
            child: ElevatedButton(
              onPressed: () => context.push('/carrier-client-profile/${stop.id}'),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text('PERFIL DEL CLIENTE', style: TextStyle(color: Colors.black, fontSize: 10, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineItem(BuildContext context, RouteStop stop, bool isFirst, bool isLast, Color primaryColor, Color primaryText, Color secondaryText, bool isDark) {
    final bool isCompleted = stop.status == RouteStopStatus.completed;
    final bool isInProgress = stop.status == RouteStopStatus.inProgress;
    final Color amberColor = isDark ? Colors.amber.shade400 : Colors.amber.shade700;
    final Color dotColor = isCompleted ? Colors.green : (isInProgress ? amberColor : primaryColor.withOpacity(0.3));
    return IntrinsicHeight(
      child: Row(
        children: [
          Column(
            children: [
              Container(width: 2, height: 20, color: isFirst ? Colors.transparent : (isCompleted ? Colors.green : Colors.grey.withOpacity(0.3))),
              Container(width: 12, height: 12, decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle, border: isInProgress ? Border.all(color: primaryColor, width: 3) : null)),
              Expanded(child: Container(width: 2, color: isLast ? Colors.transparent : (isCompleted ? Colors.green : Colors.grey.withOpacity(0.3)))),
            ],
          ),
          const SizedBox(width: 24),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12.0),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(stop.name, style: TextStyle(color: isCompleted ? primaryText.withOpacity(0.5) : primaryText, fontSize: 14, fontWeight: FontWeight.bold, decoration: isCompleted ? TextDecoration.lineThrough : null)),
                        Text(stop.address, style: TextStyle(color: secondaryText, fontSize: 12), maxLines: 1),
                      ],
                    ),
                  ),
                  Text(stop.scheduledTime ?? '---', style: TextStyle(color: isCompleted ? Colors.green : secondaryText, fontSize: 11, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
