import 'dart:io';
import 'dart:typed_data';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:intl/intl.dart';

class ImageProcessorService {
  
  /// Procesa una imagen: añade marca de agua y comprime.
  static Future<File?> processEvidenceImage({
    required File originalFile,
    required String assetId,
    String? location,
  }) async {
    try {
      // 1. Leer la imagen
      final Uint8List bytes = await originalFile.readAsBytes();
      img.Image? image = img.decodeImage(bytes);
      
      if (image == null) return null;

      // 2. Añadir Marca de Agua
      final String timestamp = DateFormat('dd/MM/yyyy HH:mm:ss').format(DateTime.now());
      final String watermarkText = 'FRIOCHECK | ID: $assetId | $timestamp${location != null ? ' | GPS: $location' : ''}';

      // Dibujar fondo de barra inferior (negro semitransparente)
      final int barHeight = (image.height * 0.05).toInt().clamp(40, 100);
      img.fillRect(
        image,
        x1: 0, 
        y1: image.height - barHeight, 
        x2: image.width, 
        y2: image.height,
        color: img.ColorUint8.rgba(0, 0, 0, 160),
      );

      // Dibujar texto
      img.drawString(
        image,
        watermarkText,
        font: img.arial24,
        x: 20,
        y: image.height - (barHeight ~/ 2) - 12,
        color: img.ColorUint8.rgba(255, 255, 255, 255),
      );

      // 3. Guardar imagen temporal con marca de agua
      final Directory tempDir = await getTemporaryDirectory();
      final String tempPath = '${tempDir.path}/temp_watermark_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final File tempFile = File(tempPath);
      await tempFile.writeAsBytes(img.encodeJpg(image, quality: 90));

      // 4. Compresión Final Inteligente
      final String finalPath = '${tempDir.path}/evidence_${DateTime.now().millisecondsSinceEpoch}.jpg';
      
      final XFile? compressedXFile = await FlutterImageCompress.compressAndGetFile(
        tempFile.path,
        finalPath,
        quality: 80,
        minWidth: 1280,
        minHeight: 1280,
      );

      // Limpieza del temporal intermedio
      if (await tempFile.exists()) await tempFile.delete();

      if (compressedXFile == null) return null;
      return File(compressedXFile.path);
      
    } catch (e) {
      print('Error al procesar imagen: $e');
      return null;
    }
  }
}
