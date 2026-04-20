import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:signature/signature.dart';
import '../../shared/presentation/widgets/visual_log_picker.dart';
import '../../../services/api_service.dart';
import '../providers/truck_cargo_provider.dart';
import '../../../core/services/navigation_blocker.dart';

class CarrierVisitScreen extends ConsumerStatefulWidget {
  final String assetId;
  const CarrierVisitScreen({super.key, required this.assetId});

  @override
  ConsumerState<CarrierVisitScreen> createState() => _CarrierVisitScreenState();
}

class _CarrierVisitScreenState extends ConsumerState<CarrierVisitScreen> {
  bool _isLoading = true;
  Map<String, dynamic>? _assetData;
  String _logisticAction = 'ENTREGA'; // 'ENTREGA' o 'RETIRO'
  List<File> _evidenceImages = [];
  bool _isSaving = false;
  
  late Stopwatch _stopwatch;

  final SignatureController _signatureController = SignatureController(
    penStrokeWidth: 3,
    penColor: Colors.black,
    exportBackgroundColor: Colors.white,
  );

  @override
  void initState() {
    super.initState();
    // Solo configuramos el listener nativo
    NavigationBlocker.setupNativeListener(() {
      _showExitWarning();
    });

    _stopwatch = Stopwatch()..start();
    _loadAssetData();
  }

  @override
  void dispose() {
    _signatureController.dispose();
    _stopwatch.stop();
    super.dispose();
  }

  Future<void> _loadAssetData() async {
    try {
      final data = await ApiService().getMachineById(widget.assetId);
      setState(() {
        _assetData = data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _saveHandover() async {
    if (_evidenceImages.isEmpty) {
      _showErrorSnackBar('Por favor captura al menos una foto de evidencia');
      return;
    }

    if (_signatureController.isEmpty) {
      _showErrorSnackBar('Se requiere la firma del minorista');
      return;
    }

    // --- VALIDACIÓN DE CARGA (SEGURIDAD LOGÍSTICA) ---
    if (_logisticAction == 'ENTREGA') {
      final cargo = ref.read(truckCargoProvider);
      final isInTruck = cargo.any((item) => item.id == widget.assetId);
      
      if (!isInTruck) {
        _showErrorSnackBar('ERROR: No se encuentra dentro de la carga del camión.');
        return;
      }
    }

    setState(() => _isSaving = true);

    try {
      // Simular guardado
      await Future.delayed(const Duration(seconds: 2));

      if (mounted) {
        // ACTUALIZACIÓN DE INVENTARIO EN APP
        if (_logisticAction == 'RETIRO') {
          // Si retiramos, se suma al camión
          ref.read(truckCargoProvider.notifier).addItem(TruckItem(
            id: widget.assetId,
            name: _assetData?['model'] ?? _assetData?['name'] ?? 'Activo Retirado',
            serial: _assetData?['asset_sn'] ?? widget.assetId,
            originLabel: _assetData?['location_name'] ?? 'Punto de Retiro',
            status: 'A BORDO (RET)',
          ));
        } else {
          // Si entregamos, se elimina del camión
          ref.read(truckCargoProvider.notifier).removeItem(widget.assetId);
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Operación de $_logisticAction completada con éxito'),
            backgroundColor: Colors.green,
          ),
        );
        context.pop();
      }
    } catch (e) {
      _showErrorSnackBar('Error al guardar el movimiento');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<bool?> _showDoubleCheckDialog() {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF131B2A) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.help_outline, color: Color(0xFF00E5FF)),
            SizedBox(width: 12),
            Text('Confirmación'),
          ],
        ),
        content: Text('¿Deseas confirmar la $_logisticAction de este activo?',
                 style: const TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('CANCELAR', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00E5FF),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('CONFIRMAR', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _showExitWarning() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Theme.of(context).brightness == Brightness.dark
            ? const Color(0xFF131B2A)
            : Colors.white,
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Color(0xFF00E5FF)),
            SizedBox(width: 8),
            Text('Operación en curso'),
          ],
        ),
        content: const Text('Es necesario finalizar la visita/operación para salir.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('ENTENDIDO',
                  style: TextStyle(color: Color(0xFF00E5FF), fontWeight: FontWeight.bold))),
        ],
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.redAccent),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryCyan = isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8);
    final backgroundColor = isDark ? const Color(0xFF09101C) : const Color(0xFFF8F9FA);
    final cardColor = isDark ? const Color(0xFF131B2A) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF1E232C);

    if (_isLoading) {
      return Scaffold(
        backgroundColor: backgroundColor,
        body: const Center(child: CircularProgressIndicator(color: Color(0xFF00E5FF))),
      );
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        debugPrint('DEBUG NAV: Pop invoked in CarrierVisit. didPop: $didPop');
        if (didPop) return;
        _showExitWarning();
      },
      child: Scaffold(
        backgroundColor: backgroundColor,
        appBar: AppBar(
        title: const Text('Control de Logística', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.close, color: primaryCyan),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Cabecera del Activo
            Text('ACTIVO IDENTIFICADO', 
                 style: TextStyle(color: textColor.withOpacity(0.5), fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
            const SizedBox(height: 12),
            Container(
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
                    decoration: BoxDecoration(color: primaryCyan.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                    child: Icon(Icons.kitchen, color: primaryCyan, size: 28),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_assetData?['model'] ?? _assetData?['name'] ?? 'Activo Desconocido',
                             style: TextStyle(color: textColor, fontSize: 16, fontWeight: FontWeight.bold)),
                        Text('Serie: ${_assetData?['asset_sn'] ?? widget.assetId}',
                             style: TextStyle(color: textColor.withOpacity(0.6), fontSize: 12)),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // Refinamiento: TRAYECTO LOGÍSTICO
            Text('TRAYECTO DEL MOVIMIENTO', 
                 style: TextStyle(color: textColor.withOpacity(0.5), fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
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
                  _buildRouteNode('ORIGEN', 'Bodega Central FrioCheck', Icons.warehouse, primaryCyan, textColor),
                  Padding(
                    padding: const EdgeInsets.only(left: 10),
                    child: Container(width: 2, height: 20, color: primaryCyan.withOpacity(0.3)),
                  ),
                  _buildRouteNode('DESTINO', _assetData?['location_name'] ?? 'Local Destinatario', Icons.storefront, primaryCyan, textColor),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // Refinamiento: DETALLE DE CARGA
            Text('CARGA / ÍTEMS', 
                 style: TextStyle(color: textColor.withOpacity(0.5), fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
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
                   _buildItemRow('1', 'Equipo de Refrigeración (${_assetData?['model'] ?? 'FrioCheck'})', textColor),
                   const Divider(height: 24),
                   _buildItemRow('5', 'Cajas de Postres Mixtos', textColor),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // 2. Selección de Acción
            Text('TIPO DE MOVIMIENTO', 
                 style: TextStyle(color: textColor.withOpacity(0.5), fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
            const SizedBox(height: 12),
            Row(
              children: [
                _buildActionChip('ENTREGA', Icons.file_download_outlined, primaryCyan, textColor),
                const SizedBox(width: 12),
                _buildActionChip('RETIRO', Icons.file_upload_outlined, primaryCyan, textColor),
              ],
            ),

            const SizedBox(height: 32),

            // 3. Bitácora Visual (4 fotos)
            VisualLogPicker(
              assetId: widget.assetId,
              onImagesChanged: (images) => setState(() => _evidenceImages = images),
            ),

            const SizedBox(height: 32),

            // 4. Firma del Minorista
            Text('FIRMA DE CONFORMIDAD (RETAILER)', 
                 style: TextStyle(color: textColor.withOpacity(0.5), fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                color: Colors.white, 
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: primaryCyan.withOpacity(0.3)),
              ),
              child: Column(
                children: [
                  Signature(
                    controller: _signatureController,
                    height: 180,
                    backgroundColor: Colors.white,
                  ),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(16)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton.icon(
                          onPressed: () => _signatureController.clear(),
                          icon: const Icon(Icons.delete_outline, color: Colors.red, size: 18),
                          label: const Text('LIMPIAR FIRMA', style: TextStyle(color: Colors.red, fontSize: 12)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 48),

            // 5. Botón de Guardado
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _saveHandover,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryCyan,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  elevation: 0,
                ),
                child: _isSaving 
                  ? const CircularProgressIndicator(color: Colors.black)
                  : Text('CONFIRMAR ${_logisticAction}', 
                         style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 16)),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    ),
  );
}

  Widget _buildRouteNode(String label, String value, IconData icon, Color cyan, Color textColor) {
    return Row(
      children: [
        Icon(icon, color: cyan, size: 20),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(color: Colors.grey, fontSize: 9, fontWeight: FontWeight.bold)),
            Text(value, style: TextStyle(color: textColor, fontSize: 13, fontWeight: FontWeight.bold)),
          ],
        ),
      ],
    );
  }

  Widget _buildItemRow(String qty, String name, Color textColor) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(color: const Color(0xFF00E5FF).withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
          child: Text(qty, style: const TextStyle(color: Color(0xFF00E5FF), fontWeight: FontWeight.bold)),
        ),
        const SizedBox(width: 16),
        Expanded(child: Text(name, style: TextStyle(color: textColor, fontSize: 14))),
      ],
    );
  }

  Widget _buildActionChip(String label, IconData icon, Color cyan, Color textColor) {
    final isSelected = _logisticAction == label;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _logisticAction = label),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: isSelected ? cyan : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: isSelected ? cyan : Colors.grey.withOpacity(0.3)),
          ),
          child: Column(
            children: [
              Icon(icon, color: isSelected ? Colors.black : cyan, size: 24),
              const SizedBox(height: 4),
              Text(label, 
                   style: TextStyle(
                     color: isSelected ? Colors.black : textColor, 
                     fontWeight: FontWeight.bold,
                     fontSize: 12
                   )),
            ],
          ),
        ),
      ),
    );
  }
}
