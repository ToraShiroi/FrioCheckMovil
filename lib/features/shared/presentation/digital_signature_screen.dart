import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:signature/signature.dart';

class DigitalSignatureScreen extends StatefulWidget {
  final String title;
  final String documentId;

  const DigitalSignatureScreen({
    super.key,
    this.title = 'Firma de Conformidad',
    this.documentId = 'Documento',
  });

  @override
  State<DigitalSignatureScreen> createState() => _DigitalSignatureScreenState();
}

class _DigitalSignatureScreenState extends State<DigitalSignatureScreen> {
  // Controlador del lienzo de firma
  late SignatureController _signatureController;
  bool _isInitialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Inicializamos el controlador aquí para poder leer el Modo Oscuro/Claro
    if (!_isInitialized) {
      final isDark = Theme.of(context).brightness == Brightness.dark;
      _signatureController = SignatureController(
        penColor: isDark
            ? Colors.white
            : Colors.black87, // <-- El color se define al nacer
        penStrokeWidth: 4,
        exportBackgroundColor: Colors.transparent,
      );
      _isInitialized = true;
    }
  }

  @override
  void dispose() {
    _signatureController.dispose();
    super.dispose();
  }

  void _clearSignature() {
    _signatureController.clear();
  }

  Future<void> _saveSignature() async {
    if (_signatureController.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor, ingrese su firma antes de confirmar.'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    // Capturamos el messenger ANTES del await para evitar fugas de contexto
    final messenger = ScaffoldMessenger.of(context);

    // Exportar la firma a bytes
    final Uint8List? signatureBytes = await _signatureController.toPngBytes();

    if (!mounted) return;

    if (signatureBytes != null) {
      // SIMULACIÓN DE ÉXITO Y ENVÍO
      messenger.showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.verified, color: Colors.white),
              const SizedBox(width: 8),
              Expanded(child: Text('${widget.title} guardada exitosamente.')),
            ],
          ),
          backgroundColor: const Color(0xFF10B981), // Verde éxito
          behavior: SnackBarBehavior.floating,
        ),
      );

      // Regresar a la pantalla anterior indicando éxito (true)
      context.pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final backgroundColor =
        isDark ? const Color(0xFF09101C) : const Color(0xFFF8F9FA);
    final primaryText = isDark ? Colors.white : const Color(0xFF1E232C);
    final secondaryText = isDark ? Colors.grey.shade400 : Colors.grey.shade600;
    final primaryCyan =
        isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.close, color: primaryCyan),
          onPressed: () => context.pop(false),
        ),
        title: Text(widget.title,
            style: TextStyle(
                color: primaryText, fontSize: 16, fontWeight: FontWeight.bold)),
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
                    // --- ENCABEZADO LEGAL ---
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: primaryCyan.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: primaryCyan.withOpacity(0.3)),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.info_outline,
                              color: primaryCyan, size: 20),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Al firmar este documento, el cliente confirma la recepción conforme de los servicios o productos detallados en el ${widget.documentId}.',
                              style: TextStyle(
                                  color:
                                      isDark ? Colors.white70 : Colors.black87,
                                  fontSize: 12,
                                  height: 1.4),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),

                    // --- ÁREA DE FIRMA ---
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('FIRMA DEL CLIENTE',
                            style: TextStyle(
                                color: secondaryText,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.5)),
                        TextButton.icon(
                          onPressed: _clearSignature,
                          icon: const Icon(Icons.cleaning_services_outlined,
                              size: 14),
                          label: const Text('Limpiar',
                              style: TextStyle(fontSize: 12)),
                          style: TextButton.styleFrom(
                            foregroundColor: primaryCyan,
                            padding: EdgeInsets.zero,
                            minimumSize: const Size(50, 20),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                        )
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Lienzo de la firma
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        decoration: BoxDecoration(
                          color:
                              isDark ? const Color(0xFF1A2232) : Colors.white,
                          border: Border.all(
                              color: isDark
                                  ? Colors.white.withOpacity(0.1)
                                  : Colors.grey.shade300,
                              width: 2),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Signature(
                          controller: _signatureController,
                          height: 300,
                          backgroundColor: Colors.transparent,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Center(
                      child: Text('Firme dentro del recuadro usando su dedo',
                          style: TextStyle(color: secondaryText, fontSize: 12)),
                    ),
                  ],
                ),
              ),
            ),

            // --- BOTÓN CONFIRMAR ---
            Container(
              padding: const EdgeInsets.all(24.0),
              decoration: BoxDecoration(color: backgroundColor, boxShadow: [
                BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    offset: const Offset(0, -4),
                    blurRadius: 10)
              ]),
              child: SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton.icon(
                  onPressed: _saveSignature,
                  icon: const Icon(Icons.check, color: Colors.white),
                  label: const Text('CONFIRMAR Y FIRMAR',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.0)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryCyan,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
