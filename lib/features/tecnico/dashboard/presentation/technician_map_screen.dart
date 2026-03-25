import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class TechnicianMapScreen extends StatefulWidget {
  const TechnicianMapScreen({super.key});

  @override
  State<TechnicianMapScreen> createState() => _TechnicianMapScreenState();
}

class _TechnicianMapScreenState extends State<TechnicianMapScreen> {
  late GoogleMapController mapController;
  Map<String, dynamic>? _selectedTicket;

  // Coordenadas iniciales (Centrado aprox. en Huechuraba / Santiago Norte)
  final LatLng _center = const LatLng(-33.3752, -70.6506); 

  // MOCK DATA: Tickets asignados al técnico hoy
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
    // Si tienes un JSON con el estilo oscuro de Google Maps, puedes cargarlo aquí:
    // controller.setMapStyle(_mapStyle);
  }

  // Generador de Marcadores
  Set<Marker> _createMarkers() {
    return _tickets.map((ticket) {
      final isUrgent = ticket['status'] == 'URGENTE';
      
      return Marker(
        markerId: MarkerId(ticket['id']),
        position: ticket['location'],
        // Usamos Rojo para urgencias y Cyan/Azul (HueAzure) para preventivos
        icon: BitmapDescriptor.defaultMarkerWithHue(
          isUrgent ? BitmapDescriptor.hueRed : BitmapDescriptor.hueAzure,
        ),
        onTap: () {
          setState(() {
            _selectedTicket = ticket;
          });
          // Animar la cámara hacia el marcador seleccionado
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
    final primaryText = isDark ? Colors.white : const Color(0xFF1E232C);
    final secondaryText = isDark ? Colors.grey.shade400 : Colors.grey.shade600;
    final cyanColor = isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8);
    final redAlertColor = const Color(0xFFEF4444);

    return Scaffold(
      body: Stack(
        children: [
          // 1. EL MAPA DE GOOGLE
          GoogleMap(
            onMapCreated: _onMapCreated,
            initialCameraPosition: CameraPosition(
              target: _center,
              zoom: 13.5,
            ),
            markers: _createMarkers(),
            myLocationEnabled: true, // Muestra el punto azul del usuario
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false, // Ocultamos los botones por defecto para un diseño más limpio
            onTap: (_) {
              // Si toca el mapa en un lugar vacío, cerramos la tarjeta
              setState(() => _selectedTicket = null);
            },
          ),

          // 2. BOTÓN DE UBICACIÓN ACTUAL (Personalizado)
          Positioned(
            top: 16,
            right: 16,
            child: FloatingActionButton(
              mini: true,
              backgroundColor: cardColor,
              child: Icon(Icons.my_location, color: cyanColor),
              onPressed: () {
                // Aquí deberías obtener la ubicación real del GPS usando geolocator
                mapController.animateCamera(CameraUpdate.newLatLngZoom(_center, 14.0));
              },
            ),
          ),

          // 3. TARJETA DE DETALLE DEL TICKET (Aparece cuando seleccionas un marcador)
          if (_selectedTicket != null)
            Positioned(
              bottom: 16,
              left: 16,
              right: 16,
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: 1),
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeOut,
                builder: (context, value, child) {
                  return Transform.translate(
                    offset: Offset(0, 50 * (1 - value)),
                    child: Opacity(
                      opacity: value,
                      child: child,
                    ),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 20, offset: const Offset(0, 10))
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: (_selectedTicket!['status'] == 'URGENTE' ? redAlertColor : cyanColor).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              _selectedTicket!['status'], 
                              style: TextStyle(
                                color: _selectedTicket!['status'] == 'URGENTE' ? redAlertColor : cyanColor, 
                                fontSize: 10, 
                                fontWeight: FontWeight.bold, 
                                letterSpacing: 0.5
                              )
                            ),
                          ),
                          InkWell(
                            onTap: () => setState(() => _selectedTicket = null),
                            child: Icon(Icons.close, color: secondaryText, size: 20),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(_selectedTicket!['client'], style: TextStyle(color: primaryText, fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.location_on, color: secondaryText, size: 14),
                          const SizedBox(width: 4),
                          Expanded(child: Text(_selectedTicket!['address'], style: TextStyle(color: secondaryText, fontSize: 13))),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.build_circle_outlined, color: cyanColor, size: 20),
                            const SizedBox(width: 12),
                            Expanded(child: Text(_selectedTicket!['issue'], style: TextStyle(color: primaryText, fontSize: 13, fontWeight: FontWeight.w600))),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () {
                                // TODO: Abrir Google Maps nativo para navegar
                              },
                              icon: Icon(Icons.directions, color: cyanColor, size: 18),
                              label: Text('Navegar', style: TextStyle(color: cyanColor, fontWeight: FontWeight.bold)),
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(color: cyanColor.withOpacity(0.5)),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () {
                                // TODO: Abrir detalle del ticket
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: cyanColor,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                elevation: 0,
                              ),
                              child: const Text('Ver Ticket', style: TextStyle(fontWeight: FontWeight.bold)),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}