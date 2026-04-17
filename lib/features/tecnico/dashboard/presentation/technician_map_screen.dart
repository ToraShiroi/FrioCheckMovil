import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:FrioCheck/features/shared/presentation/widgets/app_user_avatar.dart';
import 'package:FrioCheck/features/shared/presentation/app_drawer.dart';
import 'package:FrioCheck/features/shared/presentation/widgets/frio_check_map_view.dart';
import 'package:FrioCheck/features/shared/domain/map_marker_model.dart';
import 'package:FrioCheck/features/shared/providers/map_markers_provider.dart';

class TechnicianMapScreen extends ConsumerStatefulWidget {
  final String? filterName;
  const TechnicianMapScreen({super.key, this.filterName});

  @override
  ConsumerState<TechnicianMapScreen> createState() => _TechnicianMapScreenState();
}

class _TechnicianMapScreenState extends ConsumerState<TechnicianMapScreen> {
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
    final markersAsync = ref.watch(technicianMapMarkersProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF09101C) : const Color(0xFFF8F9FA),
      drawer: const AppDrawer(currentRoute: '/technician-map'),
      body: markersAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
        data: (allMarkers) {
          final filteredMarkers = allMarkers.where((m) {
            final q = _searchQuery.toLowerCase();
            return m.title.toLowerCase().contains(q) || m.address.toLowerCase().contains(q);
          }).toList();

          int visitados = allMarkers.where((m) => m.status == MapMarkerStatus.completed).length;

          return FrioCheckMapView(
            markers: filteredMarkers,
            showProgress: true,
            progressLabel: 'Progreso: $visitados/${allMarkers.length} locales',
            header: _buildHeader(isDark),
            searchBar: _buildSearchBar(isDark),
            onProfileTapped: (marker) {
              context.push('/simple-profile/${marker.id}');
            },
          );
        },
      ),
    );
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
}
