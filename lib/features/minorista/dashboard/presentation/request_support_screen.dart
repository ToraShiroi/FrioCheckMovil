import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:FrioCheck/features/shared/presentation/widgets/app_user_avatar.dart';

class RequestSupportScreen extends StatefulWidget {
  const RequestSupportScreen({super.key});

  @override
  State<RequestSupportScreen> createState() => _RequestSupportScreenState();
}

class _RequestSupportScreenState extends State<RequestSupportScreen> {
  // Estados de selección
  String? _selectedMachineId;
  String? _selectedIssue;
  final TextEditingController _notesController = TextEditingController();
  
  // Variables para la imagen
  File? _imageFile;
  final ImagePicker _picker = ImagePicker();

  // MOCK DATA: Máquinas asignadas a este local
  final List<Map<String, dynamic>> _myMachines = [
    {
      'id': 'ACT-55102',
      'name': 'Congeladora Horizontal 500L',
      'serial': 'SN-88219',
      'status': 'OPERATIVA'
    },
    {
      'id': 'ACT-55103',
      'name': 'Vitrina Vertical Bebidas',
      'serial': 'SN-99102',
      'status': 'OPERATIVA'
    }
  ];

  // Lista de problemas técnicos comunes
  final List<Map<String, dynamic>> _issues = [
    {'id': 'temp', 'title': 'No enfría', 'icon': Icons.ac_unit},
    {'id': 'noise', 'title': 'Ruido extraño', 'icon': Icons.volume_up_outlined},
    {'id': 'water', 'title': 'Bota agua', 'icon': Icons.water_drop_outlined},
    {'id': 'power', 'title': 'Falla eléctrica', 'icon': Icons.power_off_outlined},
    {'id': 'damage', 'title': 'Daño físico', 'icon': Icons.broken_image_outlined},
    {'id': 'other', 'title': 'Otro problema', 'icon': Icons.more_horiz},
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
        imageQuality: 70, // Comprime la foto para envíos rápidos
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
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                'Evidencia del problema',
                style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined, color: Color(0xFF00E5FF)),
              title: Text('Tomar foto con la cámara', style: TextStyle(color: isDark ? Colors.white : Colors.black87)),
              onTap: () {
                Navigator.of(ctx).pop();
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined, color: Color(0xFF00E5FF)),
              title: Text('Elegir de la galería', style: TextStyle(color: isDark ? Colors.white : Colors.black87)),
              onTap: () {
                Navigator.of(ctx).pop();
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
    if (_selectedMachineId == null) {
      _showErrorSnackBar('Por favor, selecciona la máquina afectada.');
      return;
    }
    if (_selectedIssue == null) {
      _showErrorSnackBar('Por favor, indica el tipo de falla.');
      return;
    }

    // SIMULACIÓN DE ENVÍO A LA API
    final cyanColor = Theme.of(context).brightness == Brightness.dark 
        ? const Color(0xFF00E5FF) 
        : const Color(0xFF00B4D8);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.check_circle, color: Colors.white),
            SizedBox(width: 8),
            Expanded(child: Text('Ticket de soporte creado. Un técnico se contactará pronto.')),
          ],
        ),
        backgroundColor: const Color(0xFF10B981), // Verde éxito
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );

    context.pop();
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final backgroundColor = isDark ? const Color(0xFF09101C) : const Color(0xFFF8F9FA);
    final cardColor = isDark ? const Color(0xFF131B2A) : Colors.white;
    final primaryText = isDark ? Colors.white : const Color(0xFF1E232C);
    final secondaryText = isDark ? Colors.grey.shade400 : Colors.grey.shade600;
    
    final greenColor = const Color(0xFF10B981); // Operativa
    final warningColor = const Color(0xFFFACC15); // Mantenimiento (Amarillo)
    final cyanActionColor = isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: cyanActionColor),
          onPressed: () => context.pop(),
        ),
        title: Text('Soporte Técnico', style: TextStyle(color: primaryText, fontSize: 18, fontWeight: FontWeight.bold)),
        actions: [
          AppUserAvatar(),
          const SizedBox(width: 16),
        ],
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
                    Text('¿Problemas con tu equipo?', style: TextStyle(color: primaryText, fontSize: 24, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text('Selecciona la máquina afectada y describe el problema para enviar a un técnico especializado.', 
                      style: TextStyle(color: secondaryText, fontSize: 14, height: 1.4)),
                    const SizedBox(height: 32),

                    // --- 1. SELECCIÓN DE MÁQUINA ---
                    Text('EQUIPO AFECTADO', style: TextStyle(color: secondaryText, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
                    const SizedBox(height: 12),
                    ..._myMachines.map((machine) {
                      final isSelected = _selectedMachineId == machine['id'];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: InkWell(
                          onTap: () => setState(() => _selectedMachineId = machine['id']),
                          borderRadius: BorderRadius.circular(16),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: isSelected ? cyanActionColor.withOpacity(0.1) : cardColor,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: isSelected ? cyanActionColor : (isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade200),
                                width: isSelected ? 2 : 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.kitchen_outlined, color: isSelected ? cyanActionColor : secondaryText, size: 28),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(machine['name'], style: TextStyle(color: primaryText, fontSize: 14, fontWeight: FontWeight.bold)),
                                      const SizedBox(height: 4),
                                      Text('Serie: ${machine['serial']}', style: TextStyle(color: secondaryText, fontSize: 12)),
                                    ],
                                  ),
                                ),
                                if (isSelected)
                                  Icon(Icons.check_circle, color: cyanActionColor, size: 20),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                    const SizedBox(height: 24),

                    // --- 2. SELECCIÓN DE FALLA ---
                    Text('TIPO DE FALLA', style: TextStyle(color: secondaryText, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
                    const SizedBox(height: 16),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3, 
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                        childAspectRatio: 0.9,
                      ),
                      itemCount: _issues.length,
                      itemBuilder: (context, index) {
                        final issue = _issues[index];
                        final isSelected = _selectedIssue == issue['id'];

                        return InkWell(
                          onTap: () => setState(() => _selectedIssue = issue['id']),
                          borderRadius: BorderRadius.circular(16),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: isSelected 
                                  ? (isDark ? cyanActionColor.withOpacity(0.2) : cyanActionColor.withOpacity(0.1))
                                  : cardColor,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: isSelected 
                                    ? cyanActionColor 
                                    : (isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade200),
                                width: isSelected ? 2 : 1,
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(issue['icon'], color: isSelected ? cyanActionColor : secondaryText, size: 28),
                                const SizedBox(height: 8),
                                Text(
                                  issue['title'], 
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: isSelected ? cyanActionColor : primaryText,
                                    fontSize: 10,
                                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 32),

                    // --- 3. EVIDENCIA FOTOGRÁFICA ---
                    Text('ADJUNTAR FOTO (RECOMENDADO)', style: TextStyle(color: secondaryText, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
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
                            border: Border.all(color: cyanActionColor.withOpacity(0.5), style: BorderStyle.solid),
                          ),
                          child: Column(
                            children: [
                              Icon(Icons.add_a_photo_outlined, color: cyanActionColor, size: 32),
                              const SizedBox(height: 8),
                              Text('Subir foto de la falla o máquina', style: TextStyle(color: cyanActionColor, fontSize: 14, fontWeight: FontWeight.bold)),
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
                              border: Border.all(color: cyanActionColor.withOpacity(0.3)),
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
                    const SizedBox(height: 32),

                    // --- 4. COMENTARIOS ---
                    Text('DETALLES ADICIONALES (OPCIONAL)', style: TextStyle(color: secondaryText, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _notesController,
                      maxLines: 3,
                      style: TextStyle(color: primaryText, fontSize: 14),
                      decoration: InputDecoration(
                        hintText: 'Ej: La máquina empezó a sonar fuerte ayer por la tarde...',
                        hintStyle: TextStyle(color: secondaryText),
                        filled: true,
                        fillColor: cardColor,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade300),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade300),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(color: cyanActionColor),
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
            
            // --- BOTÓN DE ENVÍO ---
            Container(
              padding: const EdgeInsets.all(24.0),
              decoration: BoxDecoration(
                color: backgroundColor,
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), offset: const Offset(0, -4), blurRadius: 10)]
              ),
              child: SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: _submitRequest,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: cyanActionColor,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 0,
                  ),
                  child: const Text('Enviar Reporte Técnico', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}