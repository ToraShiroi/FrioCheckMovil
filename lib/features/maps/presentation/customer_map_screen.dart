import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:go_router/go_router.dart';
import '../../shared/presentation/seller_bottom_nav.dart';

class CustomerMapScreen extends StatefulWidget {
  // 1. Añadimos los parámetros para recibir los datos de la ruta
  final double? targetLat;
  final double? targetLng;
  final String? targetName;

  const CustomerMapScreen({
    super.key,
    this.targetLat,
    this.targetLng,
    this.targetName,
  });

  @override
  State<CustomerMapScreen> createState() => _CustomerMapScreenState();
}

class _CustomerMapScreenState extends State<CustomerMapScreen> {
  GoogleMapController? _mapController;
  Map<String, dynamic>? _selectedCustomer;

  // Datos basados en tu mockup
  final List<Map<String, dynamic>> _customers = [
    {
      'id': '1',
      'name': 'Mini Market Los Pinos',
      'address': 'Av. Las Industrias 1420, San Miguel',
      'distance': '850m',
      'lat': -33.4569,
      'lng': -70.6483,
      'status': 'pendiente',
    },
    {
      'id': '2',
      'name': 'Lo Besa',
      'address': 'Sector Industrial, Renca',
      'distance': '2.4km',
      'lat': -33.4169,
      'lng': -70.7183,
      'status': 'visitado',
    },
  ];

  @override
  void initState() {
    super.initState();
    // 2. Si entramos desde "Ruta del Día" y traemos coordenadas...
    if (widget.targetLat != null && widget.targetLng != null) {
      // Creamos un cliente temporal con los datos de la ruta
      final targetCustomer = {
        'id': 'target_1',
        'name': widget.targetName ?? 'Cliente',
        'address':
            'Destino de ruta actual', // Texto genérico para no romper la tarjeta
        'distance': 'Calculando...',
        'lat': widget.targetLat,
        'lng': widget.targetLng,
        'status': 'pendiente',
      };

      // Lo añadimos a la lista de marcadores del mapa
      _customers.add(targetCustomer);

      // Lo auto-seleccionamos para que la tarjeta de abajo aparezca abierta
      _selectedCustomer = targetCustomer;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // 3. Calculamos dónde debe iniciar la cámara (En el cliente seleccionado o por defecto)
    LatLng initialPos = const LatLng(-33.4489, -70.6693);
    if (widget.targetLat != null && widget.targetLng != null) {
      // Le restamos 0.006 a la latitud para que el pin quede centrado ARRIBA de tu tarjeta inferior
      initialPos = LatLng(widget.targetLat! - 0.006, widget.targetLng!);
    }

    return Scaffold(
      // Fondo base para evitar destellos blancos en modo oscuro
      backgroundColor:
          isDark ? const Color(0xFF09101C) : const Color(0xFFF8F9FA),
      body: Stack(
        children: [
          // 1. EL MAPA
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: initialPos,
              zoom: widget.targetLat != null
                  ? 15
                  : 13, // Más zoom si vamos a un cliente específico
            ),
            onMapCreated: (controller) => _mapController = controller,
            onTap: (_) => setState(() => _selectedCustomer = null),
            markers: _buildMarkers(),
            myLocationEnabled: true,
            zoomControlsEnabled: false,
            mapToolbarEnabled: false,
            compassEnabled: false,
            padding: EdgeInsets.only(bottom: 60),
          ),

          // 2. HEADER (Basado en el mockup)
          Positioned(
            top: 50,
            left: 20,
            right: 20,
            child: _buildHeader(isDark),
          ),

          // 3. INDICADOR DE RUTA (Flotante arriba)
          Positioned(
            top: 110,
            left: 20,
            child: _buildRouteIndicator(isDark),
          ),

          // 4. TARJETA DETALLE CLIENTE (BottomSheet del mockup)
          if (_selectedCustomer != null)
            Positioned(
              bottom: 80,
              left: 15,
              right: 15,
              child: _buildCustomerCard(isDark),
            ),
        ],
      ),
      bottomNavigationBar: const SellerBottomNav(
        currentScreen: 'map',
      ),
    );
  }

  Widget _buildHeader(bool isDark) {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF131B2A) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10)
        ],
      ),
      child: Row(
        children: [
          IconButton(
            icon: Icon(Icons.arrow_back,
                color: isDark ? Colors.white : Colors.black),
            onPressed: () => context.pop(),
          ),
          Expanded(
            child: Text('Mapa de Clientes',
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: isDark ? Colors.white : Colors.black)),
          ),
          IconButton(
            icon: Icon(Icons.refresh,
                color: isDark ? Colors.white : Colors.black),
            onPressed: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildRouteIndicator(bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: isDark
            ? const Color(0xFF131B2A).withOpacity(0.9)
            : Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE85D04).withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.alt_route, color: Color(0xFFE85D04), size: 16),
          const SizedBox(width: 8),
          Text(
            'Ruta de hoy: 12/15 clientes',
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black87),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomerCard(bool isDark) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF131B2A) : Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
              color: Colors.black26, blurRadius: 25, offset: const Offset(0, 8))
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(10))),
          ),
          const SizedBox(height: 20),
          const Text('PRÓXIMA VISITA',
              style: TextStyle(
                  color: Color(0xFFE85D04),
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2)),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_selectedCustomer!['name'],
                        style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : Colors.black)),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.location_on_outlined,
                            size: 16, color: Colors.grey),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(_selectedCustomer!['address'],
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  color: Colors.grey, fontSize: 13)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              _buildDistanceBadge(_selectedCustomer!['distance']),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: OutlinedButton.icon(
              onPressed: () {
                // Aquí usamos la ruta del perfil simple que creamos antes
                context.push('/simple-profile');
              },
              icon: const Icon(Icons.directions, size: 20),
              label: const Text('Ver Perfil',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFFE85D04),
                side: const BorderSide(color: Color(0xFFE85D04), width: 1.5),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDistanceBadge(String distance) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFFDECE3), // Fondo crema/naranja suave del mockup
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Text(distance,
              style: const TextStyle(
                  color: Color(0xFFE85D04),
                  fontWeight: FontWeight.bold,
                  fontSize: 18)),
          const Text('DISTANCIA',
              style: TextStyle(
                  color: Color(0xFFE85D04),
                  fontSize: 9,
                  fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Set<Marker> _buildMarkers() {
    return _customers.map((c) {
      return Marker(
        markerId: MarkerId(c['id']),
        position: LatLng(c['lat'], c['lng']),
        icon: BitmapDescriptor.defaultMarkerWithHue(c['status'] == 'visitado'
            ? BitmapDescriptor.hueCyan
            : BitmapDescriptor.hueOrange),
        onTap: () {
          setState(() => _selectedCustomer = c);
          _mapController?.animateCamera(
              // Restamos 0.006 en Latitud para que el pin no quede tapado por la tarjeta de abajo
              CameraUpdate.newLatLng(LatLng(c['lat'] - 0.006, c['lng'])));
        },
      );
    }).toSet();
  }
}
