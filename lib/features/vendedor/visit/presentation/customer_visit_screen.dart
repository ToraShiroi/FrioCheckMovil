import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../../../services/api_service.dart';
import '../../../../core/services/navigation_blocker.dart';

class CustomerVisitScreen extends StatefulWidget {
  final String nfcId;
  final Map<String, dynamic>? preFetchedMachine;

  const CustomerVisitScreen({
    super.key, 
    required this.nfcId,
    this.preFetchedMachine,
  });

  @override
  State<CustomerVisitScreen> createState() => _CustomerVisitScreenState();
}

class _CustomerVisitScreenState extends State<CustomerVisitScreen> {
  bool _isVisitActive = true;
  bool _isLoading = true;
  Map<String, dynamic>? _customerData;
  Map<String, dynamic>? _storeDetails;
  int _machineCount = 0;
  List<dynamic> _localMachines = [];
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    // Solo configuramos el listener nativo (el observador maneja el bloqueo de hardware)
    NavigationBlocker.setupNativeListener(() {
      if (_isVisitActive) {
        _showExitWarning();
      } else {
        context.pop();
      }
    });
    _initialLoad();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _initialLoad() async {
    // Si ya tenemos la máquina (desde ingreso manual), cargamos el resto de inmediato
    if (widget.preFetchedMachine != null) {
      _customerData = widget.preFetchedMachine;
      await _loadAdditionalStoreData(_customerData!['storeId']?.toString());
    } else {
      await _loadCustomerData();
    }
  }

  Future<void> _loadCustomerData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final result = await ApiService().scanMachineByNfc(widget.nfcId, null, null);
      
      if (!mounted) return;

      if (result != null && result['found'] == true) {
        _customerData = result['machine'];
        // Una vez tenemos la máquina, buscamos los detalles del local
        await _loadAdditionalStoreData(_customerData!['storeId']?.toString());
      } else {
        setState(() {
          _errorMessage = result?['error'] ?? 'No se encontró información para este cliente.';
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error cargando perfil cliente: $e');
      if (mounted) {
        setState(() {
          _errorMessage = 'Error de conexión al recuperar el perfil.';
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _loadAdditionalStoreData(String? storeId) async {
    // Función de normalización interna para comparar nombres
    String _normalize(String text) => text.trim().toLowerCase()
        .replaceAll(RegExp(r'[áàäâ]'), 'a')
        .replaceAll(RegExp(r'[éèëê]'), 'e')
        .replaceAll(RegExp(r'[íìïî]'), 'i')
        .replaceAll(RegExp(r'[óòöô]'), 'o')
        .replaceAll(RegExp(r'[úùüû]'), 'u')
        .replaceAll(RegExp(r'[ñ]'), 'n');

    try {
      // 1. Cargamos el sector y TODAS las máquinas del tenant para el cruce por nombre
      final results = await Future.wait([
        (storeId != null && storeId.isNotEmpty) 
            ? ApiService().getStoreById(storeId) 
            : Future.value(null),
        ApiService().getAllMachines(),
      ]);

      if (!mounted) return;

      final Map<String, dynamic>? sectorData = results[0] as Map<String, dynamic>?;
      final List<dynamic> allMachines = results[1] as List<dynamic>? ?? [];

      // 2. Determinar el nombre del local para el filtro
      final currentStoreName = _normalize(
        _customerData?['storeName'] ?? 
        _customerData?['location_name'] ?? 
        sectorData?['name'] ?? 
        ''
      );

      debugPrint('DEBUG API: Filtrando vitrinas para nombre normalizado: "$currentStoreName"');

      // 3. Filtrar máquinas que compartan el mismo stores_name o storeId
      final filteredMachines = allMachines.where((m) {
        // Normalizamos los posibles campos de nombre de la máquina
        final mStoreName = _normalize(
          m['storeName'] ?? 
          m['stores_name'] ?? 
          (m['store'] != null ? m['store']['name'] : '') ?? 
          ''
        );

        final mStoreId = (m['storeId'] ?? m['store_id'] ?? '').toString();

        // Coincide si el nombre es igual O si el ID coincide
        bool matchByName = currentStoreName.isNotEmpty && mStoreName == currentStoreName;
        bool matchById = storeId != null && storeId.isNotEmpty && mStoreId == storeId;

        return matchByName || matchById;
      }).toList();

      setState(() {
        _storeDetails = sectorData;
        _localMachines = filteredMachines;
        _machineCount = filteredMachines.length;
        _isLoading = false;
      });
      
      debugPrint('DEBUG API: Conteo finalizado. Nombre: $currentStoreName, Vitrinas encontradas: $_machineCount');
    } catch (e) {
      debugPrint('Error crítico cargando detalles y máquinas: $e');
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showExitWarning() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Theme.of(context).brightness == Brightness.dark
            ? const Color(0xFF131B2A)
            : Colors.white,
        title: Row(
          children: [
            const Icon(Icons.warning_amber_rounded, color: Color(0xFF00E5FF)),
            const SizedBox(width: 8),
            Text('Visita en curso',
                style: TextStyle(
                    color: Theme.of(context).brightness == Brightness.dark
                        ? Colors.white
                        : Colors.black)),
          ],
        ),
        content: Text(
            'Es necesario finalizar la visita para salir.',
            style: TextStyle(
                color: Theme.of(context).brightness == Brightness.dark
                    ? Colors.grey.shade400
                    : Colors.grey.shade700)),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Entendido',
                  style: TextStyle(
                      color: Color(0xFF00E5FF), fontWeight: FontWeight.bold))),
        ],
      ),
    );
  }

  void _endVisit() {
    setState(() => _isVisitActive = false);
    
    // Obtenemos el ID del local para validación cruzada en el cierre
    final String? currentStoreId = _customerData?['storeId']?.toString() ?? _storeDetails?['id']?.toString();

    context.push('/nfc-scan',
        extra: {
          'isEndingVisit': true, 
          'expectedNfcId': widget.nfcId,
          'expectedStoreId': currentStoreId, // ANCLA DE SEGURIDAD
        });
  }

  void _showMachinesBottomSheet() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final backgroundColor = isDark ? const Color(0xFF131B2A) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF1E232C);
    final secondaryText = isDark ? Colors.grey.shade400 : Colors.grey.shade600;
    const primaryCyan = Color(0xFF00E5FF);

    showModalBottomSheet(
      context: context,
      backgroundColor: backgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: isDark ? Colors.white24 : Colors.black12,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  const Icon(Icons.kitchen, color: primaryCyan, size: 28),
                  const SizedBox(width: 12),
                  Text('Vitrinas Vinculadas',
                      style: TextStyle(
                          color: textColor,
                          fontSize: 18,
                          fontWeight: FontWeight.bold)),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: primaryCyan.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text('$_machineCount total',
                        style: const TextStyle(
                            color: primaryCyan,
                            fontSize: 12,
                            fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
              const Divider(height: 32),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: _localMachines.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final m = _localMachines[index];
                    final brand = m['brand'] ?? 'FrioCheck';
                    final model = m['model'] ?? m['name'] ?? 'Equipo sin modelo';
                    final serial = m['serialNumber'] ?? m['serial_number'] ?? 'Sin Serie';
                    final rawStatus = (m['status'] ?? '').toString().toUpperCase();
                    
                    // Mapeo inteligente de estado
                    String statusText = 'Desconocido';
                    Color statusColor = secondaryText;
                    IconData statusIcon = Icons.help_outline;

                    if (rawStatus == 'ACTIVE' || rawStatus == 'OPERATIVA' || rawStatus == 'ACTIVO') {
                      statusText = 'Operativa';
                      statusColor = const Color(0xFF10B981);
                      statusIcon = Icons.check_circle_rounded;
                    } else if (rawStatus == 'INACTIVE' || rawStatus == 'INACTIVA' || rawStatus == 'INACTIVO') {
                      statusText = 'Inactiva';
                      statusColor = const Color(0xFFEF4444);
                      statusIcon = Icons.error_rounded;
                    } else if (rawStatus == 'MAINTENANCE' || rawStatus == 'MANTENCION' || rawStatus == 'MANTENIMIENTO') {
                      statusText = 'En mantención';
                      statusColor = const Color(0xFFF59E0B);
                      statusIcon = Icons.settings_suggest_rounded;
                    }

                    return Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isDark ? Colors.white.withOpacity(0.03) : Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade200,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: primaryCyan.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.kitchen_rounded, color: primaryCyan, size: 22),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Marca: $brand',
                                    style: TextStyle(
                                        color: isDark ? Colors.white70 : Colors.black87,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold)),
                                Text(model,
                                    style: TextStyle(
                                        color: textColor,
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold)),
                                const SizedBox(height: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: primaryCyan.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text('S/N: $serial',
                                      style: const TextStyle(
                                          color: primaryCyan,
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          letterSpacing: 0.5)),
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Icon(statusIcon, color: statusColor, size: 16),
                              const SizedBox(height: 4),
                              Text(statusText,
                                  style: TextStyle(
                                      color: statusColor,
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: Theme.of(context).brightness == Brightness.dark ? const Color(0xFF09101C) : const Color(0xFFF8F9FA),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(color: Color(0xFF00E5FF)),
              const SizedBox(height: 16),
              Text('Consultando detalles del local...',
                  style: TextStyle(color: Colors.grey.shade500)),
            ],
          ),
        ),
      );
    }

    if (_errorMessage != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, color: Colors.red, size: 60),
                const SizedBox(height: 16),
                Text(_errorMessage!, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16)),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _initialLoad,
                    child: const Text('Reintentar'),
                  ),
                ),
                TextButton(
                  onPressed: () => context.pop(),
                  child: const Text('Volver'),
                )
              ],
            ),
          ),
        ),
      );
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;

    final backgroundColor =
        isDark ? const Color(0xFF09101C) : const Color(0xFFF8F9FA);
    final cardColor = isDark ? const Color(0xFF131B2A) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF1E232C);
    final headerColor =
        isDark ? const Color(0xFF1CB4D5) : const Color(0xFF1E232C);
    const orangeColor = Color(0xFF00E5FF);
    const redAlertColor = Color(0xFFEF4444);

    // Mapeo Inteligente de Datos:
    // 1. Nombre: Preferimos storeName de la máquina o name del Sector.
    final String locationName = _customerData?['storeName'] ?? _storeDetails?['name'] ?? _customerData?['location_name'] ?? 'Cliente Desconocido';
    
    // 2. Dirección: Preferimos la del sector, luego la de la máquina.
    final String address = _storeDetails?['address'] ?? _customerData?['address'] ?? _customerData?['storeAddress'] ?? 'Sin dirección registrada';
    
    // 3. Teléfono: Buscamos en todas las variantes posibles de nombres de campos
    final String phone = _storeDetails?['phone'] ?? 
                         _storeDetails?['contactPhone'] ?? 
                         _customerData?['phone'] ?? 
                         _customerData?['contactPhone'] ?? 
                         '+56 9 ---';
    
    // 4. Email: Buscamos en todas las variantes posibles
    final String email = _storeDetails?['email'] ?? 
                         _storeDetails?['contactEmail'] ?? 
                         _storeDetails?['storeEmail'] ?? 
                         _customerData?['email'] ?? 
                         _customerData?['storeEmail'] ?? 
                         'sin-email@friocheck.cl';
    
    // 5. ID:
    final String rawId = (_storeDetails?['id'] ?? _customerData?['storeId'] ?? 'N/A').toString();
    final String clientId = rawId.length > 8 ? rawId.substring(0, 8) : rawId;

    // 6. Coordenadas para el mapa decorativo
    final double lat = double.tryParse((_storeDetails?['latitude'] ?? _customerData?['store']?['latitude'] ?? _customerData?['latitude'] ?? '0').toString()) ?? 0.0;
    final double lng = double.tryParse((_storeDetails?['longitude'] ?? _customerData?['store']?['longitude'] ?? _customerData?['longitude'] ?? '0').toString()) ?? 0.0;
    final bool hasValidCoords = lat != 0.0 && lng != 0.0;

    return PopScope(
      canPop: !_isVisitActive,
      onPopInvokedWithResult: (bool didPop, dynamic result) {
        debugPrint('DEBUG NAV: Pop invoked in CustomerVisit. didPop: $didPop, isVisitActive: $_isVisitActive');
        if (didPop) return;
        _showExitWarning();
      },
      child: Scaffold(
        backgroundColor: backgroundColor,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          automaticallyImplyLeading: false,
          title: Text('Perfil del Cliente',
              style: TextStyle(
                  color: textColor, fontSize: 16, fontWeight: FontWeight.bold)),
          centerTitle: true,
        ),
        body: RefreshIndicator(
          onRefresh: _initialLoad,
          color: orangeColor,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
            child: Column(
              children: [
                Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: isDark
                              ? const LinearGradient(
                                  colors: [Color(0xFF1CB4D5), Color(0xFF00E5FF)])
                              : null,
                          color: isDark ? null : Colors.grey.shade200),
                      child: CircleAvatar(
                          radius: 45,
                          backgroundColor: Colors.grey.shade300,
                          child: const Icon(Icons.storefront,
                              size: 40, color: Colors.grey)),
                    ),
                    Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                          color: backgroundColor, shape: BoxShape.circle),
                      child: const CircleAvatar(
                          radius: 12,
                          backgroundColor: Color(0xFF00E5FF),
                          child:
                              Icon(Icons.check, color: Colors.white, size: 14)),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(locationName,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: textColor,
                        fontSize: 22,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text('ID Cliente: #$clientId',
                    style: TextStyle(
                        color: isDark ? const Color(0xFF1CB4D5) : orangeColor,
                        fontSize: 12,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 24),

                Row(
                   children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          context.push('/customer-history');
                        },
                        icon: const Icon(Icons.history,
                            color: Colors.white, size: 16),
                        label: const Text('Ver\nHistorial',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 11,
                                height: 1.1)),
                        style: ElevatedButton.styleFrom(
                            backgroundColor: orangeColor,
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12))),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          context.push('/catalog');
                        },
                        icon: const Icon(Icons.shopping_cart_outlined,
                            color: orangeColor, size: 16),
                        label: const Text('Realizar\nPedido',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                color: orangeColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 11,
                                height: 1.1)),
                        style: ElevatedButton.styleFrom(
                            backgroundColor: isDark
                                ? orangeColor.withOpacity(0.1)
                                : const Color(0xFFFEF0E6),
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12))),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => context.push('/mermas'),
                        icon: const Icon(Icons.delete_outline,
                            color: orangeColor, size: 16),
                        label: const Text('Mermas',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                color: orangeColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 11,
                                height: 1.1)),
                        style: ElevatedButton.styleFrom(
                            backgroundColor: isDark
                                ? orangeColor.withOpacity(0.1)
                                : const Color(0xFFFEF0E6),
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12))),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => context.push('/report-incident'),
                    icon: const Icon(Icons.warning_amber_rounded,
                        color: redAlertColor, size: 18),
                    label: const Text('Reportar Incidente',
                        style: TextStyle(
                            color: redAlertColor, fontWeight: FontWeight.bold)),
                    style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        backgroundColor: redAlertColor.withOpacity(0.05),
                        side: BorderSide(color: redAlertColor.withOpacity(0.5)),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12))),
                  ),
                ),
                const SizedBox(height: 12),

                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _endVisit,
                    icon: const Icon(Icons.check_circle, color: orangeColor, size: 18),
                    label: const Text('Finalizar Visita',
                        style: TextStyle(
                            color: orangeColor, fontWeight: FontWeight.bold)),
                    style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        side: BorderSide(
                            color: isDark
                                ? Colors.white.withOpacity(0.1)
                                : Colors.grey.shade300),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12))),
                  ),
                ),
                const SizedBox(height: 32),

                _buildSectionTitle('INFORMACIÓN DE CONTACTO', headerColor),
                Container(
                  decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                          color: isDark
                              ? Colors.white.withOpacity(0.05)
                              : Colors.grey.shade200)),
                  child: Column(
                    children: [
                      ListTile(
                        leading: _buildIconBox(Icons.phone, isDark, orangeColor),
                        title: Text('Teléfono',
                            style: TextStyle(
                                color: Colors.grey.shade500, fontSize: 10)),
                        subtitle: Text(phone,
                            style: TextStyle(
                                color: textColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 14)),
                        trailing:
                            const Icon(Icons.message, color: orangeColor, size: 20),
                      ),
                      Divider(
                          color: isDark
                              ? Colors.white.withOpacity(0.05)
                              : Colors.grey.shade200,
                          height: 1),
                      ListTile(
                        leading: _buildIconBox(Icons.email, isDark, orangeColor),
                        title: Text('Email',
                            style: TextStyle(
                                color: Colors.grey.shade500, fontSize: 10)),
                        subtitle: Text(email,
                            style: TextStyle(
                                color: textColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 14)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                _buildSectionTitle('UBICACIÓN', headerColor),
                Container(
                  decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                          color: isDark
                              ? Colors.white.withOpacity(0.05)
                              : Colors.grey.shade200)),
                  child: Column(
                    children: [
                      Container(
                        height: 140,
                        width: double.infinity,
                        decoration: BoxDecoration(
                            color: isDark
                                ? const Color(0xFF1E2A38)
                                : const Color(0xFFE2E8F0),
                            borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(16))),
                        child: ClipRRect(
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                          child: hasValidCoords
                              ? GoogleMap(
                                  initialCameraPosition: CameraPosition(
                                    target: LatLng(lat, lng),
                                    zoom: 15,
                                  ),
                                  markers: {
                                    Marker(
                                      markerId: const MarkerId('store_location'),
                                      position: LatLng(lat, lng),
                                    ),
                                  },
                                  zoomControlsEnabled: false,
                                  myLocationButtonEnabled: false,
                                  compassEnabled: false,
                                  mapToolbarEnabled: false,
                                  zoomGesturesEnabled: false,
                                  scrollGesturesEnabled: false,
                                  tiltGesturesEnabled: false,
                                  rotateGesturesEnabled: false,
                                  onMapCreated: (GoogleMapController controller) {
                                    if (isDark) {
                                      // Opcional: Aplicar estilo oscuro si existe un JSON de estilo
                                    }
                                  },
                                )
                              : const Center(
                                  child: Icon(Icons.location_off_outlined,
                                      color: orangeColor, size: 40)),
                        ),
                      ),
                      ListTile(
                        leading: const Icon(Icons.map, color: orangeColor),
                        title: Text(address,
                            style: TextStyle(
                                color: textColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 13)),
                        subtitle: Text('Dirección verificada del local',
                            style: TextStyle(
                                color: Colors.grey.shade500, fontSize: 11)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                _buildSectionTitle('DETALLES DEL NEGOCIO', headerColor),
                Row(
                  children: [
                    Expanded(
                        child: InkWell(
                          onTap: _showMachinesBottomSheet,
                          borderRadius: BorderRadius.circular(16),
                          child: _buildDetailCard(
                              'VITRINAS',
                              '$_machineCount Unidades',
                              Icons.kitchen,
                              cardColor,
                              textColor,
                              isDark,
                              orangeColor,
                              trailing: const Icon(Icons.info_outline, size: 14, color: orangeColor),
                          ),
                        )),
                    const SizedBox(width: 12),
                    Expanded(
                        child: _buildDetailCard(
                            'ÚLTIMA VISITA',
                            'Hoy',
                            Icons.calendar_today,
                            cardColor,
                            textColor,
                            isDark,
                            orangeColor)),
                  ],
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Align(
          alignment: Alignment.centerLeft,
          child: Text(title,
              style: TextStyle(
                  color: color,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.0))),
    );
  }

  Widget _buildIconBox(IconData icon, bool isDark, Color orangeColor) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
          color:
              isDark ? orangeColor.withOpacity(0.1) : const Color(0xFFFEF0E6),
          borderRadius: BorderRadius.circular(8)),
      child: Icon(icon, color: orangeColor, size: 18),
    );
  }

  Widget _buildDetailCard(String title, String value, IconData icon,
      Color cardColor, Color textColor, bool isDark, Color orangeColor, {Widget? trailing}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
              color: isDark
                  ? Colors.white.withOpacity(0.05)
                  : Colors.grey.shade200)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(icon, color: orangeColor, size: 14),
                  const SizedBox(width: 6),
                  Text(title,
                      style: TextStyle(
                          color: Colors.grey.shade500,
                          fontSize: 10,
                          fontWeight: FontWeight.bold)),
                ],
              ),
              if (trailing != null) trailing,
            ],
          ),
          const SizedBox(height: 8),
          Text(value,
              style: TextStyle(
                  color: textColor, fontSize: 16, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
