import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nfc_manager/nfc_manager.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/providers/auth_provider.dart';

class NfcScanScreen extends ConsumerStatefulWidget {
  final bool isEndingVisit;
  final String? expectedNfcId;
  final Map<String, dynamic>? extra; // Recibe rol, nextRoute, etc.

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

  // --- 1. EXTRACCIÓN DINÁMICA DE ID ---
  String _extractTagId(NfcTag tag) {
    try {
      dynamic tagData = tag.data;
      List<dynamic>? rawBytes;

      final probes = [
        () => tagData.id,
        () => tagData.identifier,
        () => tagData.uid,
        () => tagData.nfca?.identifier,
        () => tagData.nfca?.id,
        () => tagData.mifare?.identifier,
        () => tagData.mifareClassic?.identifier,
        () => tagData.isodep?.identifier,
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
        return rawBytes
            .map((e) =>
                (e as int).toRadixString(16).padLeft(2, '0').toUpperCase())
            .join(':');
      }

      return 'NO_ID_RAW';
    } catch (e) {
      return 'ERROR_LECTURA';
    }
  }

  // --- 2. LÓGICA DE VALIDACIÓN CON POLLING OPTIONS ---
  void _startRealNfcScan() async {
    bool isAvailable = await NfcManager.instance.isAvailable();
    if (!isAvailable) {
      setState(() {
        _statusMessage = 'NFC apagado o no disponible';
        _isScanning = false;
      });
      return;
    }

    NfcManager.instance.startSession(
      pollingOptions: {
        NfcPollingOption.iso14443,
        NfcPollingOption.iso15693,
        NfcPollingOption.iso18092,
      },
      onDiscovered: (NfcTag tag) async {
        String scannedId = _extractTagId(tag);
        print("DEBUG NFC: Rol detectado -> ${widget.extra?['role']}");
        print("DEBUG NFC: Ruta siguiente -> ${widget.extra?['nextRoute']}");
        NfcManager.instance.stopSession();

        if (!mounted) return;
        setState(() => _isScanning = false);

        if (scannedId.startsWith('NO_ID') || scannedId.startsWith('ERROR')) {
          _showSnackBar('Error al leer la tarjeta.', Colors.orange);
          _retryScan();
          return;
        }

        // --- LÓGICA DE NAVEGACIÓN SEGÚN PARÁMETROS Y ROL ---
        final String role = widget.extra?['role'] ?? 'vendedor';
        final String? nextRoute = widget.extra?['nextRoute'];

        if (widget.isEndingVisit) {
          // --- LÓGICA DE CHECK-OUT ---
          String expected = widget.expectedNfcId?.trim().toLowerCase() ?? '';
          String scanned = scannedId.trim().toLowerCase();

          if (scanned == expected && expected.isNotEmpty) {
            _showSnackBar('Visita finalizada exitosamente.', Colors.green);

            // Redirección según rol al salir
            if (role == 'technician') {
              context.go('/technician-dashboard');
            } else if (role == 'transportista') {
              context.go('/transport-dashboard');
            } else {
              context.go('/home');
            }
          } else {
            _showSnackBar('Tarjeta incorrecta para salida.', Colors.redAccent);
            _retryScan();
          }
        } else {
          // --- LÓGICA DE CHECK-IN (INICIO DE VISITA) ---
          _showSnackBar('Cliente detectado.', Colors.green);

          // Activar que ya se escaneó para mostrar opciones de gestion
          ref.read(hasScannedProvider.notifier).state = true;

          // PRIORIDAD 1: Si enviamos una ruta específica (Técnico / Transportista)
          if (nextRoute != null) {
            context.pushReplacement(nextRoute, extra: scannedId);
          }
          // PRIORIDAD 2: Si no hay ruta pero sabemos que es técnico
          else if (role == 'technician') {
            context.pushReplacement('/technician-visit/$scannedId');
          }
          // PRIORIDAD 3: Por defecto es Vendedor
          else {
            context.pushReplacement('/customer-visit', extra: scannedId);
          }
        }
      },
    );
  }

  void _retryScan() {
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        setState(() {
          _isScanning = true;
          _statusMessage = 'Intentando leer de nuevo...';
        });
        _startRealNfcScan();
      }
    });
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(message),
      backgroundColor: color,
      behavior: SnackBarBehavior.floating,
      duration: const Duration(seconds: 2),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Obtenemos el rol para el color de la interfaz
    final role = widget.extra?['role'] ?? 'vendedor';

    final backgroundColor =
        isDark ? const Color(0xFF09101C) : const Color(0xFFF8F9FA);
    final textColor = colorScheme.onSurface;

    // El color de realce se adapta al rol: Cyan para técnicos/transporte, Naranja para ventas
    Color highlightColor;
    if (role == 'technician' || role == 'transportista') {
      highlightColor =
          isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8);
    } else {
      highlightColor =
          isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8);
    }

    final imageBgColor =
        isDark ? const Color(0xFF131B2A) : const Color(0xFFF4EBE1);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
            icon: Icon(Icons.arrow_back, color: textColor),
            onPressed: () => context.pop()),
        title: Text(
            widget.isEndingVisit ? 'FINALIZAR VISITA' : 'CONFIRMAR CLIENTE',
            style: TextStyle(
                color: textColor,
                fontSize: 14,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.0)),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding:
                  const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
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
                                            color:
                                                highlightColor.withOpacity(0.5),
                                            blurRadius: 20)
                                      ]
                                    : []),
                            child: _isScanning
                                ? CircularProgressIndicator(
                                    color: highlightColor)
                                : Icon(Icons.nfc,
                                    size: 60, color: highlightColor),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: -16,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 24, vertical: 8),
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
                              widget.isEndingVisit
                                  ? 'VERIFICANDO SALIDA'
                                  : 'ESCANEANDO',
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
                        color: isDark
                            ? Colors.grey.shade400
                            : Colors.grey.shade600,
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
                  child: Text(
                    'Reportar problema de escaneo',
                    style: TextStyle(
                        color: highlightColor,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        decoration: TextDecoration.underline,
                        decorationColor: highlightColor),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton.icon(
                    onPressed: () => context.push('/manual-entry', extra: {
                      'isEndingVisit': widget.isEndingVisit,
                      'role': role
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
                      backgroundColor: isDark
                          ? highlightColor
                          : highlightColor.withOpacity(0.1),
                      elevation: isDark ? 10 : 0,
                      shadowColor: isDark
                          ? highlightColor.withOpacity(0.5)
                          : Colors.transparent,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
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
                              color: isDark
                                  ? Colors.white.withOpacity(0.1)
                                  : Colors.grey.shade300),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16))),
                      child: Text('Cancelar',
                          style: TextStyle(
                              color:
                                  isDark ? Colors.white : Colors.grey.shade700,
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
