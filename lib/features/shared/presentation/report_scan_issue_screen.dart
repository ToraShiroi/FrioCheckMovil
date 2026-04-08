import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../services/api_service.dart';

class ReportScanIssueScreen extends StatefulWidget {
  const ReportScanIssueScreen({super.key});

  @override
  State<ReportScanIssueScreen> createState() => _ReportScanIssueScreenState();
}

class _ReportScanIssueScreenState extends State<ReportScanIssueScreen> {
  // Inicializamos con la primera opción seleccionada, igual que en tu diseño
  String _selectedReason = 'Tag dañado o ilegible';
  bool _isLoading = false;
  final ApiService _apiService = ApiService();
  final TextEditingController _identifierController = TextEditingController();

  @override
  void dispose() {
    _identifierController.dispose();
    super.dispose();
  }

  final List<String> _reasons = [
    'Tag dañado o ilegible',
    'Lector NFC del dispositivo no responde',
    'Cliente no posee tag',
    'Error de sistema desconocido',
  ];

  Future<void> _submitReport() async {
    setState(() => _isLoading = true);

    final detalleExtra = _identifierController.text.trim();
    final descripcionFinal = detalleExtra.isNotEmpty 
        ? "$_selectedReason\nIdentificador manual reportado: $detalleExtra" 
        : _selectedReason;

    // Al comunicarse con el API, pasaremos un problema genérico de escaneo 
    // y el motivo seleccionado en la descripción.
    final exito = await _apiService.crearTicket(
      title: "Problema de Escaneo NFC Reportado",
      description: descripcionFinal,
      priority: "high", // Le damos prioridad alta por ser bloqueo operativo
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (exito) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Reporte enviado exitosamente. Puede continuar su visita.'),
          backgroundColor: const Color(0xFF10B981), // Verde éxito
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      context.pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Error de conexión. No se pudo registrar el incidente.'),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Colores basados en tus mockups
    final backgroundColor =
        isDark ? const Color(0xFF09101C) : const Color(0xFFF8F9FA);
    final cardColor = isDark ? const Color(0xFF131B2A) : Colors.white;
    final primaryText = isDark ? Colors.white : const Color(0xFF1E232C);
    final secondaryText = isDark ? Colors.grey.shade400 : Colors.grey.shade600;

    // Acentos dinámicos: Naranja en Light, Cyan en Dark
    final primaryCyan =
        isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: primaryCyan),
          onPressed: () => context.pop(),
        ),
        title: Text('Reportar Problema de Escaneo',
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
                    // --- HEADER: ALERTA ---
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Icon(Icons.warning_amber_rounded,
                            color: primaryCyan, size: 28),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Seleccione el motivo del problema',
                            style: TextStyle(
                                color: primaryText,
                                fontSize: 18,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Esta información nos ayuda a mejorar el proceso de logística y soporte.',
                      style: TextStyle(
                          color: secondaryText, fontSize: 14, height: 1.4),
                    ),
                    const SizedBox(height: 32),

                    // --- LISTA DE OPCIONES (RADIO BUTTONS CUSTOM) ---
                    ..._reasons.map((reason) {
                      final isSelected = _selectedReason == reason;

                      return GestureDetector(
                        onTap: () => setState(() => _selectedReason = reason),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.only(bottom: 16),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 16),
                          decoration: BoxDecoration(
                            color: cardColor,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              // Borde de color si está seleccionado, sutil si no lo está
                              color: isSelected
                                  ? primaryCyan
                                  : (isDark
                                      ? Colors.white.withOpacity(0.05)
                                      : primaryCyan.withOpacity(0.2)),
                              width: isSelected ? 1.5 : 1,
                            ),
                            // Sombra suave solo en modo claro
                            boxShadow: isDark
                                ? []
                                : [
                                    BoxShadow(
                                        color: primaryCyan.withOpacity(0.05),
                                        blurRadius: 10,
                                        offset: const Offset(0, 4))
                                  ],
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  reason,
                                  style: TextStyle(
                                      color: primaryText,
                                      fontSize: 14,
                                      fontWeight: isSelected
                                          ? FontWeight.bold
                                          : FontWeight.w600),
                                ),
                              ),
                              // Círculo del Radio Button
                              Container(
                                width: 22,
                                height: 22,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: isSelected
                                        ? primaryCyan
                                        : Colors.grey.shade400,
                                    width: 2,
                                  ),
                                ),
                                child: isSelected
                                    ? Center(
                                        child: Container(
                                          width: 10,
                                          height: 10,
                                          decoration: BoxDecoration(
                                            color: primaryCyan,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                      )
                                    : null,
                              ),
                            ],
                          ),
                        ),
                      );
                    }),

                    const SizedBox(height: 24),
                    Text(
                      'Identificador del Cliente / Máquina',
                      style: TextStyle(
                          color: primaryText,
                          fontSize: 16,
                          fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Si lo conoces, ingresa a quién trataste de visitar para que soporte acuda.',
                      style: TextStyle(
                          color: secondaryText, fontSize: 13, height: 1.3),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _identifierController,
                      style: TextStyle(color: primaryText, fontSize: 14),
                      decoration: InputDecoration(
                        hintText: 'Ej. Almacén Don Tito / Máquina ABC-123',
                        hintStyle: TextStyle(color: secondaryText, fontSize: 14),
                        filled: true,
                        fillColor: cardColor,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: isDark ? Colors.white.withOpacity(0.05) : primaryCyan.withOpacity(0.2),
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: isDark ? Colors.white.withOpacity(0.05) : primaryCyan.withOpacity(0.2),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: primaryCyan,
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // --- BOTONES INFERIORES ---
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                children: [
                  // Botón Confirmar
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _submitReport,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryCyan,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      child: _isLoading 
                          ? const SizedBox(
                              width: 24, 
                              height: 24, 
                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
                            )
                          : const Text('CONFIRMAR REPORTE',
                              style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.0)),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Botón Volver
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: TextButton(
                      onPressed: () => context.pop(),
                      style: TextButton.styleFrom(
                        // Fondo suave que cambia según el tema
                        backgroundColor: isDark
                            ? const Color(0xFF131B2A)
                            : primaryCyan.withOpacity(0.1),
                        foregroundColor: primaryCyan,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text('Volver',
                          style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: primaryCyan)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
