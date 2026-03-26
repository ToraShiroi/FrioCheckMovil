import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class MachineServiceScreen extends StatefulWidget {
  final String machineId;
  final String sn;

  const MachineServiceScreen({
    super.key, 
    required this.machineId, 
    required this.sn
  });

  @override
  State<MachineServiceScreen> createState() => _MachineServiceScreenState();
}

class _MachineServiceScreenState extends State<MachineServiceScreen> {
  // 1. Estado para controlar si ya se eligió el tipo de trabajo
  String? _selectedServiceType; 
  File? _workImage;
  final TextEditingController _detailsController = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  // Historial de la hoja de vida
  final List<Map<String, String>> _history = [
    {'date': '15/01/2026', 'type': 'Mantención', 'tech': 'R. Soto', 'desc': 'Limpieza de condensador.'},
    {'date': '20/11/2025', 'type': 'Reparación', 'tech': 'M. Lagos', 'desc': 'Cambio de termostato.'},
  ];

  Future<void> _takePhoto() async {
    final XFile? photo = await _picker.pickImage(source: ImageSource.camera, imageQuality: 50);
    if (photo != null) {
      setState(() => _workImage = File(photo.path));
    }
  }

  // MÉTODO CORREGIDO: Solo selecciona el tipo y muestra el formulario
  void _selectAction(String type) {
    setState(() {
      _selectedServiceType = type;
    });
  }

  // MÉTODO CORREGIDO: El escaneo ocurre SOLO AL FINAL
  void _handleFinalizeService() async {
    if (_workImage == null || _detailsController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Error: Debes adjuntar una foto y el detalle del reporte.'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    // Aquí solicitamos el escaneo NFC para VALIDAR EL CIERRE
    // IMPORTANTE: 'expectedNfcId' debe ser el S/N de la máquina
    final bool? nfcMatch = await context.push<bool>('/nfc-scan', extra: {
      'role': 'TECHNICIAN',
      'expectedNfcId': widget.sn, 
      'isEndingVisit': true, // Es un cierre de tarea
    });

    if (nfcMatch == true && mounted) {
      // Si el escaneo fue exitoso, regresamos a la pantalla del cliente con 'true'
      context.pop(true); 
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cyanColor = isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8);
    final cardColor = isDark ? const Color(0xFF131B2A) : Colors.white;
    final secondaryText = isDark ? Colors.grey.shade400 : Colors.grey.shade600;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF09101C) : const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: Text('Activo: ${widget.sn}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => _selectedServiceType == null ? context.pop() : setState(() => _selectedServiceType = null),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildAssetHeader(cyanColor, secondaryText),
            const SizedBox(height: 24),

            if (_selectedServiceType == null) ...[
              // --- VISTA A: SELECCIÓN E HISTORIAL ---
              Text('HOJA DE VIDA', style: TextStyle(color: secondaryText, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
              const SizedBox(height: 12),
              ..._history.map((h) => _buildHistoryCard(h, cardColor, secondaryText)),
              const SizedBox(height: 32),
              Text('¿QUÉ TRABAJO REALIZARÁ?', style: TextStyle(color: secondaryText, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: _typeButton('MANTENCIÓN', Icons.build_circle, cyanColor, () => _selectAction('MANTENCIÓN'))),
                  const SizedBox(width: 12),
                  Expanded(child: _typeButton('REPARACIÓN', Icons.settings_suggest, Colors.orange, () => _selectAction('REPARACIÓN'))),
                ],
              ),
            ] else ...[
              // --- VISTA B: FORMULARIO DE REPORTE (AQUÍ NO PIDE NFC AÚN) ---
              _buildReportForm(isDark, cardColor, cyanColor, secondaryText),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildAssetHeader(Color cyanColor, Color secondaryText) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: cyanColor.withOpacity(0.05), borderRadius: BorderRadius.circular(16)),
      child: Row(
        children: [
          Icon(Icons.kitchen, color: cyanColor, size: 40),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.machineId, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              Text('S/N: ${widget.sn}', style: TextStyle(color: secondaryText, fontSize: 14)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryCard(Map<String, String> h, Color cardColor, Color secondaryText) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(h['type']!, style: const TextStyle(fontWeight: FontWeight.bold)),
              Text(h['date']!, style: TextStyle(color: secondaryText, fontSize: 12)),
            ],
          ),
          Text(h['desc']!, style: TextStyle(fontSize: 13, color: secondaryText)),
        ],
      ),
    );
  }

  Widget _buildReportForm(bool isDark, Color cardColor, Color cyanColor, Color secondaryText) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.edit_note, color: cyanColor),
            const SizedBox(width: 8),
            Text('REPORTE DE $_selectedServiceType', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          ],
        ),
        const SizedBox(height: 20),
        const Text('Detalle del trabajo realizado:', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
        const SizedBox(height: 8),
        TextField(
          controller: _detailsController,
          maxLines: 5,
          decoration: InputDecoration(
            hintText: 'Ej: Se realizó limpieza de filtros y cambio de gas R134a...',
            fillColor: cardColor,
            filled: true,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          ),
        ),
        const SizedBox(height: 24),
        const Text('Evidencia (Fotografía):', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
        const SizedBox(height: 12),
        GestureDetector(
          onTap: _takePhoto,
          child: Container(
            width: double.infinity,
            height: 220,
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: cyanColor.withOpacity(0.3), width: 2, style: BorderStyle.solid),
            ),
            child: _workImage == null 
              ? Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.add_a_photo, size: 40, color: cyanColor), const SizedBox(height: 8), Text('Capturar evidencia', style: TextStyle(color: secondaryText))])
              : ClipRRect(borderRadius: BorderRadius.circular(13), child: Image.file(_workImage!, fit: BoxFit.cover)),
          ),
        ),
        const SizedBox(height: 40),
        SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton.icon(
            onPressed: _handleFinalizeService,
            icon: const Icon(Icons.nfc, color: Colors.white),
            label: const Text('FINALIZAR Y ESCANEAR', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
          ),
        ),
      ],
    );
  }

  Widget _typeButton(String label, IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 24),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: color.withOpacity(0.5)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 35),
            const SizedBox(height: 8),
            Text(label, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}