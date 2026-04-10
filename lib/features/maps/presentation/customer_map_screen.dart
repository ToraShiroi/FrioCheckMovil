import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart'; 
import '../../shared/presentation/seller_bottom_nav.dart';
import '../../shared/presentation/widgets/app_user_avatar.dart';
import '../../../services/api_service.dart';
import 'package:geolocator/geolocator.dart';
import '../../../core/platform/location_service.dart';

class CustomerMapScreen extends StatefulWidget {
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
  bool _isLoading = true;
  final ApiService _apiService = ApiService();

  // Lista dinámica para guardar datos originales
  List<Map<String, dynamic>> _customers = [];
  // Lista que alimenta al mapa (cambia según búsqueda)
  List<Map<String, dynamic>> _filteredCustomers = [];
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _cargarClientesBackend();
  }

  Future<void> _cargarClientesBackend() async {
    setState(() => _isLoading = true);
    
    // 1. Obtener los clientes del backend
    final backendCustomers = await _apiService.obtenerMinoristasMapa();
    
    // 2. Obtener posición actual para calcular distancias reales
    Position? userPos;
    try {
      userPos = await LocationService().getCurrentLocation();
    } catch (e) {
      debugPrint('No se pudo obtener la ubicación para el cálculo de distancia: $e');
    }

    // 3. Calcular distancias y formatear
    for (var cliente in backendCustomers) {
      if (userPos != null && cliente['lat'] != null && cliente['lng'] != null) {
        double distanceInMeters = Geolocator.distanceBetween(
          userPos.latitude,
          userPos.longitude,
          cliente['lat'],
          cliente['lng']
        );
        cliente['raw_distance'] = distanceInMeters; // Guardamos para ordenar
        cliente['distance'] = _formatDistancia(distanceInMeters);
      } else {
        cliente['raw_distance'] = 999999.0;
        cliente['distance'] = '---';
      }
    }

    // 4. Ordenar por cercanía (del más cercano al más lejano)
    backendCustomers.sort((a, b) => (a['raw_distance'] as double).compareTo(b['raw_distance'] as double));

    // 5. Manejar el target si viene de una ruta externa
    if (widget.targetLat != null && widget.targetLng != null) {
      String distTarget = '---';
      double rawDistTarget = 999999.0;
      
      if (userPos != null) {
        rawDistTarget = Geolocator.distanceBetween(
          userPos.latitude, userPos.longitude, widget.targetLat!, widget.targetLng!
        );
        distTarget = _formatDistancia(rawDistTarget);
      }

      final targetCustomer = {
        'id': 'target_1',
        'name': widget.targetName ?? 'Cliente Programado',
        'address': 'Destino de ruta actual',
        'distance': distTarget,
        'raw_distance': rawDistTarget,
        'lat': widget.targetLat,
        'lng': widget.targetLng,
        'status': 'pendiente',
      };
      
      backendCustomers.insert(0, targetCustomer); // El destino objetivo va primero
      _selectedCustomer = targetCustomer;
    }

    if (mounted) {
      setState(() {
        _customers = backendCustomers;
        _filteredCustomers = List.from(backendCustomers);
        _isLoading = false;
      });
      
      if (_filteredCustomers.isNotEmpty && widget.targetLat == null && _mapController != null) {
        _mapController?.animateCamera(CameraUpdate.newLatLngZoom(
          LatLng(_filteredCustomers.first['lat'], _filteredCustomers.first['lng']), 13));
      }
    }
  }

  String _formatDistancia(double meters) {
    if (meters >= 1000) {
      return "${(meters / 1000).toStringAsFixed(1)} km";
    } else {
      return "${meters.round()} m";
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

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filtrarClientes(String query) {
    if (query.isEmpty) {
      setState(() => _filteredCustomers = List.from(_customers));
    } else {
      setState(() {
        _filteredCustomers = _customers.where((cliente) {
          final nombre = cliente['name'].toString().toLowerCase();
          final direccion = cliente['address'].toString().toLowerCase();
          final q = query.toLowerCase();
          return nombre.contains(q) || direccion.contains(q);
        }).toList();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    LatLng initialPos = const LatLng(-33.4489, -70.6693);
    if (widget.targetLat != null && widget.targetLng != null) {
      initialPos = LatLng(widget.targetLat! - 0.006, widget.targetLng!);
    }

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF09101C) : const Color(0xFFF8F9FA),
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: initialPos,
              zoom: widget.targetLat != null ? 15 : 13,
            ),
            onMapCreated: (controller) => _mapController = controller,
            onTap: (_) => setState(() => _selectedCustomer = null),
            markers: _buildMarkers(),
            myLocationEnabled: true,
            zoomControlsEnabled: false,
            mapToolbarEnabled: false,
            compassEnabled: false,
            padding: const EdgeInsets.only(bottom: 60),
          ),

          // Interfaz de Carga si estamos pidiendo a Azure
          if (_isLoading)
            Container(
              color: isDark ? const Color(0x9909101C) : const Color(0x99F8F9FA),
              child: Center(
                child: CircularProgressIndicator(color: isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8)),
              ),
            ),

          // Header
          Positioned(
            top: 50, left: 20, right: 20,
            child: _buildHeader(isDark),
          ),

          // Buscador de Clientes
          Positioned(
            top: 115, left: 20, right: 20,
            child: _buildSearchBar(isDark),
          ),

          // Indicador de ruta dinámica
          Positioned(
            top: 180, left: 20,
            child: _buildRouteIndicator(isDark),
          ),

          // Tarjeta de Detalle (Actualizada con nuevos botones)
          if (_selectedCustomer != null)
            Positioned(
              bottom: 80, left: 15, right: 15,
              child: _buildCustomerCard(isDark),
            ),
        ],
      ),
      bottomNavigationBar: const SellerBottomNav(currentScreen: 'map'),
    );
  }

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
          IconButton(
            icon: Icon(Icons.arrow_back, color: isDark ? Colors.white : Colors.black),
            onPressed: () => context.pop(),
          ),
          Expanded(
            child: Text('Mapa de Clientes',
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
        onChanged: _filtrarClientes,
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
                  _filtrarClientes('');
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
    int total = _customers.length;
    int visitados = _customers.where((c) => c['status'] == 'visitado').length;

    final cyanColor = isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: (isDark ? const Color(0xFF131B2A) : Colors.white).withOpacity(0.9),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: cyanColor.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.alt_route, color: cyanColor, size: 16),
          const SizedBox(width: 8),
          Text('Ruta de hoy: $visitados/$total clientes',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, 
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
          const SizedBox(height: 20),
          Text('PRÓXIMA VISITA',
              style: TextStyle(color: isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8), fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_selectedCustomer!['name'],
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, 
                        color: isDark ? Colors.white : Colors.black)),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.location_on_outlined, size: 16, color: Colors.grey),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(_selectedCustomer!['address'],
                              maxLines: 1, overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: Colors.grey, fontSize: 13)),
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
          
          // FILA DE BOTONES: Perfil e Iniciar Recorrido
          Row(
            children: [
              Expanded(
                flex: 2,
                child: SizedBox(
                  height: 52,
                  child: OutlinedButton(
                    onPressed: () => context.push('/simple-profile'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8),
                      side: BorderSide(color: isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8), width: 1.5),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    child: const Text('Perfil', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 3,
                child: SizedBox(
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: () => _openNavigationApp(_selectedCustomer!['lat'], _selectedCustomer!['lng']),
                    icon: const Icon(Icons.navigation_rounded, color: Colors.white),
                    label: const Text('Iniciar Recorrido', 
                      style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8),
                      elevation: 2,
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

  Widget _buildDistanceBadge(String distance) {
    final cyanColor = Theme.of(context).brightness == Brightness.dark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: cyanColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Text(distance, style: TextStyle(color: cyanColor, fontWeight: FontWeight.bold, fontSize: 18)),
          Text('DISTANCIA', style: TextStyle(color: cyanColor, fontSize: 9, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Set<Marker> _buildMarkers() {
    return _filteredCustomers.map((c) {
      return Marker(
        markerId: MarkerId(c['id']),
        position: LatLng(c['lat'], c['lng']),
        icon: BitmapDescriptor.defaultMarkerWithHue(
          c['status'] == 'visitado' ? BitmapDescriptor.hueGreen : BitmapDescriptor.hueRed),
        onTap: () {
          setState(() => _selectedCustomer = c);
          _mapController?.animateCamera(
              CameraUpdate.newLatLng(LatLng(c['lat'] - 0.006, c['lng'])));
        },
      );
    }).toSet();
  }
}