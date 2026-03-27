import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nfc_manager/nfc_manager.dart';
import 'dart:convert';
import 'dart:typed_data';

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
  String _statusMessage = 'Aproxima el teléfono al activo';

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



  // --- BUSCADOR RECURSIVO DE BYTES ---
  // Esta función busca la cadena '{"id":' en cualquier parte de la memoria
  String _findJsonInMap(Map<dynamic, dynamic> map) {
    // Primero, verificar si hay NDEF data
    if (map.containsKey('ndef')) {
      final ndefData = map['ndef'];
      if (ndefData is Map) {
        final records = ndefData['records'];
        if (records is List) {
          for (var record in records) {
            if (record is Map) {
              final payload = record['payload'];
              final type = record['type'];
              if (payload is List<int> && type is List<int> && type.length == 1 && type[0] == 84) { // 'T' for text
                try {
                  if (payload.isNotEmpty) {
                    int status = payload[0];
                    int langLen = status & 0x3F; // bits 0-5
                    int textStart = 1 + langLen;
                    if (textStart < payload.length) {
                      String text = utf8.decode(payload.sublist(textStart), allowMalformed: true);
                      if (text.contains('{"id":')) {
                        int start = text.indexOf('{');
                        int end = text.lastIndexOf('}');
                        if (start != -1 && end != -1) {
                          return text.substring(start, end + 1);
                        }
                      }
                    }
                  }
                } catch (_) {}
              }
            }
          }
        }
      }
    }

    // Si no encontró en NDEF, buscar recursivamente en otros lugares
    for (var value in map.values) {
      if (value is Map) {
        String result = _findJsonInMap(value);
        if (result.isNotEmpty) return result;
      } else if (value is List<int> || value is Uint8List) {
        try {
          String decoded = utf8.decode(value as List<int>, allowMalformed: true);
          if (decoded.contains('{"id":')) {
            int start = decoded.indexOf('{');
            int end = decoded.lastIndexOf('}');
            if (start != -1 && end != -1) return decoded.substring(start, end + 1);
          }
        } catch (_) {}
      } else if (value is List) {
        for (var item in value) {
          if (item is Map) {
            String result = _findJsonInMap(item);
            if (result.isNotEmpty) return result;
          }
        }
      }
    }
    return '';
  }

  void _startRealNfcScan() async {
    bool isAvailable = await NfcManager.instance.isAvailable();
    if (!isAvailable) {
      setState(() { _statusMessage = 'NFC no disponible'; _isScanning = false; });
      return;
    }

    NfcManager.instance.startSession(
      pollingOptions: {NfcPollingOption.iso14443, NfcPollingOption.iso15693},
      onDiscovered: (NfcTag tag) async {
        String rawJson = '';
        
        try {
          // Intentamos convertir tag.data a un mapa real para inspeccionarlo
          final data = tag.data;
          print('DEBUG NFC: tag.data = $data');
          if (data is Map) {
            rawJson = _findJsonInMap(data);
          }
        } catch (e) {
          debugPrint('Error en mapeo de datos: $e');
        }

        await NfcManager.instance.stopSession();
        if (!mounted) return;

        if (rawJson.isEmpty) {
          _showSnackBar('El tag no tiene formato FrioCheck', Colors.orange);
          return _retryScan();
        }

        try {
          // Parsear el JSON
          final Map<String, dynamic> ndefData = jsonDecode(rawJson);
          
          final String scannedId = (ndefData['id']?.toString() ?? '').trim().toUpperCase();
          final String role = (widget.extra?['role'] ?? 'VENDOR').toString().toUpperCase();

          if (widget.expectedNfcId != null && !widget.isEndingVisit) {
            String expected = widget.expectedNfcId!.toUpperCase().trim();
            if (scannedId == expected || (ndefData['sn']?.toString().toUpperCase() == expected)) {
              _showSnackBar('Verificado: $scannedId', Colors.green);
              if (mounted) Navigator.pop(context, true);
            } else {
              _showSnackBar('Tag incorrecto', Colors.redAccent);
              _retryScan();
            }
          } else if (widget.isEndingVisit) {
            _showSnackBar('Visita finalizada', Colors.green);
            context.go(role == 'TECHNICIAN' ? '/technician-dashboard' : '/home');
          } else {
            setState(() => _isScanning = false);
            context.pushReplacement(
              role == 'TECHNICIAN' ? '/technician-visit/$scannedId' : '/customer-visit',
              extra: scannedId
            );
          }
        } catch (e) {
          _showSnackBar('Error al parsear datos del tag', Colors.redAccent);
          _retryScan();
        }
      },
    );
  }

  void _retryScan() {
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() { _isScanning = true; _statusMessage = 'Reintentando...'; });
        _startRealNfcScan();
      }
    });
  }

  void _showSnackBar(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg, style: const TextStyle(fontWeight: FontWeight.bold)),
      backgroundColor: color, behavior: SnackBarBehavior.floating,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final highlightColor = isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8);

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF09101C) : const Color(0xFFF8F9FA),
      appBar: AppBar(title: const Text('Lector FrioCheck'), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            const Spacer(),
            Center(
              child: _isScanning 
                ? CircularProgressIndicator(color: highlightColor, strokeWidth: 5)
                : Icon(Icons.check_circle, size: 100, color: highlightColor),
            ),
            const Spacer(),
            Text(_statusMessage, style: TextStyle(color: highlightColor, fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 40),
            _actionButton('INGRESO MANUAL', Icons.keyboard, highlightColor, 
              () => context.push('/manual-entry', extra: widget.extra)),
            const SizedBox(height: 12),
            _actionButton('REPORTAR FALLA', Icons.error_outline, Colors.redAccent, 
              () => context.push('/report-incident')),
          ],
        ),
      ),
    );
  }

  Widget _actionButton(String label, IconData icon, Color color, VoidCallback onTap) {
    return SizedBox(
      width: double.infinity, height: 54,
      child: ElevatedButton.icon(
        onPressed: onTap, icon: Icon(icon, color: Colors.white),
        label: Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        style: ElevatedButton.styleFrom(backgroundColor: color, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
      ),
    );
  }
}