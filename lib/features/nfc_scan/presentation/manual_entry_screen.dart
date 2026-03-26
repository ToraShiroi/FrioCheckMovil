import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ManualEntryScreen extends StatefulWidget {
  final bool isEndingVisit;
  final Map<String, dynamic>? extra; // Recibimos el mapa con rol y rutas

  const ManualEntryScreen({
    super.key, 
    this.isEndingVisit = false, 
    this.extra,
  });

  @override
  State<ManualEntryScreen> createState() => _ManualEntryScreenState();
}

class _ManualEntryScreenState extends State<ManualEntryScreen> {
  final TextEditingController _serialController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _serialController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  void _processAction() async {
    final String serial = _serialController.text.trim();
    
    if (serial.isEmpty && _nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: const Text('Ingrese al menos un dato del cliente.'),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ));
      return;
    }

    setState(() => _isLoading = true);
    await Future.delayed(const Duration(seconds: 1));
    setState(() => _isLoading = false);

    if (mounted) {
      // --- LÓGICA DE NAVEGACIÓN CORREGIDA ---
      // Obtenemos el rol y lo normalizamos a mayúsculas para evitar errores
      final String role = (widget.extra?['role'] ?? 'VENDOR').toString().toUpperCase();
      final String? nextRoute = widget.extra?['nextRoute'];

      if (widget.isEndingVisit) {
        // --- FINALIZAR VISITA (CHECK-OUT) ---
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Visita finalizada correctamente'),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ));
        
        // Redirección según rol exacto de la DB
        if (role == 'TECHNICIAN') {
          context.go('/technician-dashboard');
        } else if (role == 'DRIVER') {
          context.go('/transport-dashboard');
        } else {
          context.go('/home'); // Vendedor / Default
        }
      } else {
        // --- INICIAR VISITA (CHECK-IN) ---
        if (nextRoute != null) {
          // Prioridad: Si el router nos dijo exactamente a dónde ir
          final finalRoute = nextRoute.replaceAll(':id', serial);
          context.pushReplacement(finalRoute, extra: 'INGRESO_MANUAL');
        } else if (role == 'TECHNICIAN') {
          context.pushReplacement('/technician-visit/$serial', extra: 'INGRESO_MANUAL');
        } else if (role == 'DRIVER') {
          // Si es transportista y no hay nextRoute, lo mandamos a su vista de entrega
          context.pushReplacement('/transport-delivery/$serial', extra: 'INGRESO_MANUAL');
        } else {
          // Por defecto: Vendedor
          context.pushReplacement('/customer-visit', extra: 'INGRESO_MANUAL');
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    // Adaptación de colores según el ROL
    final String role = (widget.extra?['role'] ?? 'VENDOR').toString().toUpperCase();
    final bool isServiceRole = role == 'TECHNICIAN' || role == 'DRIVER';
    
    final highlightColor = isServiceRole 
        ? (isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8))
        : (isDark ? const Color(0xFF00E5FF) : const Color(0xFFE85D04));
        
    final primaryAccent = isServiceRole 
        ? const Color(0xFF00B4D8) 
        : const Color(0xFFE85D04);

    final backgroundColor = isDark ? const Color(0xFF09101C) : const Color(0xFFF8F9FA);
    final textColor = colorScheme.onSurface;
    final inputFillColor = isDark ? const Color(0xFF131B2A) : Colors.white;
    final labelColor = isDark ? Colors.grey.shade400 : const Color(0xFF1E232C);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar( // Corregido de app_bar a appBar
        backgroundColor: Colors.transparent, 
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: textColor), 
          onPressed: () => context.pop()
        ),
        title: Text(
          widget.isEndingVisit ? 'Finalizar Visita' : 'Iniciar Visita', 
          style: TextStyle(color: textColor, fontSize: 16, fontWeight: FontWeight.bold)
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: primaryAccent.withOpacity(0.1), 
                      shape: BoxShape.circle
                    ),
                    child: Icon(
                      widget.isEndingVisit ? Icons.exit_to_app : Icons.person_search, 
                      size: 40, 
                      color: primaryAccent
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    widget.isEndingVisit ? 'Confirmar Salida' : 'Identificar Cliente', 
                    textAlign: TextAlign.center, 
                    style: TextStyle(color: textColor, fontSize: 22, fontWeight: FontWeight.bold)
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.isEndingVisit 
                        ? 'Vuelva a ingresar los datos de la máquina\npara confirmar su salida.' 
                        : 'Ingrese los datos del cliente para iniciar el pedido\nmanualmente.', 
                    textAlign: TextAlign.center, 
                    style: TextStyle(color: isDark ? Colors.grey.shade400 : Colors.grey.shade600, fontSize: 13, height: 1.4)
                  ),
                  const SizedBox(height: 40),
                  Align(
                    alignment: Alignment.centerLeft, 
                    child: Text('NÚMERO DE SERIE DE LA MÁQUINA', 
                      style: TextStyle(color: labelColor, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 0.5))
                  ),
                  const SizedBox(height: 8),
                  _buildTextField(
                    controller: _serialController, 
                    hint: 'Ej: SN123456789', 
                    icon: Icons.qr_code_scanner, 
                    isDark: isDark, 
                    fillColor: inputFillColor, 
                    iconColor: highlightColor,
                    accentColor: primaryAccent,
                  ),
                  const SizedBox(height: 24),
                  Align(
                    alignment: Alignment.centerLeft, 
                    child: Text('NOMBRE DEL CLIENTE', 
                      style: TextStyle(color: labelColor, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 0.5))
                  ),
                  const SizedBox(height: 8),
                  _buildTextField(
                    controller: _nameController, 
                    hint: 'Ej: Juan Pérez', 
                    icon: Icons.person_outline, 
                    isDark: isDark, 
                    fillColor: inputFillColor, 
                    iconColor: highlightColor,
                    accentColor: primaryAccent,
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24.0, 0, 24.0, 24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: double.infinity, height: 56,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _processAction,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryAccent, 
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), 
                      elevation: isDark ? 0 : 5, 
                      shadowColor: primaryAccent.withOpacity(0.4)
                    ),
                    child: _isLoading 
                        ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3)) 
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center, 
                            children: [
                              Text(widget.isEndingVisit ? 'Finalizar Visita' : 'Continuar', 
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)), 
                              const SizedBox(width: 8), 
                              Icon(widget.isEndingVisit ? Icons.check : Icons.arrow_forward_ios, color: Colors.white, size: 14)
                            ]
                          ),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity, height: 56,
                  child: OutlinedButton(
                    onPressed: () => context.pop(), 
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: isDark ? Colors.white.withOpacity(0.1) : Colors.grey.shade300), 
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))
                    ), 
                    child: Text('Cancelar', style: TextStyle(color: isDark ? Colors.white : Colors.grey.shade600, fontWeight: FontWeight.bold, fontSize: 16))
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller, 
    required String hint, 
    required IconData icon, 
    required bool isDark, 
    required Color fillColor, 
    required Color iconColor,
    required Color accentColor,
  }) {
    return TextField(
      controller: controller, 
      style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontSize: 16), 
      decoration: InputDecoration(
        hintText: hint, 
        hintStyle: TextStyle(color: Colors.grey.shade400, fontWeight: FontWeight.normal), 
        filled: true, 
        fillColor: fillColor, 
        prefixIcon: Icon(icon, color: isDark ? iconColor : Colors.grey.shade400), 
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16), 
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: isDark ? Colors.white.withOpacity(0.1) : Colors.grey.shade300)), 
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade200)), 
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: accentColor, width: 2))
      )
    );
  }
}