import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart'; // Para Factory e Icon
import 'package:flutter/gestures.dart';   // Para EagerGestureRecognizer
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';

class TechnicianTicketDetail extends StatelessWidget {
  final Map<String, dynamic> ticketData;

  const TechnicianTicketDetail({super.key, required this.ticketData});

  // Función para abrir la App de Google Maps Externa (Navegación GPS Real)
  Future<void> _launchGPSNavigation(double lat, double lng) async {
    final Uri googleMapsUrl = Uri.parse("google.navigation:q=$lat,$lng&mode=d");
    final Uri appleMapsUrl = Uri.parse("https://maps.apple.com/?q=$lat,$lng");

    if (await canLaunchUrl(googleMapsUrl)) {
      await launchUrl(googleMapsUrl);
    } else if (await canLaunchUrl(appleMapsUrl)) {
      await launchUrl(appleMapsUrl);
    } else {
      throw 'No se pudo abrir la aplicación de mapas.';
    }
  }

  Future<void> _makeCall(String? phone) async {
    if (phone == null || phone.isEmpty) return;
    final Uri launchUri = Uri(scheme: 'tel', path: phone);
    if (await canLaunchUrl(launchUri)) await launchUrl(launchUri);
  }

  void _showFloatingMap(BuildContext context, Map<String, dynamic> data) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cyanColor = const Color(0xFF00E5FF);
    final blueService = const Color(0xFF00B4D8);
    final cardColor = isDark ? const Color(0xFF131B2A) : Colors.white;

    final double lat = data['lat'] ?? -33.3752;
    final double lng = data['lng'] ?? -70.6506;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.8,
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF09101C) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Stack(
          children: [
            // 1. EL MAPA DE GOOGLE CON RECONOCIMIENTO DE GESTOS
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              child: GoogleMap(
                initialCameraPosition: CameraPosition(target: LatLng(lat, lng), zoom: 16),
                // CRÍTICO: Esto permite que el mapa se pueda mover dentro del Modal
                gestureRecognizers: <Factory<OneSequenceGestureRecognizer>>{
                  Factory<OneSequenceGestureRecognizer>(() => EagerGestureRecognizer()),
                },
                markers: {
                  Marker(
                    markerId: MarkerId(data['id']?.toString() ?? 'temp'),
                    position: LatLng(lat, lng),
                    icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
                  ),
                },
                myLocationEnabled: true,
                zoomControlsEnabled: false,
                mapToolbarEnabled: true,
              ),
            ),

            // 2. TARJETA DE NAVEGACIÓN (Estilo Vendedor)
            Positioned(
              bottom: 24, left: 20, right: 20,
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [BoxShadow(color: Colors.black45, blurRadius: 15)],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(color: blueService.withOpacity(0.1), shape: BoxShape.circle),
                          child: Icon(Icons.directions_car, color: blueService, size: 24),
                        ),
                        const SizedBox(width: 15),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(data['client'] ?? 'Local', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                              Text(data['address'] ?? 'Calculando ruta...', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 30),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(context),
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(color: blueService),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            child: Text('CERRAR', style: TextStyle(color: blueService, fontWeight: FontWeight.bold)),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () => _launchGPSNavigation(lat, lng),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: blueService,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            child: const Text('IR AHORA', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ],
                    )
                  ],
                ),
              ),
            ),
            
            // Botón flotante X
            Positioned(
              top: 15, right: 15,
              child: FloatingActionButton.small(
                backgroundColor: Colors.white,
                child: const Icon(Icons.close, color: Colors.black),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final backgroundColor = isDark ? const Color(0xFF09101C) : const Color(0xFFF8F9FA);
    final cardColor = isDark ? const Color(0xFF131B2A) : Colors.white;
    final primaryText = isDark ? Colors.white : const Color(0xFF1E232C);
    final blueService = const Color(0xFF00B4D8);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(icon: Icon(Icons.arrow_back, color: primaryText), onPressed: () => context.pop()),
        title: Text('Credencial de Servicio', style: TextStyle(color: primaryText, fontSize: 16, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Container(
            width: MediaQuery.of(context).size.width * 0.88,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(28),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 30, offset: const Offset(0, 15))],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(radius: 35, backgroundColor: blueService.withOpacity(0.1), child: Icon(Icons.badge, color: blueService, size: 35)),
                const SizedBox(height: 20),
                Text(ticketData['client'], textAlign: TextAlign.center, style: TextStyle(color: primaryText, fontSize: 22, fontWeight: FontWeight.bold)),
                Text('REF: ${ticketData['id']}', style: TextStyle(color: blueService, fontWeight: FontWeight.bold)),
                const Divider(height: 48),
                _buildInfoTile(Icons.location_on, 'DIRECCIÓN', ticketData['address'] ?? 'Cargando...', blueService, primaryText),
                const SizedBox(height: 20),
                _buildInfoTile(Icons.phone, 'TELÉFONO', ticketData['phone'] ?? '+56 9 0000 0000', blueService, primaryText, onTap: () => _makeCall(ticketData['phone'])),
                const SizedBox(height: 40),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton.icon(
                    onPressed: () => _showFloatingMap(context, ticketData),
                    icon: const Icon(Icons.map, color: Colors.white),
                    label: const Text('VER EN MAPA', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                    style: ElevatedButton.styleFrom(backgroundColor: blueService, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoTile(IconData icon, String label, String value, Color color, Color primaryText, {VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 9, color: Colors.grey, fontWeight: FontWeight.bold)),
                Text(value, style: TextStyle(color: primaryText, fontSize: 14, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          if (onTap != null) Icon(Icons.chevron_right, size: 18, color: color.withOpacity(0.5)),
        ],
      ),
    );
  }
}