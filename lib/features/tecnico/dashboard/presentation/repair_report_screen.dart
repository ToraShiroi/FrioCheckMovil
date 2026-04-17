import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:FrioCheck/features/shared/presentation/widgets/app_user_avatar.dart';

class RepairReportScreen extends StatefulWidget {
  final String assetId;
  const RepairReportScreen({super.key, required this.assetId});

  @override
  State<RepairReportScreen> createState() => _RepairReportScreenState();
}

class _RepairReportScreenState extends State<RepairReportScreen> {
  final List<String> _commonParts = [
    'Compresor 1/3 HP',
    'Termostato Digital',
    'Ventilador Condensador',
    'Filtro Deshidratador',
    'Carga Refrigerante R134a/R600',
    'Relay de Arranque',
    'Capacitor de Marcha',
  ];

  final Set<String> _selectedParts = {};
  final TextEditingController _diagnosisController = TextEditingController();
  final TextEditingController _resolutionController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryCyan = isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8);
    final backgroundColor = isDark ? const Color(0xFF09101C) : const Color(0xFFF8F9FA);
    final cardColor = isDark ? const Color(0xFF131B2A) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF1E232C);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: isDark ? Colors.amber.shade400 : Colors.amber.shade700),
            const SizedBox(width: 8),
            const Text('Acción Requerida', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ],
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: primaryCyan),
          onPressed: () => context.pop(),
        ),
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
            Text('ID EQUIPO: ${widget.assetId}', 
                 style: TextStyle(color: primaryCyan, fontWeight: FontWeight.bold, fontSize: 12)),
            const SizedBox(height: 24),
            
            _buildSectionLabel('DIAGNÓSTICO TÉCNICO', textColor),
            const SizedBox(height: 12),
            _buildTextField(_diagnosisController, 'Describe el problema encontrado...', cardColor, isDark, textColor),
            
            const SizedBox(height: 32),
            
            _buildSectionLabel('REPUESTOS UTILIZADOS', textColor),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade200),
              ),
              child: Column(
                children: _commonParts.map((part) {
                  final isSelected = _selectedParts.contains(part);
                  return CheckboxListTile(
                    title: Text(part, style: TextStyle(color: textColor, fontSize: 14)),
                    value: isSelected,
                    activeColor: primaryCyan,
                    checkColor: Colors.black,
                    onChanged: (val) {
                      setState(() {
                        if (val == true) {
                          _selectedParts.add(part);
                        } else {
                          _selectedParts.remove(part);
                        }
                      });
                    },
                  );
                }).toList(),
              ),
            ),
            
            const SizedBox(height: 32),
            
            _buildSectionLabel('SOLUCIÓN Y NOTAS FINALIZACIÓN', textColor),
            const SizedBox(height: 12),
            _buildTextField(_resolutionController, 'Detalla los trabajos realizados...', cardColor, isDark, textColor),
            
            const SizedBox(height: 40),
            
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: const Text('Reporte de reparación guardado'), backgroundColor: primaryCyan)
                  );
                  context.pop();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryCyan,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: const Text('GUARDAR REPORTE', 
                           style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionLabel(String text, Color textColor) {
    return Text(text, 
                style: TextStyle(color: textColor.withOpacity(0.5), fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.2));
  }

  Widget _buildTextField(TextEditingController controller, String hint, Color cardColor, bool isDark, Color textColor) {
    return TextField(
      controller: controller,
      maxLines: 3,
      style: TextStyle(color: textColor),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: textColor.withOpacity(0.3)),
        fillColor: cardColor,
        filled: true,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: isDark ? Colors.white.withOpacity(0.1) : Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: isDark ? Colors.white.withOpacity(0.1) : Colors.grey.shade300),
        ),
      ),
    );
  }
}
