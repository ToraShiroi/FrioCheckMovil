import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

class ReportIncidentScreen extends StatefulWidget {
  const ReportIncidentScreen({super.key});

  @override
  State<ReportIncidentScreen> createState() => _ReportIncidentScreenState();
}

class _ReportIncidentScreenState extends State<ReportIncidentScreen> {
  String? _selectedReason;
  final TextEditingController _notesController = TextEditingController();
  
  // Variables para la imagen
  File? _imageFile;
  final ImagePicker _picker = ImagePicker();

  final List<String> _reasons = [
    'Máquina no se encuentra en el establecimiento',
    'Máquina apagada o sin uso por decisión del minorista',
    'Máquina posee productos ajenos a la marca (Contaminación)',
    'Máquina dañada o vandalizada intencionalmente',
    'Otro incidente'
  ];

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  // --- LÓGICA DE LA CÁMARA Y GALERÍA ---
  Future<void> _pickImage(ImageSource source) async {
    try {
      final pickedFile = await _picker.pickImage(source: source, imageQuality: 70);
      if (pickedFile != null) {
        setState(() => _imageFile = File(pickedFile.path));
      }
    } catch (e) {
      debugPrint("Error al seleccionar imagen: $e");
    }
  }

  void _showImageSourceActionSheet(BuildContext context, bool isDark) {
    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? const Color(0xFF131B2A) : Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (SafeAreaContext) => SafeArea(
        child: Wrap(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text('Subir evidencia fotográfica', style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontSize: 16, fontWeight: FontWeight.bold)),
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined, color: Color(0xFFEF4444)),
              title: Text('Tomar foto con la cámara', style: TextStyle(color: isDark ? Colors.white : Colors.black87)),
              onTap: () {
                Navigator.of(SafeAreaContext).pop();
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined, color: Color(0xFFEF4444)),
              title: Text('Elegir de la galería', style: TextStyle(color: isDark ? Colors.white : Colors.black87)),
              onTap: () {
                Navigator.of(SafeAreaContext).pop();
                _pickImage(ImageSource.gallery);
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _submitReport() {
    if (_selectedReason == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Debe seleccionar el motivo del incidente.'), backgroundColor: Colors.redAccent),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.check_circle, color: Colors.white),
            SizedBox(width: 8),
            Text('Incidente reportado exitosamente.'),
          ],
        ),
        backgroundColor: const Color(0xFF10B981),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
    context.pop(); 
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final backgroundColor = isDark ? const Color(0xFF09101C) : const Color(0xFFF8F9FA);
    final cardColor = isDark ? const Color(0xFF131B2A) : Colors.white;
    final primaryText = isDark ? Colors.white : const Color(0xFF1E232C);
    final secondaryText = isDark ? Colors.grey.shade400 : Colors.grey.shade600;
    
    // Usamos rojo para denotar que es un incidente grave
    final redAlertColor = const Color(0xFFEF4444);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: redAlertColor),
          onPressed: () => context.pop(),
        ),
        title: Text('Reportar Incidente', style: TextStyle(color: primaryText, fontSize: 16, fontWeight: FontWeight.bold)),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.warning_rounded, color: redAlertColor, size: 28),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text('¿Qué ocurrió con la máquina?', style: TextStyle(color: primaryText, fontSize: 18, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text('Este reporte será enviado directamente al equipo de auditoría de FrioCheck.', style: TextStyle(color: secondaryText, fontSize: 14, height: 1.4)),
                    const SizedBox(height: 32),

                    // --- LISTA DE MOTIVOS ---
                    ..._reasons.map((reason) {
                      final isSelected = _selectedReason == reason;

                      return GestureDetector(
                        onTap: () => setState(() => _selectedReason = reason),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                          decoration: BoxDecoration(
                            color: cardColor,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected ? redAlertColor : (isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade200),
                              width: isSelected ? 1.5 : 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 20, height: 20,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(color: isSelected ? redAlertColor : Colors.grey.shade400, width: 2),
                                ),
                                child: isSelected
                                    ? Center(child: Container(width: 10, height: 10, decoration: BoxDecoration(color: redAlertColor, shape: BoxShape.circle)))
                                    : null,
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Text(reason, style: TextStyle(color: primaryText, fontSize: 13, fontWeight: isSelected ? FontWeight.bold : FontWeight.w500)),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                    const SizedBox(height: 24),

                    // --- FOTO OBLIGATORIA/RECOMENDADA ---
                    Text('EVIDENCIA FOTOGRÁFICA', style: TextStyle(color: secondaryText, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
                    const SizedBox(height: 12),
                    if (_imageFile == null) ...[
                      InkWell(
                        onTap: () => _showImageSourceActionSheet(context, isDark),
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 24),
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFF1A2232) : Colors.grey.shade50,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: redAlertColor.withOpacity(0.5), style: BorderStyle.solid),
                          ),
                          child: Column(
                            children: [
                              Icon(Icons.add_a_photo_outlined, color: redAlertColor, size: 32),
                              const SizedBox(height: 8),
                              Text('Subir evidencia del incidente', style: TextStyle(color: redAlertColor, fontSize: 14, fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                      ),
                    ] else ...[
                      Stack(
                        children: [
                          Container(
                            width: double.infinity,
                            height: 200,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: redAlertColor.withOpacity(0.3)),
                              image: DecorationImage(image: FileImage(_imageFile!), fit: BoxFit.cover),
                            ),
                          ),
                          Positioned(
                            top: 8, right: 8,
                            child: InkWell(
                              onTap: () => setState(() => _imageFile = null),
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
                                child: const Icon(Icons.close, color: Colors.white, size: 20),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 24),

                    // --- COMENTARIOS ---
                    Text('OBSERVACIONES ADICIONALES', style: TextStyle(color: secondaryText, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _notesController,
                      maxLines: 3,
                      style: TextStyle(color: primaryText, fontSize: 14),
                      decoration: InputDecoration(
                        hintText: 'Describa el problema en detalle...',
                        hintStyle: TextStyle(color: secondaryText),
                        filled: true,
                        fillColor: cardColor,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade300)),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade300)),
                        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: redAlertColor)),
                      ),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
            
            // --- BOTÓN CONFIRMAR ---
            Container(
              padding: const EdgeInsets.all(24.0),
              decoration: BoxDecoration(color: backgroundColor, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), offset: const Offset(0, -4), blurRadius: 10)]),
              child: SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: _submitReport,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: redAlertColor,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                  ),
                  child: const Text('ENVIAR REPORTE', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold, letterSpacing: 1.0)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}