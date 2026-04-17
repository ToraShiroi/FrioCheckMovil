import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../services/api_service.dart';

class SimpleCustomerProfileScreen extends ConsumerStatefulWidget {
  final String clientId;
  const SimpleCustomerProfileScreen({super.key, required this.clientId});

  @override
  ConsumerState<SimpleCustomerProfileScreen> createState() => _SimpleCustomerProfileScreenState();
}

class _SimpleCustomerProfileScreenState extends ConsumerState<SimpleCustomerProfileScreen> {
  bool _isLoading = true;
  Map<String, dynamic>? _storeData;
  List<dynamic> _machines = [];
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final results = await Future.wait([
        ApiService().getStoreById(widget.clientId),
        ApiService().getMachinesByStoreId(widget.clientId),
      ]);

      if (!mounted) return;

      setState(() {
        _storeData = results[0] as Map<String, dynamic>?;
        _machines = results[1] as List<dynamic>? ?? [];
        _isLoading = false;
        if (_storeData == null) {
          // Si no encontramos el store por ID, intentamos usar los fallbacks del marcador si se pasara, 
          // pero aquí confiamos en el ID del API.
          _errorMessage = "No se encontró el detalle del local.";
        }
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = "Error al conectar con el servidor.";
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _makeCall(String phone) async {
    if (phone == '---' || phone.isEmpty) return;
    final cleanPhone = phone.replaceAll(RegExp(r'\s+'), '').replaceAll('(', '').replaceAll(')', '');
    final Uri telUri = Uri.parse("tel:$cleanPhone");
    if (await canLaunchUrl(telUri)) {
      await launchUrl(telUri);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final backgroundColor = isDark ? const Color(0xFF09101C) : const Color(0xFFF8F9FA);
    final cardColor = isDark ? const Color(0xFF131B2A) : Colors.white;
    final primaryText = isDark ? Colors.white : const Color(0xFF1E232C);
    final secondaryText = isDark ? Colors.grey.shade400 : Colors.grey.shade600;
    final primaryCyan = isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8);

    if (_isLoading) {
      return Scaffold(
        backgroundColor: backgroundColor,
        appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0, leading: const BackButton()),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_errorMessage != null) {
      return Scaffold(
        backgroundColor: backgroundColor,
        appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0, leading: const BackButton()),
        body: Center(child: Text(_errorMessage!, style: TextStyle(color: primaryText))),
      );
    }

    final String name = _storeData?['name'] ?? 'Local sin nombre';
    final String address = _storeData?['address'] ?? 'Sin dirección';
    
    // Búsqueda robusta de encargado
    final String manager = _storeData?['contact_name'] ?? 
                           _storeData?['manager_name'] ?? 
                           _storeData?['manager'] ?? 
                           _storeData?['contactName'] ?? 
                           'No especificado';
    
    // Búsqueda robusta de teléfono
    final String phone = _storeData?['phone'] ?? 
                         _storeData?['phone_number'] ?? 
                         _storeData?['retailerPhone'] ?? 
                         _storeData?['contact_phone'] ?? 
                         '---';

    final String externalId = _storeData?['external_id'] ?? _storeData?['id']?.toString() ?? widget.clientId;

    debugPrint('DEBUG FICHA: Datos cargados del Store -> $_storeData');

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: primaryCyan),
          onPressed: () => context.pop(),
        ),
        title: Text('Ficha del Cliente',
            style: TextStyle(color: primaryText, fontSize: 18, fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. CABECERA DEL CLIENTE
            Row(
              children: [
                Container(
                  width: 60, height: 60,
                  decoration: BoxDecoration(
                    color: primaryCyan.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: primaryCyan, width: 1),
                  ),
                  child: Icon(Icons.storefront, color: primaryCyan, size: 30),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name,
                          style: TextStyle(color: primaryText, fontSize: 20, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text('ID: #$externalId • Activo',
                          style: TextStyle(color: primaryCyan, fontSize: 12, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),

            // 2. UBICACIÓN Y CONTACTO
            Text('INFORMACIÓN GENERAL',
                style: TextStyle(color: secondaryText, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade200),
              ),
              child: Column(
                children: [
                  _buildInfoRow(
                      icon: Icons.location_on_outlined,
                      label: 'Dirección',
                      value: address,
                      primaryText: primaryText, secondaryText: secondaryText, iconColor: primaryCyan),
                  const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Divider(height: 1)),
                  _buildInfoRow(
                      icon: Icons.person_outline,
                      label: 'Encargado',
                      value: manager,
                      primaryText: primaryText, secondaryText: secondaryText, iconColor: primaryCyan),
                  const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Divider(height: 1)),
                  _buildInfoRow(
                      icon: Icons.phone_outlined,
                      label: 'Teléfono',
                      value: phone,
                      primaryText: primaryText, secondaryText: secondaryText, iconColor: primaryCyan,
                      trailing: (phone != '---') ? IconButton(
                        icon: Icon(Icons.call, color: primaryCyan, size: 20),
                        onPressed: () => _makeCall(phone),
                      ) : null),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // 3. MÁQUINAS INSTALADAS
            Text('ACTIVOS REGISTRADOS (${_machines.length})',
                style: TextStyle(color: secondaryText, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
            const SizedBox(height: 12),
            if (_machines.isEmpty)
               Text('No hay activos registrados para este local.', style: TextStyle(color: secondaryText, fontSize: 13))
            else
              ..._machines.map((m) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade200),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: primaryCyan.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(Icons.kitchen, color: primaryCyan, size: 28),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(m['model'] ?? m['name'] ?? 'Activo FrioCheck',
                                style: TextStyle(color: primaryText, fontSize: 14, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 4),
                            Text('Serie: ${m['serialNumber'] ?? m['serial'] ?? 'N/A'}',
                                style: TextStyle(color: secondaryText, fontSize: 11)),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Icon(Icons.check_circle, 
                                     color: m['status'] == 'repair' ? Colors.orange : const Color(0xFF10B981), 
                                     size: 14),
                                const SizedBox(width: 4),
                                Text(m['status'] == 'repair' ? 'En Reparación' : 'Operativa',
                                    style: TextStyle(
                                        color: m['status'] == 'repair' ? Colors.orange : const Color(0xFF10B981),
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold)),
                              ],
                            )
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              )).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon, 
    required String label, 
    required String value,
    required Color primaryText, 
    required Color secondaryText, 
    required Color iconColor,
    Widget? trailing
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(icon, color: iconColor, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(color: secondaryText, fontSize: 11)),
              const SizedBox(height: 2),
              Text(value,
                  style: TextStyle(color: primaryText, fontSize: 14, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
        if (trailing != null) trailing,
      ],
    );
  }
}
