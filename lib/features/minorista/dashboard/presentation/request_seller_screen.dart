import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

class RequestSellerScreen extends StatefulWidget {
  const RequestSellerScreen({super.key});

  @override
  State<RequestSellerScreen> createState() => _RequestSellerScreenState();
}

class _RequestSellerScreenState extends State<RequestSellerScreen> {
  String? _selectedReason;
  final TextEditingController _notesController = TextEditingController();

  // Variables para la imagen
  File? _imageFile;
  final ImagePicker _picker = ImagePicker();

  final List<Map<String, dynamic>> _reasons = [
    {
      'id': 'stock',
      'title': 'Quiebre de Stock',
      'icon': Icons.inventory_2_outlined
    },
    {
      'id': 'merma',
      'title': 'Reportar Merma / Daño',
      'icon': Icons.remove_shopping_cart_outlined
    },
    {
      'id': 'promo',
      'title': 'Dudas de Promociones',
      'icon': Icons.local_offer_outlined
    },
    {'id': 'otro', 'title': 'Otro Motivo', 'icon': Icons.more_horiz},
  ];

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  // --- LÓGICA DE LA CÁMARA Y GALERÍA ---
  Future<void> _pickImage(ImageSource source) async {
    try {
      final pickedFile = await _picker.pickImage(
        source: source,
        imageQuality: 70, // Comprimimos un poco para no saturar el servidor
      );

      if (pickedFile != null) {
        setState(() {
          _imageFile = File(pickedFile.path);
        });
      }
    } catch (e) {
      debugPrint("Error al seleccionar imagen: $e");
    }
  }

  void _showImageSourceActionSheet(BuildContext context, bool isDark) {
    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? const Color(0xFF131B2A) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (SafeAreaContext) => SafeArea(
        child: Wrap(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                'Subir evidencia',
                style: TextStyle(
                  color: isDark ? Colors.white : Colors.black87,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined,
                  color: Color(0xFF00B4D8)),
              title: Text('Tomar foto con la cámara',
                  style:
                      TextStyle(color: isDark ? Colors.white : Colors.black87)),
              onTap: () {
                Navigator.of(SafeAreaContext).pop();
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined,
                  color: Color(0xFFE85D04)),
              title: Text('Elegir de la galería',
                  style:
                      TextStyle(color: isDark ? Colors.white : Colors.black87)),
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

  void _submitRequest() {
    if (_selectedReason == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor, selecciona un motivo para la visita.'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    // Aquí enviarías _selectedReason, _notesController.text y _imageFile a tu API

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.check_circle, color: Colors.white),
            SizedBox(width: 8),
            Text('Solicitud enviada al vendedor exitosamente.'),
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

    final backgroundColor =
        isDark ? const Color(0xFF09101C) : const Color(0xFFF8F9FA);
    final cardColor = isDark ? const Color(0xFF131B2A) : Colors.white;
    final primaryText = isDark ? Colors.white : const Color(0xFF1E232C);
    final secondaryText = isDark ? Colors.grey.shade400 : Colors.grey.shade600;
    final orangeColor = const Color(0xFFE85D04);
    final cyanColor = const Color(0xFF00E5FF);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: isDark ? cyanColor : orangeColor),
          onPressed: () => context.pop(),
        ),
        title: Text('Solicitar Vendedor',
            style: TextStyle(
                color: primaryText, fontSize: 18, fontWeight: FontWeight.bold)),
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
                    Text('¿En qué podemos ayudarte?',
                        style: TextStyle(
                            color: primaryText,
                            fontSize: 24,
                            fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text(
                        'Selecciona el motivo principal por el cual necesitas que tu vendedor FrioCheck te visite antes de lo programado.',
                        style: TextStyle(
                            color: secondaryText, fontSize: 14, height: 1.4)),
                    const SizedBox(height: 32),

                    Text('MOTIVO DE LA VISITA',
                        style: TextStyle(
                            color: secondaryText,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.5)),
                    const SizedBox(height: 16),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 1.2,
                      ),
                      itemCount: _reasons.length,
                      itemBuilder: (context, index) {
                        final reason = _reasons[index];
                        final isSelected = _selectedReason == reason['id'];

                        return InkWell(
                          onTap: () {
                            setState(() {
                              _selectedReason = reason['id'];
                              // Si cambia de motivo y no es merma, limpiamos la foto
                              if (_selectedReason != 'merma') {
                                _imageFile = null;
                              }
                            });
                          },
                          borderRadius: BorderRadius.circular(16),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? (isDark
                                      ? orangeColor.withOpacity(0.2)
                                      : orangeColor.withOpacity(0.1))
                                  : cardColor,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: isSelected
                                    ? orangeColor
                                    : (isDark
                                        ? Colors.white.withOpacity(0.05)
                                        : Colors.grey.shade200),
                                width: isSelected ? 2 : 1,
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  reason['icon'],
                                  color:
                                      isSelected ? orangeColor : secondaryText,
                                  size: 32,
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  reason['title'],
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color:
                                        isSelected ? orangeColor : primaryText,
                                    fontSize: 12,
                                    fontWeight: isSelected
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 32),

                    // --- SECCIÓN CONDICIONAL DE FOTO (MERMA) ---
                    if (_selectedReason == 'merma') ...[
                      Text('ADJUNTAR FOTO (RECOMENDADO)',
                          style: TextStyle(
                              color: secondaryText,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.5)),
                      const SizedBox(height: 12),
                      if (_imageFile == null) ...[
                        // Botón para agregar foto
                        InkWell(
                          onTap: () =>
                              _showImageSourceActionSheet(context, isDark),
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 24),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? const Color(0xFF1A2232)
                                  : Colors.grey.shade50,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                  color: orangeColor.withOpacity(0.5),
                                  style: BorderStyle.solid),
                            ),
                            child: Column(
                              children: [
                                Icon(Icons.add_a_photo_outlined,
                                    color: orangeColor, size: 32),
                                const SizedBox(height: 8),
                                Text('Tomar o subir foto de los productos',
                                    style: TextStyle(
                                        color: orangeColor,
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ),
                        ),
                      ] else ...[
                        // Vista previa de la foto seleccionada
                        Stack(
                          children: [
                            Container(
                              width: double.infinity,
                              height: 200,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                    color: orangeColor.withOpacity(0.3)),
                                image: DecorationImage(
                                  image: FileImage(_imageFile!),
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                            // Botón para eliminar la foto
                            Positioned(
                              top: 8,
                              right: 8,
                              child: InkWell(
                                onTap: () => setState(() => _imageFile = null),
                                child: Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: const BoxDecoration(
                                    color: Colors.black54,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.close,
                                      color: Colors.white, size: 20),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 32),
                    ],

                    Text('DETALLES ADICIONALES (OPCIONAL)',
                        style: TextStyle(
                            color: secondaryText,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.5)),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _notesController,
                      maxLines: 4,
                      style: TextStyle(color: primaryText, fontSize: 14),
                      decoration: InputDecoration(
                        hintText: 'Ej: Los helados llegaron derretidos...',
                        hintStyle: TextStyle(color: secondaryText),
                        filled: true,
                        fillColor: cardColor,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(
                              color: isDark
                                  ? Colors.white.withOpacity(0.05)
                                  : Colors.grey.shade300),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(
                              color: isDark
                                  ? Colors.white.withOpacity(0.05)
                                  : Colors.grey.shade300),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(color: orangeColor),
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(24.0),
              decoration: BoxDecoration(color: backgroundColor, boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  offset: const Offset(0, -4),
                  blurRadius: 10,
                )
              ]),
              child: SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: _submitRequest,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: orangeColor,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                    elevation: 0,
                  ),
                  child: const Text('Enviar Solicitud',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
