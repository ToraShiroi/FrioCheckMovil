import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:go_router/go_router.dart';
import '../../../shared/presentation/widgets/app_user_avatar.dart';
import '../../../shared/presentation/app_drawer.dart';
import 'technician_visit_provider.dart';

class TechnicianMapScreen extends ConsumerStatefulWidget {
  final String? filterName;
  const TechnicianMapScreen({super.key, this.filterName});

  @override
  ConsumerState<TechnicianMapScreen> createState() => _TechnicianMapScreenState();
}

class _TechnicianMapScreenState extends ConsumerState<TechnicianMapScreen> {
  late GoogleMapController mapController;
  Map<String, dynamic>? _selectedTicket;
  final TextEditingController _searchController = TextEditingController();
  final LatLng _center = const LatLng(-33.3752, -70.6506); 
  String _searchQuery = '';
  bool _hasInitialCentered = false;

  @override
  void initState() {
    super.initState();
    if (widget.filterName != null && widget.filterName!.isNotEmpty) {
      _searchController.text = widget.filterName!;
      _searchQuery = widget.filterName!;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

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

  void _onMapCreated(GoogleMapController controller, List<Map<String, dynamic>> items) {
    mapController = controller;
    if (!_hasInitialCentered && items.isNotEmpty) {
      final targetItem = widget.filterName != null 
        ? items.firstWhere(
            (t) => t['name'].toString().toLowerCase().contains(widget.filterName!.toLowerCase()),
            orElse: () => items.first
          )
        : items.first; 
      
      mapController.animateCamera(CameraUpdate.newLatLngZoom(LatLng(targetItem['lat'], targetItem['lng']), 15));
      setState(() {
        _selectedTicket = targetItem;
        _hasInitialCentered = true;
      });
    }
  }

  Set<Marker> _createMarkers(List<Map<String, dynamic>> items) {
    return items.where((t) => t['lat'] != null && t['lng'] != null && t['lat'] != 0).map((item) {
      final isTicket = item['type'] == 'ticket';
      final isVisited = item['status'] == 'COMPLETADO' || item['status'] == 'CLOSED';
      final isUrgente = item['urgency'] == 'URGENTE' || item['urgency'] == 'HIGH';
      final pos = LatLng(item['lat'], item['lng']);
      
      double hue = BitmapDescriptor.hueAzure; // Azul para sectores (Locales logística)
      if (isTicket) {
        if (isVisited) {
          hue = BitmapDescriptor.hueGreen;
        } else if (isUrgente) {
          hue = BitmapDescriptor.hueRed;
        } else {
          hue = BitmapDescriptor.hueCyan;
        }
      }
      
      return Marker(
        markerId: MarkerId(item['id'] ?? item['name']),
        position: pos,
        icon: BitmapDescriptor.defaultMarkerWithHue(hue),
        onTap: () {
          setState(() => _selectedTicket = item);
          mapController.animateCamera(CameraUpdate.newLatLngZoom(pos, 15.0));
        },
      );
    }).toSet();
  }

  @override
  Widget build(BuildContext context) {
    final combinedAsync = ref.watch(combinedTechnicianDataProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryCyan = isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8);

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF09101C) : const Color(0xFFF8F9FA),
      drawer: const AppDrawer(currentRoute: '/technician-map'),
      body: combinedAsync.when(
        loading: () => Stack(
          children: [
            _buildMapSkeleton(),
            Center(child: CircularProgressIndicator(color: primaryCyan)),
          ],
        ),
        error: (err, stack) => Center(child: Text('Error: $err')),
        data: (allData) {
          final filteredItems = allData.where((item) {
            final q = _searchQuery.toLowerCase();
            return item['name'].toString().toLowerCase().contains(q) || 
                   item['address'].toString().toLowerCase().contains(q);
          }).toList();

          return Stack(
            children: [
              // MAPA
              GoogleMap(
                onMapCreated: (ctrl) => _onMapCreated(ctrl, filteredItems),
                initialCameraPosition: CameraPosition(target: _center, zoom: 13.5),
                markers: _createMarkers(filteredItems),
                myLocationEnabled: true,
                myLocationButtonEnabled: false,
                zoomControlsEnabled: false,
                mapToolbarEnabled: false,
                compassEnabled: false,
                padding: const EdgeInsets.only(bottom: 60),
                onTap: (_) => setState(() => _selectedTicket = null),
              ),

              // HEADER SUPERIOR
              Positioned(top: 50, left: 20, right: 20, child: _buildHeader(isDark)),

              // BUSCADOR
              Positioned(top: 115, left: 20, right: 20, child: _buildSearchBar(isDark, filteredItems)),

              // INDICADOR DE RUTA (Actualizado: Tickets + Locales)
              Positioned(top: 180, left: 20, child: _buildRouteIndicator(isDark, allData)),

              // BOTÓN FLOTANTE
              Positioned(
                bottom: _selectedTicket != null ? 350 : 30,
                right: 16,
                child: FloatingActionButton(
                  mini: true,
                  backgroundColor: isDark ? const Color(0xFF131B2A) : Colors.white,
                  child: Icon(Icons.my_location, color: primaryCyan),
                  onPressed: () => mapController.animateCamera(CameraUpdate.newLatLngZoom(_center, 14.0)),
                ),
              ),

              // TARJETA DE DETALLE
              if (_selectedTicket != null)
                Positioned(
                  bottom: 16, left: 16, right: 16,
                  child: _buildTicketCard(isDark, primaryCyan),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildMapSkeleton() {
    return Container(color: Colors.grey[300]);
  }

  Widget _buildHeader(bool isDark) {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF131B2A) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10)],
      ),
      child: Row(
        children: [
          IconButton(
            icon: Icon(context.canPop() ? Icons.arrow_back : Icons.menu_rounded, 
                       color: isDark ? Colors.white : Colors.black),
            onPressed: () {
              if (context.canPop()) context.pop();
              else Scaffold.of(context).openDrawer();
            },
          ),
          const Expanded(
            child: Text('Mapa del Técnico',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          ),
          const AppUserAvatar(),
        ],
      ),
    );
  }

  Widget _buildSearchBar(bool isDark, List<Map<String, dynamic>> tickets) {
    return Container(
      height: 50,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF131B2A) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10)],
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (val) => setState(() => _searchQuery = val),
        style: TextStyle(color: isDark ? Colors.white : Colors.black),
        decoration: InputDecoration(
          hintText: 'Buscar local o dirección...',
          hintStyle: TextStyle(color: isDark ? Colors.grey[500] : Colors.grey[400], fontSize: 14),
          prefixIcon: Icon(Icons.search, color: isDark ? Colors.grey[400] : Colors.grey[600]),
          suffixIcon: _searchQuery.isNotEmpty 
            ? IconButton(icon: const Icon(Icons.clear, size: 20), onPressed: () {
                _searchController.clear();
                setState(() => _searchQuery = '');
              })
            : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 15),
        ),
      ),
    );
  }

  Widget _buildRouteIndicator(bool isDark, List<Map<String, dynamic>> items) {
    // Unificamos el conteo: Todas las paradas (Tickets + Sectores)
    int total = items.length;
    int visitados = items.where((t) => t['status'] == 'COMPLETADO' || t['status'] == 'CLOSED' || t['status'] == 'VISITADO').length;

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
          Text('Progreso: $visitados/$total locales',
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildTicketCard(bool isDark, Color cyanColor) {
    final cardColor = isDark ? const Color(0xFF131B2A) : Colors.white;
    final primaryText = isDark ? Colors.white : const Color(0xFF1E232C);
    final secondaryText = isDark ? Colors.grey.shade400 : Colors.grey.shade600;
    final redAlertColor = const Color(0xFFEF4444);

    final urgency = _selectedTicket!['urgency']?.toString() ?? 'NORMAL';
    final isUrgente = urgency == 'URGENTE' || urgency == 'HIGH';
    final type = _selectedTicket!['type'] ?? 'ticket';
    final distance = _selectedTicket!['distance'] ?? '---';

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
                  color: (isUrgente ? redAlertColor : cyanColor).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(type == 'sector' ? 'LOCAL REGISTRADO' : urgency, 
                  style: TextStyle(color: isUrgente ? redAlertColor : cyanColor, fontSize: 10, fontWeight: FontWeight.bold)
                ),
              ),
              IconButton(icon: const Icon(Icons.close, size: 20), onPressed: () => setState(() => _selectedTicket = null)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_selectedTicket!['name'], style: TextStyle(color: primaryText, fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.location_on_outlined, color: secondaryText, size: 14),
                        const SizedBox(width: 4),
                        Expanded(child: Text(_selectedTicket!['address'] ?? 'Sin dirección', style: TextStyle(color: secondaryText, fontSize: 13), maxLines: 1, overflow: TextOverflow.ellipsis)),
                      ],
                    ),
                  ],
                ),
              ),
              _buildDistanceBadge(distance, cyanColor),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade100, borderRadius: BorderRadius.circular(12)),
            child: Row(
              children: [
                Icon(type == 'sector' ? Icons.store_outlined : Icons.build_circle_outlined, color: cyanColor, size: 20),
                const SizedBox(width: 12),
                Expanded(child: Text(_selectedTicket!['issue'] ?? 'Sin detalles', style: TextStyle(color: primaryText, fontSize: 13, fontWeight: FontWeight.w600))),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                flex: 2,
                child: SizedBox(
                  height: 52,
                  child: OutlinedButton(
                    onPressed: () => context.push('/simple-profile'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: cyanColor,
                      side: BorderSide(color: cyanColor, width: 1.5),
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
                    onPressed: () => _openNavigationApp(_selectedTicket!['lat'] ?? 0, _selectedTicket!['lng'] ?? 0),
                    icon: const Icon(Icons.navigation_rounded, color: Colors.white),
                    label: const Text('Navegar', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                    style: ElevatedButton.styleFrom(backgroundColor: cyanColor, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDistanceBadge(String distance, Color cyanColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: cyanColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(distance, style: TextStyle(color: cyanColor, fontWeight: FontWeight.bold, fontSize: 18)),
          Text('DISTANCIA', style: TextStyle(color: cyanColor, fontSize: 9, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
