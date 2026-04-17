import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:FrioCheck/features/shared/domain/map_marker_model.dart';
import 'package:FrioCheck/features/shared/providers/map_markers_provider.dart';
import 'package:FrioCheck/features/shared/presentation/widgets/frio_check_map_view.dart';

class CarrierRouteScreen extends ConsumerStatefulWidget {
  final String? filterName;
  const CarrierRouteScreen({super.key, this.filterName});

  @override
  ConsumerState<CarrierRouteScreen> createState() => _CarrierRouteScreenState();
}

class _CarrierRouteScreenState extends ConsumerState<CarrierRouteScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    if (widget.filterName != null) {
      _searchController.text = widget.filterName!;
      _searchQuery = widget.filterName!;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final markersAsync = ref.watch(carrierMapMarkersProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return markersAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, stack) => Center(child: Text('Error: $err')),
      data: (allMarkers) {
        final filteredMarkers = allMarkers.where((m) {
          final q = _searchQuery.toLowerCase();
          return m.id.toLowerCase().contains(q) || m.title.toLowerCase().contains(q) || m.address.toLowerCase().contains(q);
        }).toList();

        int entregados = allMarkers.where((m) => m.status == MapMarkerStatus.completed).length;

        return FrioCheckMapView(
          markers: filteredMarkers,
          showProgress: true,
          progressLabel: 'Progreso: $entregados/${allMarkers.length} paradas',
          searchBar: _buildSearchBar(isDark),
          onProfileTapped: (marker) {
            context.push('/carrier-client-profile/${marker.id}');
          },
        );
      },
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
        onChanged: (val) => setState(() => _searchQuery = val),
        style: TextStyle(color: isDark ? Colors.white : Colors.black),
        decoration: InputDecoration(
          hintText: 'Buscar entrega o dirección...',
          hintStyle: TextStyle(color: isDark ? Colors.grey[500] : Colors.grey[400], fontSize: 14),
          prefixIcon: const Icon(Icons.search, color: Color(0xFF00B4D8)),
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
}
