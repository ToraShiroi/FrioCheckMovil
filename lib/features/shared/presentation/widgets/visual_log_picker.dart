import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import '../../domain/services/image_processor_service.dart';

class VisualLogPicker extends StatefulWidget {
  final String assetId;
  final Function(List<File>) onImagesChanged;

  const VisualLogPicker({
    super.key,
    required this.assetId,
    required this.onImagesChanged,
  });

  @override
  State<VisualLogPicker> createState() => _VisualLogPickerState();
}

class _VisualLogPickerState extends State<VisualLogPicker> {
  final List<String> labels = [
    'VISTA FRONTAL',
    'LATERAL IZQ',
    'LATERAL DER',
    'MOTOR / SERIE'
  ];
  
  final List<File?> _images = List.filled(4, null);
  final List<bool> _isProcessing = List.filled(4, false);

  Future<void> _pickImage(int index) async {
    final picker = ImagePicker();
    final XFile? pickedFile = await picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 1920,
    );

    if (pickedFile == null) return;

    setState(() => _isProcessing[index] = true);

    try {
      String? locationStr;
      try {
        Position position = await Geolocator.getCurrentPosition(
            desiredAccuracy: LocationAccuracy.medium);
        locationStr = '${position.latitude.toStringAsFixed(4)}, ${position.longitude.toStringAsFixed(4)}';
      } catch (_) {
        locationStr = 'GPS No disponible';
      }

      final processedFile = await ImageProcessorService.processEvidenceImage(
        originalFile: File(pickedFile.path),
        assetId: widget.assetId,
        location: locationStr,
      );

      if (processedFile != null) {
        setState(() {
          _images[index] = processedFile;
        });
        widget.onImagesChanged(_images.whereType<File>().toList());
      }
    } finally {
      setState(() => _isProcessing[index] = false);
    }
  }

  void _removeImage(int index) {
    setState(() {
      _images[index] = null;
    });
    widget.onImagesChanged(_images.whereType<File>().toList());
  }

  // NUEVA FUNCIONALIDAD: VISTA PREVIA CON ZOOM
  Future<void> _showImagePreview(int index) async {
    final image = _images[index];
    if (image == null) return;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryCyan = isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8);

    final bool? repeat = await showGeneralDialog<bool>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Cerrar',
      pageBuilder: (context, anim1, anim2) {
        return Scaffold(
          backgroundColor: Colors.black.withOpacity(0.9),
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            title: Text(labels[index], style: const TextStyle(color: Colors.white, fontSize: 14)),
            leading: IconButton(
              icon: const Icon(Icons.close, color: Colors.white),
              onPressed: () => Navigator.pop(context, false),
            ),
            actions: [
              TextButton.icon(
                onPressed: () => Navigator.pop(context, true),
                icon: const Icon(Icons.refresh, color: Colors.redAccent, size: 20),
                label: const Text('REPETIR', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: Center(
            child: InteractiveViewer(
              minScale: 0.5,
              maxScale: 4.0,
              child: Image.file(image, fit: BoxFit.contain),
            ),
          ),
        );
      },
    );

    if (repeat == true) {
      _removeImage(index);
      _pickImage(index);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cyanColor = isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'BITÁCORA VISUAL DE ESTADO',
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 16),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1,
          ),
          itemCount: 4,
          itemBuilder: (context, index) {
            final image = _images[index];
            final isProcessing = _isProcessing[index];

            return Container(
              decoration: BoxDecoration(
                color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade100,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: image != null ? cyanColor : (isDark ? Colors.white10 : Colors.grey.shade300),
                  width: image != null ? 2 : 1,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (image != null)
                      Image.file(image, fit: BoxFit.cover)
                    else
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.camera_alt_outlined,
                            color: isDark ? Colors.white38 : Colors.grey.shade400,
                            size: 32,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            labels[index],
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                              color: isDark ? Colors.white38 : Colors.grey.shade500,
                            ),
                          ),
                        ],
                      ),
                    
                    if (isProcessing)
                      Container(
                        color: Colors.black45,
                        child: const Center(
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                    
                    // GESTIÓN DE TAPS
                    Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: isProcessing 
                          ? null 
                          : () {
                              if (image == null) {
                                _pickImage(index);
                              } else {
                                _showImagePreview(index);
                              }
                            },
                        child: const SizedBox.expand(),
                      ),
                    ),

                    if (image != null && !isProcessing)
                      Positioned(
                        top: 8,
                        right: 8,
                        child: GestureDetector(
                          onTap: () => _removeImage(index),
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.close, color: Colors.white, size: 16),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
