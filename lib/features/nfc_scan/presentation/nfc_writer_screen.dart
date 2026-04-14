import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:convert';
import '../../../services/api_service.dart';
import '../presentation/nfc_scan_controller.dart'; // Para obtener el nfcRepositoryProvider

class NfcWriterScreen extends ConsumerStatefulWidget {
  const NfcWriterScreen({super.key});

  @override
  ConsumerState<NfcWriterScreen> createState() => _NfcWriterScreenState();
}

class _NfcWriterScreenState extends ConsumerState<NfcWriterScreen> {
  final TextEditingController _serialController = TextEditingController();
  final TextEditingController _editNfcIdController = TextEditingController();
  final TextEditingController _editSerialController = TextEditingController();
  
  Map<String, dynamic>? _assetData;
  String? _nfcInternalId;
  bool _isLoading = false;
  bool _isWriting = false;
  bool _isReading = false;
  bool _showPreview = false;
  bool _isManualEdit = false;
  String _nfcType = 'NTAG215';
  String? _errorMessage;
  bool _isProcessing = false; // "Seguro" para evitar doble ejecución

  Future<void> _searchBySerial() async {
    if (_isProcessing) return;
    final serial = _serialController.text.trim();
    if (serial.isEmpty) return;

    setState(() {
      _isProcessing = true;
      _isLoading = true;
      _errorMessage = null;
      _assetData = null;
      _nfcInternalId = null;
      _showPreview = false;
      _isManualEdit = false;
    });

    try {
      final result = await ApiService().getMachineBySerial(serial);
      if (!mounted) return;

      if (result != null && result['found'] == true) {
        final machine = result['machine'];
        final tagData = await ApiService().getNfcTagByMachineId(machine['id']);
        
        if (!mounted) return;

        setState(() {
          _assetData = machine;
          // Priorizar el campo 'uid' real de la tabla nfc_tags
          _nfcInternalId = (tagData != null) 
              ? (tagData['uid'] ?? tagData['nfc_id'] ?? tagData['id'] ?? tagData['code']) 
              : _generateTempUid();
          
          if (tagData == null) {
             _showSnackBar('El equipo no tiene tag vinculado. Se creará una nueva asociación.', Colors.orange);
          }
        });
      } else {
        setState(() => _errorMessage = (result != null && result['error'] != null) ? result['error'] : 'No se encontró el equipo.');
      }
    } catch (e) {
      debugPrint('Error en búsqueda: $e');
      setState(() => _errorMessage = 'Ocurrió un error en la búsqueda.');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _isProcessing = false;
        });
      }
    }
  }

  String _generateTempUid() {
    final random = DateTime.now().millisecondsSinceEpoch.toString().substring(7);
    return 'NFC-$random';
  }

  void _readExistingTag() async {
    if (_isProcessing) return;
    setState(() {
      _isProcessing = true;
      _isReading = true;
      _errorMessage = null;
    });

    _showSnackBar('Acerca el tag para leer su contenido...', Colors.blue);

    try {
      final nfcRepo = ref.read(nfcRepositoryProvider);
      final content = await nfcRepo.readNdef();

      if (!mounted) return;

      if (content == null || content.isEmpty) {
        setState(() => _errorMessage = 'El tag está vacío o no tiene formato de texto compatible.');
        return;
      }

      try {
        final data = jsonDecode(content);
        if (data is Map && data.containsKey('asset_sn')) {
          setState(() {
            _assetData = {
              'id': 'ID-EXTRACTED',
              'location_name': 'Datos leídos del tag',
              'name': 'Equipo Clonado',
              'asset_sn': data['asset_sn'],
              'tenant_id': data['tenant_id'] ?? '',
            };
            _nfcInternalId = (data['uid'] ?? data['nfc_id'] ?? data['nfcId'])?.toString();
            _nfcType = data['type'] ?? 'NTAG215';
            _showSnackBar('¡Tag leído con éxito!', Colors.green);
          });
        } else {
          setState(() => _errorMessage = 'El contenido del tag no es un JSON de FrioCheck válido.');
        }
      } catch (_) {}
    } catch (e) {
      if (mounted) setState(() => _errorMessage = e.toString());
    } finally {
      if (mounted) {
        setState(() {
          _isReading = false;
          _isProcessing = false;
        });
      }
    }
  }

  Map<String, dynamic> _generateNfcJson() {
    return {
      "nfc_id": _nfcInternalId,
      "asset_sn": _assetData!['asset_sn'] ?? _assetData!['serialNumber'],
      "tenant_id": _assetData!['tenant_id'] ?? "89922b21-f473-4bea-a883-066440630b68",
      "type": _nfcType,
    };
  }

  void _startNfcWriting() async {
    if (_isProcessing || _assetData == null || _nfcInternalId == null) return;
    
    // Si estamos en modo edición, aplicar cambios antes de grabar
    if (_isManualEdit) {
      _assetData!['asset_sn'] = _editSerialController.text.trim();
      _nfcInternalId = _editNfcIdController.text.trim();
    }

    setState(() {
      _isProcessing = true;
      _isWriting = true;
    });
    _showSnackBar('Acerca el tag NFC para grabar...', Colors.blue);

    try {
      final jsonStr = jsonEncode(_generateNfcJson());
      final nfcRepo = ref.read(nfcRepositoryProvider);
      final successWrite = await nfcRepo.writeNdef(jsonStr);

      if (!successWrite) throw Exception('Fallo en la escritura nativa.');

      if (!mounted) return;
      
      // 2. Notificar al Backend la nueva vinculación
      final machineId = _assetData!['id']?.toString();
      if (machineId != null && _nfcInternalId != null) {
        _showSnackBar('¡Chip grabado! Sincronizando con servidor...', Colors.blue);
        final syncSuccess = await ApiService().updateMachineNfc(machineId, _nfcInternalId!);
        if (!syncSuccess) {
           _showSnackBar('Error: Chip grabado físicamente, pero FALLÓ el registro en servidor.', Colors.orange, duration: 5);
        } else {
           _showSnackBar('¡Asociación completada con éxito!', Colors.green);
        }
      }

      setState(() {
        _isWriting = false;
        _isProcessing = false;
        _showPreview = false;
        _assetData = null;
        _nfcInternalId = null;
        _isManualEdit = false;
        _serialController.clear();
      });
    } catch (e) {
      _showSnackBar('Error: ${e.toString()}', Colors.red);
      if (mounted) {
        setState(() {
          _isWriting = false;
          _isProcessing = false;
        });
      }
    }
  }

  void _toggleManualEdit() {
    setState(() {
      if (!_isManualEdit) {
        _editSerialController.text = _assetData?['asset_sn'] ?? '';
        _editNfcIdController.text = _nfcInternalId ?? '';
      }
      _isManualEdit = !_isManualEdit;
    });
  }

  void _showSnackBar(String message, Color color, {int duration = 3}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(message),
      backgroundColor: color,
      behavior: SnackBarBehavior.floating,
      duration: Duration(seconds: duration),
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
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_assetData == null) _buildSearchStep(cyanColor, cardColor, primaryText),
            if (_assetData != null && _nfcInternalId != null && !_showPreview) _buildConfigStep(cyanColor, cardColor, primaryText),
            if (_assetData != null && _nfcInternalId != null && _showPreview) _buildPreviewStep(cyanColor, cardColor, primaryText),
            
            if (_isLoading || _isReading) const Center(child: Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator())),
            if (_errorMessage != null)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(_errorMessage!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.red, fontWeight: FontWeight.w500)),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchStep(Color cyanColor, Color cardColor, Color primaryText) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Busca el equipo para asociar un nuevo tag.',
            style: TextStyle(color: Colors.grey, fontSize: 13)),
        const SizedBox(height: 24),
        TextField(
          controller: _serialController,
          style: TextStyle(color: primaryText),
          textCapitalization: TextCapitalization.characters,
          inputFormatters: [SerialNumberFormatter()],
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
        const SizedBox(height: 40),
        const Center(child: Text('O lee un tag ya existente', style: TextStyle(color: Colors.grey, fontSize: 12))),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          height: 56,
          child: OutlinedButton.icon(
            onPressed: _isReading ? null : _readExistingTag,
            icon: const Icon(Icons.contactless_outlined),
            label: const Text('LEER TAG ACTUAL / CLONAR'),
            style: OutlinedButton.styleFrom(
              foregroundColor: cyanColor,
              side: BorderSide(color: cyanColor),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildConfigStep(Color cyanColor, Color cardColor, Color primaryText) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Stack(
          alignment: Alignment.topRight,
          children: [
            _buildInfoCard(cyanColor, cardColor),
            IconButton(
              icon: Icon(_isManualEdit ? Icons.check_circle : Icons.edit, color: cyanColor),
              onPressed: _toggleManualEdit,
              tooltip: 'Editar datos manualmente',
            ),
          ],
        ),
        const SizedBox(height: 32),
        Text('CONFIGURACIÓN DEL TAG', style: TextStyle(color: cyanColor, fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 1.2)),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(16)),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Modelo de Chip NFC', style: TextStyle(fontWeight: FontWeight.w500)),
                  DropdownButton<String>(
                    value: _nfcType,
                    dropdownColor: cardColor,
                    underline: const SizedBox(),
                    items: ['NTAG215', 'NTAG216'].map((String value) {
                      return DropdownMenuItem<String>(value: value, child: Text(value));
                    }).toList(),
                    onChanged: (val) => setState(() => _nfcType = val!),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 32),
        SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed: () => setState(() => _showPreview = true),
            style: ElevatedButton.styleFrom(
              backgroundColor: cyanColor,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            child: const Text('VER VISTA PREVIA JSON', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ),
        TextButton(
          onPressed: () => setState(() {
            _assetData = null;
            _nfcInternalId = null;
            _isManualEdit = false;
          }),
          child: const Center(child: Text('Cancelar y volver a buscar', style: TextStyle(color: Colors.grey))),
        ),
      ],
    );
  }

  Widget _buildPreviewStep(Color cyanColor, Color cardColor, Color primaryText) {
    final jsonContent = const JsonEncoder.withIndent('  ').convert(_generateNfcJson());
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('VISTA PREVIA DE ESCRITURA', style: TextStyle(color: cyanColor, fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 1.2)),
        const SizedBox(height: 16),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFF1E1E1E),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            jsonContent,
            style: const TextStyle(color: Colors.greenAccent, fontFamily: 'monospace', fontSize: 13),
          ),
        ),
        const SizedBox(height: 16),
        const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.amber, size: 16),
            SizedBox(width: 8),
            Expanded(child: Text('Asegúrate de que los datos sean correctos antes de grabar.', style: TextStyle(color: Colors.grey, fontSize: 12))),
          ],
        ),
        const SizedBox(height: 40),
        SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton.icon(
            onPressed: _isWriting ? null : _startNfcWriting,
            icon: _isWriting ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(Icons.contactless_outlined),
            label: Text(_isWriting ? 'ESPERANDO TAG...' : 'GRABAR AHORA'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green.shade600,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
          ),
        ),
        TextButton(
          onPressed: () => setState(() => _showPreview = false),
          child: const Center(child: Text('Volver a configuración', style: TextStyle(color: Colors.grey))),
        ),
      ],
    );
  }

  Widget _buildInfoCard(Color cyanColor, Color cardColor) {
    return Container(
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
          _buildEditableRow('Equipo', _assetData!['name'], false, null),
          _buildEditableRow('Serie', _assetData!['asset_sn'], true, _editSerialController),
          _buildEditableRow('ID NFC', _nfcInternalId, true, _editNfcIdController),
        ],
      ),
    );
  }

  Widget _buildRow(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value ?? '---',
              textAlign: TextAlign.right,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEditableRow(String label, String? value, bool editable, TextEditingController? controller) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13)),
          const SizedBox(width: 12),
          Expanded(
            child: (_isManualEdit && editable)
                ? TextField(
                    controller: controller,
                    textAlign: TextAlign.right,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.amber),
                    decoration: const InputDecoration(isDense: true, contentPadding: EdgeInsets.zero, border: InputBorder.none),
                  )
                : Text(
                    value ?? '---',
                    textAlign: TextAlign.right,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
          ),
        ],
      ),
    );
  }
}

class SerialNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    if (newValue.text.length > 11) return oldValue;
    String text = newValue.text.toUpperCase();
    String formatted = '';
    for (int i = 0; i < text.length; i++) {
      String char = text[i];
      if (i == 2 || i == 5) {
        formatted += '-';
        if (_isValidChar(char, i + 1)) formatted += char;
      } else {
        if (_isValidChar(char, i)) formatted += char;
      }
    }
    if (formatted.length == 2 && !oldValue.text.endsWith('-')) formatted += '-';
    if (formatted.length == 5 && !oldValue.text.endsWith('-')) formatted += '-';
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
  bool _isValidChar(String char, int index) {
    if (index < 2 || (index > 2 && index < 5)) return RegExp(r'[A-Z]').hasMatch(char);
    if (index == 2 || index == 5) return char == '-';
    return RegExp(r'[0-9]').hasMatch(char);
  }
}
