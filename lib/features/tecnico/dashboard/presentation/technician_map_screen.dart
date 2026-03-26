import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class TechnicianMapScreen extends StatefulWidget {
  // 1. Agregamos las variables al constructor para recibir datos del Dashboard
  final double? targetLat;
  final double? targetLng;

  const TechnicianMapScreen({super.key, this.targetLat, this.targetLng});

  @override
  State<TechnicianMapScreen> createState() => _TechnicianMapScreenState();
}

class _TechnicianMapScreenState extends State<TechnicianMapScreen> {
  // Cambiamos a late para inicializarla en _onMapCreated
  late GoogleMapController mapController; 
  Map<String, dynamic>? _selectedTicket;

  final LatLng _center = const LatLng(-33.3752, -70.6506); 

  final List<Map<String, dynamic>> _tickets = [
    {
      'id': 'ACT-55102',
      'client': 'Mini Market Los Pinos',
      'address': 'Av. Recoleta 5400, Huechuraba',
      'issue': 'No enfría / Bota agua',
      'status': 'URGENTE',
      'location': const LatLng(-33.3820, -70.6400),
    },
    {
      'id': 'ACT-30411',
      'client': 'Almacén Don Tito',
      'address': 'Pedro Fontova 7200, Huechuraba',
      'issue': 'Mantenimiento Preventivo',
      'status': 'PROGRAMADO',
      'location': const LatLng(-33.3650, -70.6650),
    },
    {
      'id': 'ACT-11990',
      'client': 'Botillería El Rápido',
      'address': 'Av. Américo Vespucio 1200, Huechuraba',
      'issue': 'Ruido fuerte en compresor',
      'status': 'URGENTE',
      'location': const LatLng(-33.3710, -70.6300),
    }
  ];

  void _onMapCreated(GoogleMapController controller) {
    mapController = controller;
    
    // 2. CORRECCIÓN: Usamos widget.targetLat para acceder a las variables del constructor
    if (widget.targetLat != null && widget.targetLng != null) {
      mapController.animateCamera(
        CameraUpdate.newLatLngZoom(
          LatLng(widget.targetLat!, widget.targetLng!), 
          16.0
        ),
      );
      
      // Opcional: Buscar en la lista de tickets para dejarlo seleccionado automáticamente
      final foundTicket = _tickets.firstWhere(
        (t) => t['location'].latitude == widget.targetLat,
        orElse: () => {},
      );
      if (foundTicket.isNotEmpty) {
        setState(() => _selectedTicket = foundTicket);
      }
    }
  }

  Set<Marker> _createMarkers() {
    return _tickets.map((ticket) {
      final isUrgent = ticket['status'] == 'URGENTE';
      return Marker(
        markerId: MarkerId(ticket['id']),
        position: ticket['location'],
        icon: BitmapDescriptor.defaultMarkerWithHue(
          isUrgent ? BitmapDescriptor.hueRed : BitmapDescriptor.hueAzure,
        ),
        onTap: () {
          setState(() => _selectedTicket = ticket);
          mapController.animateCamera(
            CameraUpdate.newLatLngZoom(ticket['location'], 15.0),
          );
        },
      );
    }).toSet();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? const Color(0xFF131B2A) : Colors.white;
    final cyanColor = isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8);
    final redAlertColor = const Color(0xFFEF4444);
    final primaryText = isDark ? Colors.white : const Color(0xFF1E232C);
    final secondaryText = isDark ? Colors.grey.shade400 : Colors.grey.shade600;

    return Scaffold(
      body: Stack(
        children: [
          GoogleMap(
            onMapCreated: _onMapCreated,
            initialCameraPosition: CameraPosition(
              // Si venimos de la credencial, iniciamos la cámara ahí
              target: widget.targetLat != null 
                ? LatLng(widget.targetLat!, widget.targetLng!) 
                : _center,
              zoom: 13.5,
            ),
            markers: _createMarkers(),
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            onTap: (_) => setState(() => _selectedTicket = null),
          ),

          // Botón de Mi Ubicación
          Positioned(
            top: 16,
            right: 16,
            child: FloatingActionButton(
              mini: true,
              backgroundColor: cardColor,
              child: Icon(Icons.my_location, color: cyanColor),
              onPressed: () => mapController.animateCamera(CameraUpdate.newLatLngZoom(_center, 14.0)),
            ),
          ),

          // Tarjeta de Detalle (Se mantiene tu diseño original)
          if (_selectedTicket != null)
            Positioned(
              bottom: 16, left: 16, right: 16,
              child: _buildTicketDetailCard(cardColor, redAlertColor, cyanColor, primaryText, secondaryText, isDark),
            ),
        ],
      ),
    );
  }

  // Refactorización de tu tarjeta para limpieza visual
  Widget _buildTicketDetailCard(Color cardColor, Color redAlertColor, Color cyanColor, Color primaryText, Color secondaryText, bool isDark) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 250),
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(offset: Offset(0, 20 * (1 - value)), child: child),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 20)],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(_selectedTicket!['status'], 
                  style: TextStyle(color: _selectedTicket!['status'] == 'URGENTE' ? redAlertColor : cyanColor, fontWeight: FontWeight.bold, fontSize: 12)),
                InkWell(onTap: () => setState(() => _selectedTicket = null), child: Icon(Icons.close, color: secondaryText, size: 20)),
              ],
            ),
            const SizedBox(height: 8),
            Text(_selectedTicket!['client'], style: TextStyle(color: primaryText, fontSize: 18, fontWeight: FontWeight.bold)),
            Text(_selectedTicket!['address'], style: TextStyle(color: secondaryText, fontSize: 13)),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () { /* Acción Navegar */ },
              style: ElevatedButton.styleFrom(backgroundColor: cyanColor, minimumSize: const Size(double.infinity, 45)),
              child: const Text('INICIAR RECORRIDO', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            )
          ],
        ),
      ),
    );
  }
}