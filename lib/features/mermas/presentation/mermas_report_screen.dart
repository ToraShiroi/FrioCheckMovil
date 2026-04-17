import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:FrioCheck/features/shared/presentation/widgets/app_user_avatar.dart';

class MermasReportScreen extends StatefulWidget {
  const MermasReportScreen({super.key});

  @override
  State<MermasReportScreen> createState() => _MermasReportScreenState();
}

class _MermasReportScreenState extends State<MermasReportScreen> {
  String? _selectedMotivo;
  File? _imageFile; // <--- Aquí guardaremos la imagen seleccionada
  final ImagePicker _picker = ImagePicker(); // <--- Instancia del ImagePicker

  // Opciones específicas para mermas de helados
  final List<String> _motivos = [
    'Producto vencido',
    'Envoltorio dañado',
    'Pérdida de frío / Derretido',
    'Problema de fábrica',
    'Otro'
  ];

  // --- FUNCIÓN PARA OBTENER LA IMAGEN ---
  Future<void> _pickImage(ImageSource source) async {
    try {
      // Abre la cámara o la galería (solo permite imágenes)
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        imageQuality: 80, // Comprime un poco para que no pese tanto
      );

      if (pickedFile != null) {
        setState(() {
          _imageFile = File(pickedFile.path); // Guarda el archivo en el estado
        });
      }
    } catch (e) {
      debugPrint("Error al seleccionar imagen: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final backgroundColor = isDark ? const Color(0xFF09101C) : const Color(0xFFF8F9FA);
    final cardColor = isDark ? const Color(0xFF131B2A) : Colors.white;
    final inputBgColor = isDark ? const Color(0xFF1E2A38) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF1E232C);
    final subtitleColor = isDark ? Colors.grey.shade400 : const Color(0xFF5A5A5A);
    final cyanColor = isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: const Text('Reportar Merma'),
        actions: [
          AppUserAvatar(),
          const SizedBox(width: 16),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('FORMULARIO DE CONTROL', style: TextStyle(color: subtitleColor, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
            const SizedBox(height: 8),
            Text('Detalla el incidente de inventario', style: TextStyle(color: textColor, fontSize: 28, fontWeight: FontWeight.bold, height: 1.2)),
            const SizedBox(height: 32),

            // CAMPO 1: PRODUCTO AFECTADO
            _buildLabel('Producto Afectado', textColor),
            TextField(
              style: TextStyle(color: textColor),
              decoration: InputDecoration(
                hintText: 'Buscar helado, SKU o congelado...',
                hintStyle: TextStyle(color: subtitleColor, fontSize: 14),
                prefixIcon: Icon(Icons.search, color: subtitleColor, size: 20),
                filled: true,
                fillColor: inputBgColor,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                contentPadding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
            const SizedBox(height: 24),

            // CAMPO 2: MOTIVO DE MERMA
            _buildLabel('Motivo de Merma', textColor),
            DropdownButtonFormField<String>(
              value: _selectedMotivo,
              icon: Icon(Icons.keyboard_arrow_down, color: subtitleColor),
              dropdownColor: cardColor,
              style: TextStyle(color: textColor, fontSize: 15),
              decoration: InputDecoration(
                filled: true,
                fillColor: inputBgColor,
                hintText: 'Selecciona una opción',
                hintStyle: TextStyle(color: subtitleColor, fontSize: 14),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              ),
              items: _motivos.map((String motivo) => DropdownMenuItem<String>(value: motivo, child: Text(motivo))).toList(),
              onChanged: (String? newValue) => setState(() => _selectedMotivo = newValue),
            ),
            const SizedBox(height: 24),

            // CAMPO 3: EVIDENCIA VISUAL (ACTUALIZADO CON LÓGICA DE IMAGEN)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF131B2A) : const Color(0xFFF5F5F5),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Evidencia Visual', style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 15)),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: cyanColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text('REQUERIDO', style: TextStyle(color: cyanColor, fontSize: 10, fontWeight: FontWeight.bold)),
                      )
                    ],
                  ),
                  const SizedBox(height: 16),
                  
                  // SI YA HAY IMAGEN, LA MOSTRAMOS. SI NO, MOSTRAMOS LOS BOTONES
                  if (_imageFile != null)
                    Stack(
                      alignment: Alignment.topRight,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.file(
                            _imageFile!,
                            width: double.infinity,
                            height: 180,
                            fit: BoxFit.cover,
                          ),
                        ),
                        // Botón para eliminar la imagen
                        Padding(
                          padding: const EdgeInsets.all(8.0),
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
                    )
                  else
                    Row(
                      children: [
                        Expanded(
                          child: _buildPhotoAction(
                            Icons.camera_alt, 'Tomar Foto', isDark, cyanColor,
                            () => _pickImage(ImageSource.camera), 
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildPhotoAction(
                            Icons.image, 'Subir Foto', isDark, cyanColor,
                            () => _pickImage(ImageSource.gallery), 
                          ),
                        ),
                      ],
                    )
                ],
              ),
            ),
            const SizedBox(height: 24),

            // CAMPO 4: DESCRIPCIÓN Y NOTAS
            _buildLabel('Descripción y Notas', textColor),
            TextField(
              style: TextStyle(color: textColor),
              maxLines: 4,
              decoration: InputDecoration(
                hintText: 'Describe brevemente lo ocurrido...',
                hintStyle: TextStyle(color: subtitleColor, fontSize: 14),
                filled: true,
                fillColor: inputBgColor,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                contentPadding: const EdgeInsets.all(16),
              ),
            ),
            const SizedBox(height: 100),
          ],
        ),
      ),
      
      // BOTÓN FLOTANTE INFERIOR
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        decoration: BoxDecoration(color: backgroundColor),
        child: SafeArea(
          child: SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton.icon(
              onPressed: () {
                // Aquí podrías validar que _imageFile y _selectedMotivo no sean null antes de enviar
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Reporte guardado con éxito')),
                );
                context.pop(); // Volver al historial tras guardar
              },
              icon: const Icon(Icons.send, color: Colors.white, size: 18),
              label: const Text('Enviar Reporte', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
              style: ElevatedButton.styleFrom(
                backgroundColor: cyanColor,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                elevation: 4,
                shadowColor: cyanColor.withOpacity(0.4),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text, Color textColor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, left: 4.0),
      child: Text(text, style: TextStyle(color: textColor, fontSize: 13, fontWeight: FontWeight.bold)),
    );
  }

  // Se añadió el parámetro VoidCallback onTap para pasar la función correspondiente
  Widget _buildPhotoAction(IconData icon, String label, bool isDark, Color cyanColor, VoidCallback onTap) {
    return InkWell(
      onTap: onTap, 
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 24),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E2A38) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: cyanColor.withOpacity(0.4), width: 1.5), 
        ),
        child: Column(
          children: [
            Icon(icon, color: cyanColor, size: 28),
            const SizedBox(height: 8),
            Text(label, style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontSize: 12, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
