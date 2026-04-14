import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../auth/providers/auth_provider.dart';
import '../../../services/api_service.dart';
import 'dart:convert';
import '../../../core/platform/location_service.dart';
import '../../tecnico/dashboard/presentation/technician_visit_provider.dart';
import '../presentation/nfc_scan_controller.dart'; // Para nfcRepositoryProvider

// Nota: Asegúrate de que estos providers existan en tu lógica de estado
// final scannedMachineProvider = StateProvider<Map<String, dynamic>?>((ref) => null);
// final hasScannedProvider = StateProvider<bool>((ref) => false);

class NfcScanScreen extends ConsumerStatefulWidget {
  final bool isEndingVisit;
  final String? expectedNfcId;
  final Map<String, dynamic>? extra;

  const NfcScanScreen({
    super.key,
    this.isEndingVisit = false,
    this.expectedNfcId,
    this.extra,
  });

  @override
  ConsumerState<NfcScanScreen> createState() => _NfcScanScreenState();
}

class _NfcScanScreenState extends ConsumerState<NfcScanScreen> {
  bool _isScanning = true;
  bool _isProcessingScan = false; // "Seguro" para evitar escaneo doble
  String _statusMessage = 'Buscando señal NFC...';

  @override
  void initState() {
    super.initState();
    _startRealNfcScan();
  }

  @override
  void dispose() {
    ref.read(nfcRepositoryProvider).cancelScan();
    super.dispose();
  }



  // --- LÓGICA DE VALIDACIÓN ---

  Future<void> _validateNfcWithBackend(String scannedId) async {
    final String role = widget.extra?['role'] ?? 'vendedor';
    final String? nextRoute = widget.extra?['nextRoute'];
    
    // Función ayudante para saber a qué dashboard volver según el rol
    String getDashboardRoute(String r) {
      if (r == 'technician') return '/technician-dashboard';
      if (r == 'carrier') return '/carrier-dashboard';
      if (r == 'minorista') return '/retailer-dashboard';
      return '/home'; // vendedor u otro
    }

    // 1. Obtener ubicación para trazabilidad de Horvex
    double? lat, lng;
    try {
      final position = await LocationService().getCurrentLocation();
      lat = position.latitude;
      lng = position.longitude;
    } catch (_) {}

    debugPrint('DEBUG NFC DIAGNOSTICO: Iniciando validación para UID: $scannedId');
    
    // 2. Llamada al ApiService (Endpoint simplificado por UID)
    final result = await ApiService().scanMachineByNfc(scannedId, lat, lng);
    
    if (!mounted) return;

    if (result == null) {
      _showSnackBar('Error de conexión. Intenta nuevamente.', Colors.red);
      _retryScan();
      return;
    }

    final found = result['found'] ?? false;
    final error = result['error'];

    if (found) {
      final machineData = result['machine'];
      final String machineName = machineData['name'] ?? machineData['location_name'] ?? 'Cliente sin nombre';
      
      // Guardar en estado global
      ref.read(scannedMachineProvider.notifier).state = machineData;
      _showSnackBar('Validado: $machineName', Colors.green);

      final bool isMachineExit = widget.extra?['isMachineExit'] ?? false;
      final String? machineId = widget.extra?['machineId'];

      if (isMachineExit && machineId != null) {
        ref.read(technicianVisitProvider.notifier).markAsReady(machineId);
        _showSnackBar('Máquina finalizada correctamente.', Colors.green);
        context.pop(); 
        context.pop(); 
        return;
      }

      if (widget.isEndingVisit) {
        // Lógica de Salida de VISITA
        String expected = widget.expectedNfcId?.trim().toLowerCase() ?? '';
        String scanned = scannedId.trim().toLowerCase();
        if (scanned == expected && expected.isNotEmpty) {
          _showSnackBar('Visita finalizada exitosamente.', Colors.green);
          context.go(getDashboardRoute(role));
        } else {
          _showSnackBar('Tarjeta incorrecta para salida.', Colors.redAccent);
          _retryScan();
        }
      } else {
        // Lógica de Entrada
        ref.read(hasScannedProvider.notifier).state = true;
        
        if (role == 'technician' && nextRoute != null && nextRoute.contains('/asset/')) {
          final mId = nextRoute.split('/').last;
          ref.read(technicianVisitProvider.notifier).markAsInProgress(mId);
        }

        if (nextRoute != null) {
          context.pushReplacement(nextRoute, extra: scannedId);
        } else {
          if (role == 'technician') {
            context.pushReplacement('/technician-visit/$scannedId');
          } else {
            context.pushReplacement('/customer-visit', extra: scannedId);
          }
        }
      }
    } else {
      _showSnackBar(error ?? 'Tag no reconocido. Intenta nuevamente', Colors.red);
      _retryScan();
    }
  }

  void _startRealNfcScan() async {
    setState(() {
      _isScanning = true;
      _statusMessage = 'Aproxime un tag NFC...';
      _isProcessingScan = false;
    });

    try {
      final nfcRepo = ref.read(nfcRepositoryProvider);
      
      // Usar lectura NDEF nativa (Motor ReaderMode de MainActivity.kt)
      final content = await nfcRepo.readNdef();
      
      if (_isProcessingScan) return; // Bloqueo anti-rebote interno
      
      if (!mounted) return;

      if (content == null || content.isEmpty) {
        _showSnackBar('No se encontró información en el tag.', Theme.of(context).colorScheme.error);
        _retryScan();
        return;
      }

      setState(() {
        _isProcessingScan = true;
        _isScanning = false;
      });

      // Parsear contenido JSON
      final data = jsonDecode(content);
      final uid = (data['uid'] ?? data['nfc_id'] ?? data['nfcId'])?.toString();

      if (uid == null) {
        _showSnackBar('Tag no válido para FrioCheck.', Theme.of(context).colorScheme.error);
        _retryScan();
        return;
      }

      await _validateNfcWithBackend(uid);
    } catch (e) {
      if (!mounted) return;
      debugPrint('Error en escaneo nativo: $e');
      _showSnackBar('Error de lectura: $e', Theme.of(context).colorScheme.error);
      _retryScan();
    }
  }

  void _retryScan() {
    _isProcessingScan = false; // Liberamos el seguro para un nuevo intento manual
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _isScanning = true;
          _statusMessage = 'Intentando leer de nuevo...';
        });
        _startRealNfcScan();
      }
    });
  }

  void _showTestModeDialog() {
    final TextEditingController testController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('MODO PRUEBA (Backend Real)'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Ingresa un ID que exista en tu nueva Base de Datos para simular el escaneo:'),
            const SizedBox(height: 16),
            TextField(
              controller: testController,
              decoration: const InputDecoration(
                hintText: 'Ej: eda94cc6-2f1b-465c-8881-6d479c2ab452',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('CANCELAR')),
          ElevatedButton(
            onPressed: () {
              final id = testController.text.trim();
              if (id.isNotEmpty) {
                Navigator.pop(context);
                setState(() => _isScanning = false);
                _validateNfcWithBackend(id);
              }
            },
            child: const Text('VALIDAR'),
          ),
        ],
      ),
    );
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(message),
      backgroundColor: color,
      behavior: SnackBarBehavior.floating,
      duration: const Duration(seconds: 3),
    ));
  }

  // --- INTERFAZ ---

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final role = widget.extra?['role'] ?? 'vendedor';
    final backgroundColor = isDark ? const Color(0xFF09101C) : const Color(0xFFF8F9FA);
    final textColor = colorScheme.onSurface;
    final highlightColor = isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8);
    final imageBgColor = isDark ? const Color(0xFF131B2A) : const Color(0xFFF4EBE1);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
            icon: Icon(Icons.arrow_back, color: textColor),
            onPressed: () => context.pop()),
        title: GestureDetector(
          onLongPress: _showTestModeDialog,
          child: Text(
            widget.isEndingVisit ? 'FINALIZAR VISITA' : 'CONFIRMAR CLIENTE',
            style: TextStyle(
                color: textColor,
                fontSize: 14,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.0)),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
              child: Column(
                children: [
                  const SizedBox(height: 8),
                  Text('Acerque su dispositivo a la\ntarjeta',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: textColor,
                          height: 1.2)),
                  const SizedBox(height: 40),
                  Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.bottomCenter,
                    children: [
                      Container(
                        width: 260,
                        height: 260,
                        decoration: BoxDecoration(
                            color: imageBgColor,
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(
                                  color: isDark
                                      ? Colors.black.withOpacity(0.5)
                                      : Colors.grey.withOpacity(0.1),
                                  blurRadius: 20,
                                  offset: const Offset(0, 10))
                            ]),
                        child: Center(
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                                color: isDark
                                    ? Colors.black.withOpacity(0.4)
                                    : Colors.transparent,
                                shape: BoxShape.circle,
                                boxShadow: isDark
                                    ? [
                                        BoxShadow(
                                            color: highlightColor.withOpacity(0.5),
                                            blurRadius: 20)
                                      ]
                                    : []),
                            child: _isScanning
                                ? CircularProgressIndicator(color: highlightColor)
                                : Icon(Icons.nfc, size: 60, color: highlightColor),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: -16,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                          decoration: BoxDecoration(
                              color: highlightColor,
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                    color: highlightColor.withOpacity(0.4),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4))
                              ]),
                          child: Text(
                              widget.isEndingVisit ? 'VERIFICANDO SALIDA' : 'ESCANEANDO',
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.0)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 48),
                  Text(
                    widget.isEndingVisit
                        ? 'Acerque su dispositivo a la tarjeta del cliente\npara registrar su salida de forma segura.'
                        : 'Acerque su dispositivo a la tarjeta del cliente\npara iniciar la visita de forma segura.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 14,
                        color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                        height: 1.5),
                  ),
                  const SizedBox(height: 32),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(_isScanning ? Icons.sensors : Icons.info_outline,
                          color: highlightColor, size: 20),
                      const SizedBox(width: 8),
                      Text(_statusMessage,
                          style: TextStyle(
                              color: highlightColor,
                              fontSize: 14,
                              fontWeight: FontWeight.bold)),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24.0, 0, 24.0, 24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextButton(
                  onPressed: () => context.push('/report-scan-issue'),
                  child: Text('Reportar problema de escaneo',
                      style: TextStyle(
                          color: highlightColor,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          decoration: TextDecoration.underline,
                          decorationColor: highlightColor)),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton.icon(
                    onPressed: () => context.pushReplacement('/manual-entry', extra: {
                      'isEndingVisit': widget.isEndingVisit,
                      'role': role,
                      'nextRoute': widget.extra?['nextRoute'],
                      'isMachineExit': widget.extra?['isMachineExit'],
                      'machineId': widget.extra?['machineId'],
                    }),
                    icon: Icon(Icons.edit_outlined,
                        color: isDark ? Colors.black : highlightColor),
                    label: Text(
                        isDark ? 'INGRESO MANUAL' : 'Ingresar manualmente',
                        style: TextStyle(
                            color: isDark ? Colors.black : highlightColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 16)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isDark ? highlightColor : highlightColor.withOpacity(0.1),
                      elevation: isDark ? 10 : 0,
                      shadowColor: isDark ? highlightColor.withOpacity(0.5) : Colors.transparent,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: OutlinedButton(
                      onPressed: () => context.pop(),
                      style: OutlinedButton.styleFrom(
                          side: BorderSide(
                              color: isDark ? Colors.white.withOpacity(0.1) : Colors.grey.shade300),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                      child: Text('Cancelar',
                          style: TextStyle(
                              color: isDark ? Colors.white : Colors.grey.shade700,
                              fontWeight: FontWeight.bold,
                              fontSize: 16))),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}