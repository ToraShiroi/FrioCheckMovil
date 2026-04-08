import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

class CarrierRouteScreen extends StatefulWidget {
  final String? filterName;
  const CarrierRouteScreen({super.key, this.filterName});

  @override
  State<CarrierRouteScreen> createState() => _CarrierRouteScreenState();
}

class _CarrierRouteScreenState extends State<CarrierRouteScreen> {
  late GoogleMapController mapController;
  final TextEditingController _searchController = TextEditingController();

  Map<String, dynamic>? _selectedDelivery;

  static const CameraPosition _initialPosition = CameraPosition(
    target: LatLng(-33.4372, -70.6506), // Santiago Centro (default)
    zoom: 12.0,
  );

  // --- DATOS SIMULADOS PARA EL TRANSPORTISTA ---
  final List<Map<String, dynamic>> _deliveries = [
    {
      'id': 'ENV-9912',
      'client': 'Market La Esquina',
      'address': 'Av. Pajaritos 1020, Maipú',
      'task': 'Entrega: 1 Freezer + 5 Cajas',
      'type': 'ENTREGA',
      'status': 'en ruta',
      'location': const LatLng(-33.5100, -70.7500),
    },
    {
      'id': 'RET-8844',
      'client': 'Botillería Oasis',
      'address': 'San Pablo 4400, Quinta Normal',
      'task': 'Retiro: 2 Máquinas (Mermas)',
      'type': 'RETIRO',
      'status': 'pendiente',
      'location': const LatLng(-33.4350, -70.6900),
    },
    {
      'id': 'ENV-2234',
      'client': 'Supermercado Rey',
      'address': 'Providencia 1200, Providencia',
      'task': 'Entrega: Vitrina Refrigerada V-10',
      'type': 'ENTREGA',
      'status': 'entregado',
      'location': const LatLng(-33.4250, -70.6150),
    },
    {
      'id': 'RET-7733',
      'client': 'Minimarket Los Andes',
      'address': 'Irarrázaval 3000, Ñuñoa',
      'task': 'Retiro por Falla',
      'type': 'RETIRO',
      'status': 'pendiente',
      'location': const LatLng(-33.4530, -70.5980),
    }
  ];

  List<Map<String, dynamic>> _filteredDeliveries = [];

  @override
  void initState() {
    super.initState();
    if (widget.filterName != null && widget.filterName!.isNotEmpty) {
      _searchController.text = widget.filterName!;
      _filtrarEntregas(widget.filterName!);
    } else {
      _filteredDeliveries = List.from(_deliveries);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filtrarEntregas(String query) {
    if (query.isEmpty) {
      setState(() => _filteredDeliveries = List.from(_deliveries));
    } else {
      setState(() {
        _filteredDeliveries = _deliveries.where((delivery) {
          final nombre = delivery['client'].toString().toLowerCase();
          final direccion = delivery['address'].toString().toLowerCase();
          final id = delivery['id'].toString().toLowerCase();
          final q = query.toLowerCase();
          return nombre.contains(q) || direccion.contains(q) || id.contains(q);
        }).toList();
      });
    }
  }

  // NAVEGADOR GPS EXTERNO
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
    if (widget.filterName != null && _filteredDeliveries.isNotEmpty) {
      mapController.animateCamera(CameraUpdate.newLatLngZoom(_filteredDeliveries.first['location'], 15));
      setState(() {
        _selectedDelivery = _filteredDeliveries.first;
      });
    }
  }

  Set<Marker> _createMarkers() {
    return _filteredDeliveries.map((delivery) {
      final isDelivered = delivery['status'] == 'entregado';
      final isRemoval = delivery['type'] == 'RETIRO';
      
      double colorHue;
      if (isDelivered) {
        colorHue = BitmapDescriptor.hueGreen;
      } else if (isRemoval) {
        colorHue = BitmapDescriptor.hueYellow; // Retiros pendientes en amarillo
      } else {
        colorHue = BitmapDescriptor.hueAzure; // Entregas pendientes en azul
      }
      
      return Marker(
        markerId: MarkerId(delivery['id']),
        position: delivery['location'],
        icon: BitmapDescriptor.defaultMarkerWithHue(colorHue),
        onTap: () {
          setState(() {
            _selectedDelivery = delivery;
          });
          mapController.animateCamera(
            CameraUpdate.newLatLngZoom(delivery['location'], 16.0),
          );
        },
      );
    }).toSet();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Stack(
      children: [
        // 1. EL MAPA
        GoogleMap(
          onMapCreated: _onMapCreated,
          initialCameraPosition: _initialPosition,
          markers: _createMarkers(),
          myLocationEnabled: true,
          myLocationButtonEnabled: false,
          zoomControlsEnabled: false,
          mapToolbarEnabled: false,
        ),

        // 2. BUSCADOR Y ENCABEZADO
        Positioned(
          top: 20,
          left: 16,
          right: 16,
          child: Column(
            children: [
              _buildHeader(isDark),
              const SizedBox(height: 12),
              _buildSearchBar(isDark),
            ],
          ),
        ),

        // 3. INDICADOR RESUMEN DE RUTA
        Positioned(
          bottom: _selectedDelivery != null ? 300 : 30,
          left: 0,
          right: 0,
          child: Center(
            child: AnimatedSlide(
              offset: _selectedDelivery != null ? const Offset(0, 0.5) : Offset.zero,
              duration: const Duration(milliseconds: 300),
              child: _buildRouteIndicator(isDark),
            ),
          ),
        ),

        // 4. TARJETA FLOTANTE DETALLE DE ENTREGA
        if (_selectedDelivery != null)
          Positioned(
            left: 16,
            right: 16,
            bottom: 24,
            child: _buildDeliveryCard(isDark),
          ),
      ],
    );
  }

  Widget _buildHeader(bool isDark) {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF131B2A) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10)],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
           Text('Mapa de Ruta',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, 
              color: isDark ? Colors.white : Colors.black)),
          IconButton(
            icon: Icon(Icons.refresh, color: isDark ? Colors.white : Colors.black),
            onPressed: () {
              _searchController.clear();
              _filtrarEntregas('');
              setState(() => _selectedDelivery = null);
            },
          ),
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
        onChanged: _filtrarEntregas,
        style: TextStyle(color: isDark ? Colors.white : Colors.black),
        decoration: InputDecoration(
          hintText: 'Buscar entrega o dirección...',
          hintStyle: TextStyle(color: isDark ? Colors.grey[500] : Colors.grey[400], fontSize: 14),
          prefixIcon: Icon(Icons.search, color: isDark ? Colors.grey[400] : Colors.grey[600]),
          suffixIcon: _searchController.text.isNotEmpty 
            ? IconButton(
                icon: Icon(Icons.clear, color: isDark ? Colors.grey[400] : Colors.grey[600], size: 20),
                onPressed: () {
                  _searchController.clear();
                  _filtrarEntregas('');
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
    int total = _deliveries.length;
    int visitados = _deliveries.where((d) => d['status'] == 'entregado').length;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: (isDark ? const Color(0xFF131B2A) : Colors.white).withOpacity(0.9),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF00B4D8).withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.route, color: Color(0xFF00B4D8), size: 16),
          const SizedBox(width: 8),
          Text('Entregas y Retiros: $visitados/$total paradas',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, 
            color: isDark ? Colors.white : Colors.black87),
          ),
        ],
      ),
    );
  }

  Widget _buildDeliveryCard(bool isDark) {
    final cyanColor = isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8);
    final cardColor = isDark ? const Color(0xFF131B2A) : Colors.white;
    final primaryText = isDark ? Colors.white : const Color(0xFF1E232C);
    final secondaryText = isDark ? Colors.grey.shade400 : Colors.grey.shade600;
    
    final isRemoval = _selectedDelivery!['type'] == 'RETIRO';
    final deliveryColor = isRemoval ? Colors.orange : cyanColor;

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
                  color: deliveryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(isRemoval ? Icons.call_received : Icons.call_made, color: deliveryColor, size: 12),
                    const SizedBox(width: 4),
                    Text(
                      _selectedDelivery!['type'], 
                      style: TextStyle(
                        color: deliveryColor, 
                        fontSize: 10, 
                        fontWeight: FontWeight.bold, 
                        letterSpacing: 0.5
                      )
                    ),
                  ],
                ),
              ),
              InkWell(
                onTap: () => setState(() => _selectedDelivery = null),
                child: Icon(Icons.close, color: secondaryText, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(_selectedDelivery!['client'],
            style: TextStyle(color: primaryText, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.location_on_outlined, color: secondaryText, size: 16),
              const SizedBox(width: 4),
              Expanded(
                child: Text(_selectedDelivery!['address'],
                  style: TextStyle(color: secondaryText, fontSize: 13, height: 1.3)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isDark ? Colors.white.withOpacity(0.03) : Colors.grey.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade200),
            ),
            child: Row(
              children: [
                Icon(Icons.inventory_2_outlined, color: deliveryColor, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Detalle', style: TextStyle(color: secondaryText, fontSize: 10)),
                      Text(_selectedDelivery!['task'], style: TextStyle(color: primaryText, fontSize: 13, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: IconButton(
                  icon: Icon(Icons.navigation_rounded, color: cyanColor),
                  onPressed: () {
                    final latLng = _selectedDelivery!['location'] as LatLng;
                    _openNavigationApp(latLng.latitude, latLng.longitude);
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: () {
                    context.push('/nfc-scan', extra: {'role': 'DRIVER', 'isEndingVisit': false});
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: cyanColor,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Icon(Icons.nfc, size: 18),
                      SizedBox(width: 8),
                      Text('Escaneo NFC', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
