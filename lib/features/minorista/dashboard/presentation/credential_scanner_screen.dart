import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:go_router/go_router.dart';

class CredentialScannerScreen extends StatefulWidget {
  const CredentialScannerScreen({super.key});

  @override
  State<CredentialScannerScreen> createState() => _CredentialScannerScreenState();
}

class _CredentialScannerScreenState extends State<CredentialScannerScreen> {
  final MobileScannerController controller = MobileScannerController();
  bool _isScanning = true;

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (!_isScanning) return;
    
    final List<Barcode> barcodes = capture.barcodes;
    if (barcodes.isNotEmpty) {
      final String? code = barcodes.first.rawValue;
      if (code != null) {
        setState(() => _isScanning = false);
        // Navegamos al resultado pasando los datos
        context.pushReplacement('/minorista/verification-result', extra: code);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cyanColor = isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8);

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Escanear Credencial', 
          style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => context.pop(),
        ),
        actions: [
          IconButton(
            color: Colors.white,
            icon: ValueListenableBuilder<MobileScannerState>(
              valueListenable: controller,
              builder: (context, state, child) {
                switch (state.torchState) {
                  case TorchState.off:
                    return const Icon(Icons.flash_off, color: Colors.grey);
                  case TorchState.on:
                    return const Icon(Icons.flash_on, color: Colors.yellow);
                  case TorchState.auto:
                    return const Icon(Icons.flash_auto, color: Colors.blueAccent);
                  case TorchState.unavailable:
                  default:
                    return const Icon(Icons.flash_off, color: Colors.white24);
                }
              },
            ),
            iconSize: 24.0,
            onPressed: () => controller.toggleTorch(),
          ),
        ],
      ),
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          MobileScanner(
            controller: controller,
            onDetect: _onDetect,
          ),
          
          // OVERLAY PERSONALIZADO
          CustomPaint(
            painter: _ScannerOverlayPainter(cyanColor: cyanColor),
            child: Container(),
          ),
          
          // INSTRUCCIONES
          Positioned(
            bottom: 80,
            left: 0,
            right: 0,
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.6),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: const Text(
                    'CENTRA EL CÓDIGO QR DE LA CREDENCIAL',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'La verificación es automática',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ScannerOverlayPainter extends CustomPainter {
  final Color cyanColor;
  _ScannerOverlayPainter({required this.cyanColor});

  @override
  void paint(Canvas canvas, Size size) {
    final double scanAreaWidth = size.width * 0.7;
    final double scanAreaHeight = scanAreaWidth;
    final Rect scanRect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: scanAreaWidth,
      height: scanAreaHeight,
    );

    // Fondo semitransparente oscuro alrededor
    final Paint backgroundPaint = Paint()..color = Colors.black.withOpacity(0.5);
    
    Path backgroundPath = Path()..addRect(Rect.fromLTWH(0, 0, size.width, size.height));
    Path scanPath = Path()..addRect(scanRect);
    
    canvas.drawPath(
      Path.combine(PathOperation.difference, backgroundPath, scanPath),
      backgroundPaint,
    );

    // Esquinas Cyan
    final Paint borderPaint = Paint()
      ..color = cyanColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0
      ..strokeCap = StrokeCap.round;

    const double cornerSize = 40.0;
    
    // Superior Izquierda
    canvas.drawLine(
      scanRect.topLeft, 
      scanRect.topLeft + const Offset(cornerSize, 0), 
      borderPaint
    );
    canvas.drawLine(
      scanRect.topLeft, 
      scanRect.topLeft + const Offset(0, cornerSize), 
      borderPaint
    );

    // Superior Derecha
    canvas.drawLine(
      scanRect.topRight, 
      scanRect.topRight - const Offset(cornerSize, 0), 
      borderPaint
    );
    canvas.drawLine(
      scanRect.topRight, 
      scanRect.topRight + const Offset(0, cornerSize), 
      borderPaint
    );

    // Inferior Izquierda
    canvas.drawLine(
      scanRect.bottomLeft, 
      scanRect.bottomLeft + const Offset(cornerSize, 0), 
      borderPaint
    );
    canvas.drawLine(
      scanRect.bottomLeft, 
      scanRect.bottomLeft - const Offset(0, cornerSize), 
      borderPaint
    );

    // Inferior Derecha
    canvas.drawLine(
      scanRect.bottomRight, 
      scanRect.bottomRight - const Offset(cornerSize, 0), 
      borderPaint
    );
    canvas.drawLine(
      scanRect.bottomRight, 
      scanRect.bottomRight - const Offset(0, cornerSize), 
      borderPaint
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
