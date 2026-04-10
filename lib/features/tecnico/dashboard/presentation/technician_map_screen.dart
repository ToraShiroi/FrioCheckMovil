import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:go_router/go_router.dart';
import '../../../shared/presentation/widgets/app_user_avatar.dart';
import '../../../shared/presentation/app_drawer.dart';

class TechnicianMapScreen extends StatefulWidget {
  final String? filterName;
  const TechnicianMapScreen({super.key, this.filterName});

  @override
  State<TechnicianMapScreen> createState() => _TechnicianMapScreenState();
}

class _TechnicianMapScreenState extends State<TechnicianMapScreen> {
  late GoogleMapController mapController;
  Map<String, dynamic>? _selectedTicket;
  
  final TextEditingController _searchController = TextEditingController();

  // Coordenadas iniciales (Centrado aprox. en Huechuraba / Santiago Norte)
  final LatLng _center = const LatLng(-33.3752, -70.6506); 

  // MOCK DATA: Tickets asignados al técnico hoy
  final List<Map<String, dynamic>> _tickets = [
    {
      'id': 'ACT-55102',
      'client': 'Mini Market Los Pinos',
      'address': 'Av. Recoleta 5400, Huechuraba',
      'issue': 'No enfría / Bota agua',
      'urgency': 'URGENTE',
      'status': 'pendiente',
      'location': const LatLng(-33.3820, -70.6400),
    },
    {
      'id': 'ACT-30411',
      'client': 'Almacén Don Tito',
      'address': 'Pedro Fontova 7200, Huechuraba',
      'issue': 'Mantenimiento Preventivo',
      'urgency': 'PROGRAMADO',
      'status': 'visitado', // Lo marcamos visitado de prueba
      'location': const LatLng(-33.3650, -70.6650),
    },
    {
      'id': 'ACT-11990',
      'client': 'Botillería El Rápido',
      'address': 'Av. Américo Vespucio 1200, Huechuraba',
      'issue': 'Ruido fuerte en compresor',
      'urgency': 'URGENTE',
      'status': 'pendiente',
      'location': const LatLng(-33.3710, -70.6300),
    }
  ];

  List<Map<String, dynamic>> _filteredTickets = [];

  @override
  void initState() {
    super.initState();
    if (widget.filterName != null && widget.filterName!.isNotEmpty) {
      _searchController.text = widget.filterName!;
      _filteredTickets = _tickets.where((t) => 
        t['client'].toString().toLowerCase().contains(widget.filterName!.toLowerCase()) || 
        t['id'].toString().toLowerCase() == widget.filterName!.toLowerCase()
      ).toList();
    } else {
      _filteredTickets = List.from(_tickets);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filtrarTickets(String query) {
    if (query.isEmpty) {
      setState(() => _filteredTickets = List.from(_tickets));
    } else {
      setState(() {
        _filteredTickets = _tickets.where((ticket) {
          final nombre = ticket['client'].toString().toLowerCase();
          final direccion = ticket['address'].toString().toLowerCase();
          final q = query.toLowerCase();
          return nombre.contains(q) || direccion.contains(q);
        }).toList();
      });
    }
  }

  // FUNCIÓN PARA ABRIR LA NAVEGACIÓN EXTERNA
  Future<void> _openNavigationApp(double lat, double lng) async {
    final Uri googleMapsUrl = Uri.parse("google.navigation:q=$lat,$lng&mode=d");
    final Uri appleMapsUrl = Uri.parse("https://maps.apple.com/?q=$lat,$lng");

    try {
      if (await canLaunchUrl(googleMapsUrl)) {
        await launchUrl(googleMapsUrl);
      } else if (await canLaunchUrl(appleMapsUrl)) {
        await launchUrl(appleMapsUrl);
      } else {
        final Uri webUrl = Uri.parse("https://www.google.com/maps/search/?api=1&query=$lat,$lng");
        await launchUrl(webUrl, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("No se pudo abrir la aplicación de mapas")),
        );
      }
    }
  }

  void _onMapCreated(GoogleMapController controller) {
    mapController = controller;
    if (widget.filterName != null && _filteredTickets.isNotEmpty) {
      mapController.animateCamera(CameraUpdate.newLatLngZoom(_filteredTickets.first['location'], 16));
      setState(() {
        _selectedTicket = _filteredTickets.first;
      });
    }
  }

  Set<Marker> _createMarkers() {
    return _filteredTickets.map((ticket) {
      final isVisited = ticket['status'] == 'visitado';
      
      return Marker(
        markerId: MarkerId(ticket['id']),
        position: ticket['location'],
        // Verdes los visitados, Rojos los pendientes
        icon: BitmapDescriptor.defaultMarkerWithHue(
          isVisited ? BitmapDescriptor.hueGreen : BitmapDescriptor.hueRed,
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

  // ---- WIDGETS DE LA UI ----

  Widget _buildHeader(bool isDark) {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF131B2A) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10)],
      ),
      child: Row(
        children: [
          Builder(
            builder: (context) => IconButton(
              icon: Icon(context.canPop() ? Icons.arrow_back : Icons.menu_rounded, 
                         color: isDark ? Colors.white : Colors.black),
              onPressed: () {
                if (context.canPop()) {
                  context.pop();
                } else {
                  Scaffold.of(context).openDrawer();
                }
              },
            ),
          ),
          Expanded(
            child: Text('Mapa del Técnico',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, 
                color: isDark ? Colors.white : Colors.black)),
          ),
          Expanded(
            child: Text('Mapa del Técnico',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, 
                color: isDark ? Colors.white : Colors.black)),
          ),
          const AppUserAvatar(),
          const SizedBox(width: 8),
        ],
      ),
    );
  }

  Widget _buildSearchBar(bool isDark) {
    return Container(
      height: 50,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF131B2A) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10)],
      ),
      child: TextField(
        controller: _searchController,
        onChanged: _filtrarTickets,
        style: TextStyle(color: isDark ? Colors.white : Colors.black),
        decoration: InputDecoration(
          hintText: 'Buscar local o dirección...',
          hintStyle: TextStyle(color: isDark ? Colors.grey[500] : Colors.grey[400], fontSize: 14),
          prefixIcon: Icon(Icons.search, color: isDark ? Colors.grey[400] : Colors.grey[600]),
          suffixIcon: _searchController.text.isNotEmpty 
            ? IconButton(
                icon: Icon(Icons.clear, color: isDark ? Colors.grey[400] : Colors.grey[600], size: 20),
                onPressed: () {
                  _searchController.clear();
                  _filtrarTickets('');
                  FocusScope.of(context).unfocus();
                },
              )
            : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 15),
        ),
      ),
    );
  }

  Widget _buildRouteIndicator(bool isDark) {
    int total = _tickets.length;
    int visitados = _tickets.where((t) => t['status'] == 'visitado').length;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: (isDark ? const Color(0xFF131B2A) : Colors.white).withOpacity(0.9),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF00E5FF).withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.alt_route, color: Color(0xFF00E5FF), size: 16),
          const SizedBox(width: 8),
          Text('Ruta de hoy: $visitados/$total tickets',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, 
            color: isDark ? Colors.white : Colors.black87),
          ),
        ],
      ),
    );
  }

  Widget _buildTicketCard(bool isDark) {
    final cyanColor = isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8);
    final cardColor = isDark ? const Color(0xFF131B2A) : Colors.white;
    final primaryText = isDark ? Colors.white : const Color(0xFF1E232C);
    final secondaryText = isDark ? Colors.grey.shade400 : Colors.grey.shade600;
    final redAlertColor = const Color(0xFFEF4444);

    return Container(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [const BoxShadow(color: Colors.black26, blurRadius: 25, offset: Offset(0, 8))],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(width: 40, height: 4, decoration: BoxDecoration(
              color: Colors.grey[300], borderRadius: BorderRadius.circular(10))),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: (_selectedTicket!['urgency'] == 'URGENTE' ? redAlertColor : cyanColor).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _selectedTicket!['urgency'], 
                  style: TextStyle(
                    color: _selectedTicket!['urgency'] == 'URGENTE' ? redAlertColor : cyanColor, 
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
          Text(_selectedTicket!['client'], style: TextStyle(color: primaryText, fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(Icons.location_on_outlined, color: secondaryText, size: 14),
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
          // FILA DE BOTONES: Solo Navegar
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      _openNavigationApp(
                        _selectedTicket!['location'].latitude,
                        _selectedTicket!['location'].longitude
                      );
                    },
                    icon: const Icon(Icons.navigation_rounded, color: Colors.white),
                    label: const Text('Comenzar Ruta', 
                      style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: cyanColor,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF09101C) : const Color(0xFFF8F9FA),
      drawer: const AppDrawer(currentRoute: '/technician-map'),
      body: Stack(
        children: [
          // MAPA
          GoogleMap(
            onMapCreated: _onMapCreated,
            initialCameraPosition: CameraPosition(
              target: _center,
              zoom: 13.5,
            ),
            markers: _createMarkers(),
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            mapToolbarEnabled: false,
            compassEnabled: false,
            padding: const EdgeInsets.only(bottom: 60),
            onTap: (_) => setState(() => _selectedTicket = null),
          ),

          // HEADER SUPERIOR
          Positioned(
            top: 50, left: 20, right: 20,
            child: _buildHeader(isDark),
          ),

          // BUSCADOR
          Positioned(
            top: 115, left: 20, right: 20,
            child: _buildSearchBar(isDark),
          ),

          // INDICADOR DE RUTA
          Positioned(
            top: 180, left: 20,
            child: _buildRouteIndicator(isDark),
          ),

          // BOTÓN FLOTANTE (GEOLOCALIZACION PROPÍA)
          Positioned(
            bottom: _selectedTicket != null ? 350 : 30, // Sube si la tarjeta está abierta
            right: 16,
            child: FloatingActionButton(
              mini: true,
              backgroundColor: isDark ? const Color(0xFF131B2A) : Colors.white,
              child: Icon(Icons.my_location, color: isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8)),
              onPressed: () {
                mapController.animateCamera(CameraUpdate.newLatLngZoom(_center, 14.0));
              },
            ),
          ),

          // TARJETA DE DETALLE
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
                child: _buildTicketCard(isDark),
              ),
            ),
        ],
      ),
    );
  }
}