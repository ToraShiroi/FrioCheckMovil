import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nfc_manager/nfc_manager.dart';

class NfcScanScreen extends StatefulWidget {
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
  State<NfcScanScreen> createState() => _NfcScanScreenState();
}

class _NfcScanScreenState extends State<NfcScanScreen> {
  bool _isScanning = true;
  String _statusMessage = 'Buscando señal NFC...';

  @override
  void initState() {
    super.initState();
    _startRealNfcScan();
  }

  @override
  void dispose() {
    NfcManager.instance.stopSession();
    super.dispose();
  }

  // --- 1. EXTRACCIÓN DE ID DEL TAG ---
  String _extractTagId(NfcTag tag) {
    try {
      dynamic tagData = tag.data;
      List<dynamic>? rawBytes;

      final probes = [
        () => tagData.id,
        () => tagData.identifier,
        () => tagData.uid,
        () => tagData.nfca?.identifier,
        () => tagData.mifare?.identifier,
      ];

      for (var probe in probes) {
        try {
          var result = probe();
          if (result != null && result is Iterable) {
            rawBytes = result.toList();
            break; 
          }
        } catch (_) {}
      }

      if (rawBytes != null && rawBytes.isNotEmpty) {
        return rawBytes.map((e) => (e as int).toRadixString(16).padLeft(2, '0').toUpperCase()).join(':');
      }
      return 'NO_ID_RAW'; 
    } catch (e) {
      return 'ERROR_LECTURA'; 
    }
  }

  // --- 2. SESIÓN DE ESCANEO (CORREGIDA CON POLLING OPTIONS) ---
  void _startRealNfcScan() async {
    bool isAvailable = await NfcManager.instance.isAvailable();
    if (!isAvailable) {
      setState(() {
        _statusMessage = 'NFC no disponible o apagado';
        _isScanning = false;
      });
      return;
    }

    // startSession requiere obligatoriamente pollingOptions en versiones actuales
    NfcManager.instance.startSession(
      pollingOptions: {
        NfcPollingOption.iso14443,
        NfcPollingOption.iso15693,
        NfcPollingOption.iso18092,
      },
      onDiscovered: (NfcTag tag) async {
        String scannedId = _extractTagId(tag);
        NfcManager.instance.stopSession();

        if (!mounted) return;
        setState(() => _isScanning = false);

        if (scannedId.startsWith('NO_ID') || scannedId.startsWith('ERROR')) {
          _showSnackBar('Error al leer el tag NFC.', Colors.orange);
          _retryScan();
          return;
        }

        // --- LÓGICA DE REDIRECCIÓN UNIFICADA (MAYÚSCULAS) ---
        final String role = (widget.extra?['role'] ?? 'VENDOR').toString().toUpperCase();
        final String? nextRoute = widget.extra?['nextRoute'];

        if (widget.isEndingVisit) {
          // --- ESCENARIO: CHECK-OUT (SALIDA) ---
          String expected = widget.expectedNfcId?.trim().toLowerCase() ?? '';
          String scanned = scannedId.trim().toLowerCase();

          if (scanned == expected && expected.isNotEmpty) {
            _showSnackBar('Visita finalizada correctamente.', Colors.green);
            
            if (role == 'TECHNICIAN') {
              context.go('/technician-dashboard');
            } else if (role == 'DRIVER' || role == 'TRANSPORTISTA') {
              context.go('/transport-dashboard');
            } else {
              context.go('/home'); // Vendedor / Default
            }
          } else {
            _showSnackBar('Tag incorrecto para esta salida.', Colors.redAccent);
            _retryScan();
          }
        } else {
          // --- ESCENARIO: CHECK-IN (ENTRADA) ---
          _showSnackBar('Activo detectado: $scannedId', Colors.green);
          
          if (nextRoute != null) {
            final finalRoute = nextRoute.replaceAll(':id', scannedId);
            context.pushReplacement(finalRoute, extra: scannedId);
          } else if (role == 'TECHNICIAN') {
            context.pushReplacement('/technician-visit/$scannedId');
          } else if (role == 'DRIVER' || role == 'TRANSPORTISTA') {
            context.pushReplacement('/transport-delivery/$scannedId');
          } else {
            context.pushReplacement('/customer-visit', extra: scannedId);
          }
        }
      },
    );
  }

  void _retryScan() {
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _isScanning = true;
          _statusMessage = 'Reintentando escaneo...';
        });
        _startRealNfcScan();
      }
    });
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(message, style: const TextStyle(fontWeight: FontWeight.bold)),
      backgroundColor: color,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final role = (widget.extra?['role'] ?? 'VENDOR').toString().toUpperCase();
    
    // Colores según Rol
    Color highlightColor;
    if (role == 'TECHNICIAN' || role == 'DRIVER' || role == 'TRANSPORTISTA') {
      highlightColor = isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8);
    } else {
      highlightColor = isDark ? const Color(0xFF00E5FF) : const Color(0xFFE85D04);
    }

    final backgroundColor = isDark ? const Color(0xFF09101C) : const Color(0xFFF8F9FA);
    final cardBgColor = isDark ? const Color(0xFF131B2A) : Colors.white;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: isDark ? Colors.white : Colors.black),
          onPressed: () => context.pop(),
        ),
        title: Text(
          widget.isEndingVisit ? 'FINALIZAR VISITA' : 'ESCANEAR NFC', 
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, letterSpacing: 1.2)
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            const SizedBox(height: 20),
            Text(
              'Aproxima el teléfono al activo',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black, height: 1.1),
            ),
            const Spacer(),
            
            Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 240, height: 240,
                  decoration: BoxDecoration(
                    color: highlightColor.withOpacity(0.05),
                    shape: BoxShape.circle,
                  ),
                ),
                Container(
                  width: 180, height: 180,
                  decoration: BoxDecoration(
                    color: cardBgColor,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(color: highlightColor.withOpacity(0.2), blurRadius: 30, spreadRadius: 5)
                    ],
                  ),
                  child: Center(
                    child: _isScanning 
                      ? CircularProgressIndicator(color: highlightColor, strokeWidth: 6)
                      : Icon(Icons.nfc, size: 80, color: highlightColor),
                  ),
                ),
              ],
            ),
            
            const Spacer(),
            
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.sensors, color: highlightColor, size: 20),
                const SizedBox(width: 10),
                Text(_statusMessage, style: TextStyle(color: highlightColor, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 40),
            
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton.icon(
                onPressed: () => context.push('/manual-entry', extra: {
                  'isEndingVisit': widget.isEndingVisit,
                  'role': role
                }),
                icon: Icon(Icons.keyboard_outlined, color: isDark ? Colors.black : highlightColor),
                label: Text(
                  'INGRESO MANUAL', 
                  style: TextStyle(color: isDark ? Colors.black : highlightColor, fontWeight: FontWeight.bold)
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: isDark ? highlightColor : highlightColor.withOpacity(0.1),
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}