import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nfc_manager/nfc_manager.dart';
import '../../../services/api_service.dart';
// import 'dart:convert';
// import 'dart:typed_data';

class NfcWriterScreen extends ConsumerStatefulWidget {
  const NfcWriterScreen({super.key});

  @override
  ConsumerState<NfcWriterScreen> createState() => _NfcWriterScreenState();
}

class _NfcWriterScreenState extends ConsumerState<NfcWriterScreen> {
  final TextEditingController _serialController = TextEditingController();
  Map<String, dynamic>? _assetData;
  bool _isLoading = false;
  bool _isWriting = false;
  String? _errorMessage;

  Future<void> _searchBySerial() async {
    final serial = _serialController.text.trim();
    if (serial.isEmpty) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _assetData = null;
    });

    try {
      final result = await ApiService().getMachineBySerial(serial);
      if (!mounted) return;

      if (result != null && result['found'] == true) {
        setState(() => _assetData = result['machine']);
      } else {
        setState(() => _errorMessage = (result != null && result['error'] != null) ? result['error'] : 'No se encontró el equipo.');
      }
    } catch (e) {
      debugPrint('Error en búsqueda: $e');
      setState(() => _errorMessage = 'Ocurrió un error en la búsqueda.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // FUNCIÓN COMENTADA TEMPORALMENTE PARA PERMITIR COMPILACIÓN
  void _startNfcWriting() async {
    if (_assetData == null) return;

    final bool isAvailable = await NfcManager.instance.isAvailable();
    if (!isAvailable) {
      _showSnackBar('El NFC está desactivado o no disponible.', Colors.red);
      return;
    }

    _showSnackBar('Función de grabación en desarrollo. Interfaz lista.', Colors.blue);
    
    // Aquí irá la lógica de grabación una vez resueltos los conflictos de librerías
    /*
    setState(() => _isWriting = true);
    NfcManager.instance.startSession(
      onDiscovered: (NfcTag tag) async {
        // Lógica de grabación pendiente
      }
    );
    */
  }

  void _showSnackBar(String message, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(message),
      backgroundColor: color,
      behavior: SnackBarBehavior.floating,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cyanColor = isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8);
    final cardColor = isDark ? const Color(0xFF131B2A) : Colors.white;
    final primaryText = isDark ? Colors.white : const Color(0xFF1E232C);

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF09101C) : const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text('REEMPLAZO DE NFC'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Ingresa el número de serie para recuperar datos.',
                style: TextStyle(color: Colors.grey, fontSize: 13)),
            const SizedBox(height: 24),
            TextField(
              controller: _serialController,
              style: TextStyle(color: primaryText),
              decoration: InputDecoration(
                hintText: 'Ej: SN-RF-00001',
                hintStyle: const TextStyle(color: Colors.grey),
                prefixIcon: Icon(Icons.search, color: cyanColor),
                suffixIcon: IconButton(
                  icon: Icon(Icons.arrow_forward, color: cyanColor),
                  onPressed: _searchBySerial,
                ),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: cardColor,
              ),
              onSubmitted: (_) => _searchBySerial(),
            ),
            const SizedBox(height: 32),
            if (_isLoading) const Center(child: CircularProgressIndicator()),
            if (_errorMessage != null)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(_errorMessage!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.red)),
                ),
              ),
            if (_assetData != null) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: cyanColor.withOpacity(0.3)),
                ),
                child: Column(
                  children: [
                    _buildRow('Local', _assetData!['location_name']),
                    _buildRow('Equipo', _assetData!['name']),
                    _buildRow('Serie', _assetData!['asset_sn']),
                    _buildRow('ID NFC', _assetData!['nfc_id']),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton.icon(
                  onPressed: _isWriting ? null : _startNfcWriting,
                  icon: const Icon(Icons.edit_note),
                  label: const Text('GRABAR TAG NFC'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: cyanColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildRow(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13)),
          Text(value ?? '---', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
        ],
      ),
    );
  }
}
