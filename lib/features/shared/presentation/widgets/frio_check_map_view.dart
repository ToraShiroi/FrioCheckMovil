import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:FrioCheck/features/shared/domain/map_marker_model.dart';
import 'package:FrioCheck/core/theme/app_theme.dart';

/// Unifica la visualización de mapas en todo el ecosistema FrioCheck.
/// Maneja estilos, marcadores, permisos y navegación externa.
class FrioCheckMapView extends StatefulWidget {
  final List<FrioCheckMapMarker> markers;
  final LatLng? initialCenter;
  final bool showProgress;
  final String? progressLabel;
  final Widget? header;
  final Widget? searchBar;
  final Function(FrioCheckMapMarker)? onMarkerSelected;
  final Function(FrioCheckMapMarker)? onProfileTapped;

  const FrioCheckMapView({
    super.key,
    required this.markers,
    this.initialCenter,
    this.showProgress = false,
    this.progressLabel,
    this.header,
    this.searchBar,
    this.onMarkerSelected,
    this.onProfileTapped,
  });

  @override
  State<FrioCheckMapView> createState() => _FrioCheckMapViewState();
}

class _FrioCheckMapViewState extends State<FrioCheckMapView> {
  GoogleMapController? _mapController;
  FrioCheckMapMarker? _selectedMarker;
  bool _isInitialCenteringDone = false;

  @override
  void didUpdateWidget(FrioCheckMapView oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Si la lista de marcadores cambia (ej: por búsqueda), nos centramos en el primero si no hay selección
    if (widget.markers.isNotEmpty && widget.markers.length != oldWidget.markers.length && _selectedMarker == null) {
      _centerOnPosition(widget.markers.first.position);
    }
  }

  void _centerOnPosition(LatLng pos) {
    _mapController?.animateCamera(CameraUpdate.newLatLngZoom(pos, 14.0));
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

  Set<Marker> _buildMarkers() {
    return widget.markers.map((m) {
      return Marker(
        markerId: MarkerId(m.id),
        position: m.position,
        icon: BitmapDescriptor.defaultMarkerWithHue(m.markerHue),
        onTap: () {
          setState(() => _selectedMarker = m);
          if (widget.onMarkerSelected != null) widget.onMarkerSelected!(m);
          _mapController?.animateCamera(
            CameraUpdate.newLatLng(LatLng(m.position.latitude - 0.005, m.position.longitude)),
          );
        },
      );
    }).toSet();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cyanColor = isDark ? AppTheme.primaryCyanDark : AppTheme.primaryCyanLight;
    final surfaceColor = isDark ? AppTheme.surfaceDark : Colors.white;

    final LatLng santiago = const LatLng(-33.4489, -70.6693);
    final LatLng center = widget.initialCenter ?? (widget.markers.isNotEmpty ? widget.markers.first.position : santiago);

    return Scaffold(
      body: Stack(
        children: [
          // 1. EL MAPA
          GoogleMap(
            initialCameraPosition: CameraPosition(target: center, zoom: 13.0),
            onMapCreated: (controller) {
              _mapController = controller;
              if (widget.markers.isNotEmpty && !_isInitialCenteringDone) {
                _centerOnPosition(center);
                _isInitialCenteringDone = true;
              }
            },
            markers: _buildMarkers(),
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            mapToolbarEnabled: false,
            compassEnabled: false,
            onTap: (_) => setState(() => _selectedMarker = null),
            padding: const EdgeInsets.only(bottom: 60),
          ),

          // 2. HEADER PERSONALIZADO
          if (widget.header != null)
            Positioned(top: 50, left: 20, right: 20, child: widget.header!),

          // 3. BUSCADOR PERSONALIZADO
          if (widget.searchBar != null)
            Positioned(top: 115, left: 20, right: 20, child: widget.searchBar!),

          // 4. INDICADOR DE PROGRESO
          if (widget.showProgress && widget.progressLabel != null)
            Positioned(
              top: widget.searchBar != null ? 180 : 115,
              left: 20,
              child: _buildRouteIndicator(isDark, cyanColor, surfaceColor),
            ),

          // 5. BOTÓN MI UBICACIÓN
          Positioned(
            bottom: _selectedMarker != null ? 350 : 30,
            right: 16,
            child: FloatingActionButton(
              mini: true,
              backgroundColor: surfaceColor,
              child: Icon(Icons.my_location, color: cyanColor),
              onPressed: () {
                // En un caso real pediría la ubicación actual a Geolocator
                _centerOnPosition(center);
              },
            ),
          ),

          // 6. TARJETA DE DETALLE UNIFICADA
          if (_selectedMarker != null)
            Positioned(
              bottom: 24, left: 16, right: 16,
              child: _buildDetailCard(isDark, cyanColor, surfaceColor),
            ),
        ],
      ),
    );
  }

  Widget _buildRouteIndicator(bool isDark, Color cyanColor, Color surfaceColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: surfaceColor.withOpacity(0.9),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: cyanColor.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.alt_route, color: cyanColor, size: 16),
          const SizedBox(width: 8),
          Text(widget.progressLabel!,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Future<void> _makeCall(String phone) async {
    final cleanPhone = phone.replaceAll(RegExp(r'\s+'), '').replaceAll('(', '').replaceAll(')', '');
    final Uri telUri = Uri.parse("tel:$cleanPhone");
    try {
      if (await canLaunchUrl(telUri)) {
        await launchUrl(telUri);
      } else {
        throw 'No se pudo lanzar la llamada';
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error al intentar llamar: $e")),
        );
      }
    }
  }

  Widget _buildDetailCard(bool isDark, Color cyanColor, Color surfaceColor) {
    final primaryText = isDark ? Colors.white : AppTheme.textDark;
    final secondaryText = Colors.grey.shade500;
    
    String label = "DETALLES";
    IconData taskIcon = Icons.info_outline;
    
    switch (_selectedMarker!.type) {
      case MapMarkerType.repair: label = "URGENCIA TÉCNICA"; taskIcon = Icons.build_circle_outlined; break;
      case MapMarkerType.maintenance: label = "MANTENIMIENTO"; taskIcon = Icons.settings_suggest_outlined; break;
      case MapMarkerType.delivery: label = "ENTREGA"; taskIcon = Icons.local_shipping_outlined; break;
      case MapMarkerType.pickup: label = "RETIRO"; taskIcon = Icons.inventory_2_outlined; break;
      case MapMarkerType.store: label = "LOCAL REGISTRADO"; taskIcon = Icons.store_outlined; break;
      case MapMarkerType.warehouse: label = "CENTRO DE DISTRIBUCIÓN"; taskIcon = Icons.warehouse_outlined; break;
    }

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(32),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(isDark ? 0.4 : 0.1), blurRadius: 20, offset: const Offset(0, 5))],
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
                decoration: BoxDecoration(color: _selectedMarker!.statusColor.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                child: Text(label, style: TextStyle(color: _selectedMarker!.statusColor, fontSize: 10, fontWeight: FontWeight.bold)),
              ),
              IconButton(icon: const Icon(Icons.close, size: 20), onPressed: () => setState(() => _selectedMarker = null)),
            ],
          ),
          const SizedBox(height: 12),
          // 1. Cabecera con Título y enlace a Perfil
          Row(
            children: [
              Expanded(
                child: Text(_selectedMarker!.title, 
                  style: TextStyle(color: primaryText, fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: -0.5)),
              ),
              if (widget.onProfileTapped != null)
                TextButton.icon(
                  onPressed: () => widget.onProfileTapped!(_selectedMarker!),
                  icon: Icon(Icons.account_circle_outlined, size: 16, color: cyanColor),
                  label: Text('Ver Ficha', style: TextStyle(color: cyanColor, fontSize: 13, fontWeight: FontWeight.w600)),
                  style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 8)),
                ),
            ],
          ),
          const SizedBox(height: 4),
          // 2. Dirección
          Row(
            children: [
              Icon(Icons.location_on_rounded, color: cyanColor.withOpacity(0.6), size: 16),
              const SizedBox(width: 8),
              Expanded(child: Text(_selectedMarker!.address, style: TextStyle(color: secondaryText, fontSize: 13), maxLines: 1, overflow: TextOverflow.ellipsis)),
            ],
          ),
          const SizedBox(height: 20),
          // 3. Información de Contacto / Encargado
          if (_selectedMarker!.contactName != null || _selectedMarker!.phoneNumber != null)
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('ENCARGADO', style: TextStyle(color: secondaryText, fontSize: 9, fontWeight: FontWeight.bold)),
                      Text(_selectedMarker!.contactName ?? 'No especificado', style: TextStyle(color: primaryText, fontSize: 14, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
                if (_selectedMarker!.phoneNumber != null)
                  ElevatedButton.icon(
                    onPressed: () => _makeCall(_selectedMarker!.phoneNumber!),
                    icon: const Icon(Icons.call, size: 16, color: Colors.white),
                    label: const Text('Llamar', style: TextStyle(color: Colors.white, fontSize: 12)),
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF10B981), elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                  ),
              ],
            ),
          const SizedBox(height: 20),
          // 4. Detalle de tarea (si existe) + Distancia
          if (_selectedMarker!.mainTaskText != null)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: cyanColor.withOpacity(0.05), borderRadius: BorderRadius.circular(14)),
              child: Row(
                children: [
                  Icon(taskIcon, color: cyanColor, size: 24),
                  const SizedBox(width: 12),
                  Expanded(child: Text(_selectedMarker!.mainTaskText!, style: TextStyle(color: primaryText, fontSize: 13, fontWeight: FontWeight.w500))),
                  if (_selectedMarker!.distanceText != null)
                     Text('${_selectedMarker!.distanceText} KM', style: TextStyle(color: cyanColor, fontWeight: FontWeight.bold, fontSize: 14)),
                ],
              ),
            ),
          const SizedBox(height: 24),
          // 5. Botón de Navegación Principal
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton.icon(
              onPressed: () => _openNavigationApp(_selectedMarker!.position.latitude, _selectedMarker!.position.longitude),
              icon: const Icon(Icons.navigation_rounded, color: Colors.white, size: 24),
              label: const Text(' COMENZAR RUTA', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
              style: ElevatedButton.styleFrom(backgroundColor: cyanColor, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)), elevation: 4, shadowColor: cyanColor.withOpacity(0.4)),
            ),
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
          Text('KM', style: TextStyle(color: cyanColor, fontSize: 9, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
