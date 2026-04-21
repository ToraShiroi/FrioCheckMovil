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

  // Esta pantalla es el corazón del sistema de proximidad.
  // Se encarga de capturar el ID del tag NFC (NDEF o UID) y validarlo contra el backend.
  const NfcScanScreen({
    super.key,
    this.isEndingVisit = false, // ¿Estamos entrando o saliendo del local?
    this.expectedNfcId,         // Si venimos de la ruta, ya sabemos qué tag esperamos.
    this.extra,                 // Datos extra como el rol del usuario o la máquina específica.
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
    debugPrint('DEBUG NFC: InitState ejecutado');
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startRealNfcScan();
    });
  }

  @override
  void dispose() {
    debugPrint('DEBUG NFC: Dispose ejecutado');
    try {
      ref.read(nfcRepositoryProvider).cancelScan();
    } catch (e) {
      debugPrint('DEBUG NFC: Error al cancelar en dispose: $e');
    }
    super.dispose();
  }



  // --- LÓGICA DE VALIDACIÓN CON BACKEND ---
  // Una vez que tenemos el ID del tag, le preguntamos al servidor si es válido y a qué activo pertenece.
  Future<void> _validateNfcWithBackend(String scannedId) async {
    debugPrint('DEBUG NFC: 1. Iniciando _validateNfcWithBackend para ID: $scannedId');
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
      debugPrint('DEBUG NFC: 2. Ubicación capturada: $lat, $lng');
    } catch (e) {
      debugPrint('DEBUG NFC: 2. Error capturando ubicación (no crítico): $e');
    }

    debugPrint('DEBUG NFC: 3. Llamando API scanMachineByNfc...');
    
    // Capturamos el messenger ANTES del await
    final messenger = ScaffoldMessenger.of(context);

    // 2. Llamada al ApiService (Endpoint simplificado por UID)
    final result = await ApiService().scanMachineByNfc(scannedId, lat, lng);
    
    if (!mounted) return;

    if (result == null) {
      debugPrint('DEBUG NFC: ERROR - Resultado de API es nulo');
      _showMessengerSnackBar(messenger, 'Error de conexión. Intenta nuevamente.', Colors.red);
      _retryScan();
      return;
    }

    final found = result['found'] ?? false;
    final error = result['error'];
    debugPrint('DEBUG NFC: 4. Resultado API -> found: $found, error: $error');

    if (found) {
      final machineData = result['machine'];
      final String machineName = machineData['name'] ?? machineData['location_name'] ?? 'Cliente sin nombre';
      final String machineIdFromApi = machineData['id']?.toString() ?? '';
      
      // --- DIAGNÓSTICO DE VALIDACIÓN ---
      final String expectedNfc = widget.expectedNfcId?.trim().toLowerCase() ?? '';
      final String expectedMachineId = widget.extra?['machineId']?.toString().toLowerCase() ?? '';
      final String scannedUid = scannedId.trim().toLowerCase();

      debugPrint('DEBUG NFC: 5. Verificando correspondencia:');
      debugPrint('           - Escaneado: $scannedUid vs Esperado NFC: $expectedNfc');
      debugPrint('           - API MachineID: $machineIdFromApi vs Esperado ID: $expectedMachineId');

      // 1. Verificación por Tag ID: ¿Es el tag literal que esperábamos?
      if (expectedNfc.isNotEmpty && scannedUid != expectedNfc) {
        debugPrint('DEBUG NFC: ERROR de correspondencia por TAG');
        _showSnackBar('Tag incorrecto. Este tag pertenece a otra máquina.', Colors.redAccent);
        _retryScan();
        return;
      }

      // 2. Verificación por Machine ID (Refuerzo de seguridad)
      // Si navegamos desde un detalle específico, el ID de la máquina resuelta DEBE ser el mismo.
      if (expectedMachineId.isNotEmpty && machineIdFromApi.toLowerCase() != expectedMachineId) {
        debugPrint('DEBUG NFC: ERROR de correspondencia por MachineID');
        _showMessengerSnackBar(messenger, 'Error: El tag escaneado no corresponde a la máquina seleccionada.', Colors.redAccent);
        _retryScan();
        return;
      }

      // 3. Verificación por Store ID (ANCLA DE LOCAL)
      final String? expectedStoreId = widget.extra?['expectedStoreId']?.toString();
      final String? machineStoreId = machineData['storeId']?.toString() ?? machineData['store_id']?.toString();
      
      if (expectedStoreId != null && machineStoreId != expectedStoreId) {
        debugPrint('DEBUG NFC: ERROR de seguridad - Local no coincide (Esperado: $expectedStoreId, Real: $machineStoreId)');
        _showMessengerSnackBar(messenger, 'Error: Este activo no pertenece al local de la visita actual.', Colors.redAccent);
        _retryScan();
        return;
      }

      debugPrint('DEBUG NFC: 6. Validación exitosa. Procediendo...');
      // Guardar en estado global
      ref.read(scannedMachineProvider.notifier).state = machineData;
      _showMessengerSnackBar(messenger, 'Validado: $machineName', Colors.green);

      final bool isMachineExit = widget.extra?['isMachineExit'] ?? false;
      final String? machineId = widget.extra?['machineId'];

      if (isMachineExit && machineId != null) {
        ref.read(technicianVisitProvider.notifier).markAsReady(machineId);
        _showMessengerSnackBar(messenger, 'Máquina finalizada correctamente.', Colors.green);
        context.pop(); // Cierra NfcScan
        context.pop(); // Cierra AssetScreen
        context.pop(); // Cierra TechnicianMachineDetailScreen (Pre-inspección)
        return;
      }

      if (widget.isEndingVisit) {
        // Lógica de Salida de VISITA (Ya validado por el bloque superior, pero mantenemos por claridad)
        _showMessengerSnackBar(messenger, 'Visita finalizada exitosamente.', Colors.green);
        context.go(getDashboardRoute(role));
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
            context.pushReplacement('/technician-visit/$scannedId', extra: {'machine': machineData});
          } else if (role == 'carrier' || role == 'DRIVER') {
            context.pushReplacement('/carrier-visit/$scannedId');
          } else {
            context.pushReplacement('/customer-visit', extra: scannedId);
          }
        }
      }
    } else {
      debugPrint('DEBUG NFC: ERROR - Máquina no encontrada');
      _showSnackBar(error ?? 'Tag no reconocido. Intenta nuevamente', Colors.red);
      _retryScan();
    }
  }

  // Paso fundamental: Iniciar el hardware de NFC.
  void _startRealNfcScan() async {
    debugPrint('DEBUG NFC: [LLAMADA] _startRealNfcScan invocado');
    if (!mounted) {
      debugPrint('DEBUG NFC: [SKIP] _startRealNfcScan ignorado (no montado)');
      return;
    }
    
    setState(() {
      _isScanning = true;
      _statusMessage = 'Aproxime un tag NFC...';
      _isProcessingScan = false;
    });

    final messenger = ScaffoldMessenger.of(context);
    final errorColor = Theme.of(context).colorScheme.error;

    try {
      final nfcRepo = ref.read(nfcRepositoryProvider);
      
      // Limpieza preventiva para evitar bloqueos del ReaderMode de Android
      debugPrint('DEBUG NFC: [PASO 0] Cancelando escaneos previos...');
      await nfcRepo.cancelScan();
      
      debugPrint('DEBUG NFC: [PASO 1] Iniciando lectura con nfcRepo.readNdef()...');
      String? content = await nfcRepo.readNdef();
      debugPrint('DEBUG NFC: [PASO 2] nfcRepo.readNdef() retornó: "$content"');
      
      if (!mounted) return;

      // SI NDEF FALLA -> Intentamos por UID puro (Respaldo técnico)
      if (content == null || content.isEmpty) {
        debugPrint('DEBUG NFC: [INFO] NDEF vacío. Intentando captura de UID (scanNfc)...');
        content = await nfcRepo.scanNfc();
        debugPrint('DEBUG NFC: [PASO 2b] nfcRepo.scanNfc() retornó UID: "$content"');
      }

      if (_isProcessingScan) {
        debugPrint('DEBUG NFC: [SKIP] Ya se está procesando un escaneo (Race Condition).');
        return;
      }
      
      if (!mounted) return;

      if (content == null || content.isEmpty) {
        debugPrint('DEBUG NFC: [ERROR] El tag no devolvió contenido ni UID.');
        _showMessengerSnackBar(messenger, 'No se detectó un tag válido.', errorColor);
        _retryScan();
        return;
      }

      setState(() {
        _isProcessingScan = true;
        _isScanning = false;
      });

      debugPrint('DEBUG NFC: [PASO 3] Procesando ID de entrada...');
      String? uid;
      
      // Intentamos parsear como JSON (Formato FrioCheck PRO)
      try {
        final data = jsonDecode(content);
        uid = (data['uid'] ?? data['nfc_id'] ?? data['nfcId'])?.toString();
        debugPrint('DEBUG NFC: JSON detectado. UID extraído: $uid');
      } catch (e) {
        // Si no es JSON, asumimos que el contenido es el ID directo (Formato FrioCheck LITE o UID físico)
        uid = content.trim(); 
        debugPrint('DEBUG NFC: No es JSON. Usando contenido plano: $uid');
      }

      if (uid == null || uid.isEmpty) {
        debugPrint('DEBUG NFC: [ERROR] No se pudo determinar el UID.');
        _showMessengerSnackBar(messenger, 'ID de tag no reconocido.', errorColor);
        _retryScan();
        return;
      }

      debugPrint('DEBUG NFC: [PASO 4] Validando UID contra Backend: $uid');
      await _validateNfcWithBackend(uid);
    } catch (e) {
      if (!mounted) return;
      debugPrint('DEBUG NFC: [EXCEPTION] en proceso nativo: $e');
      _showMessengerSnackBar(messenger, 'Problema con el lector: $e', errorColor);
      _retryScan();
    }
  }

  void _retryScan() {
    debugPrint('DEBUG NFC: [REINTENTO] Programando nuevo intento en 2s...');
    _isProcessingScan = false;
    
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _isScanning = true;
          _statusMessage = 'Preparando lector...';
        });
        _startRealNfcScan();
      } else {
        debugPrint('DEBUG NFC: [REINTENTO SKIP] El usuario ya no está en la pantalla.');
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

  void _showMessengerSnackBar(ScaffoldMessengerState messenger, String message, Color color) {
    messenger.showSnackBar(SnackBar(
      content: Text(message),
      backgroundColor: color,
      behavior: SnackBarBehavior.floating,
      duration: const Duration(seconds: 3),
    ));
  }

  void _showSnackBar(String message, Color color) {
    if (!mounted) return;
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
    debugPrint('DEBUG NFC: Build método ejecutado');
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
                      'expectedStoreId': widget.extra?['expectedStoreId'], // Propagar ancla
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