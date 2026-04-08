import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class TechnicianVisitSummaryScreen extends StatelessWidget {
  final String visitId;

  const TechnicianVisitSummaryScreen({super.key, required this.visitId});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final backgroundColor = isDark ? const Color(0xFF09101C) : const Color(0xFFF8F9FA);
    final cardColor = isDark ? const Color(0xFF131B2A) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF1E232C);
    final subtitleColor = isDark ? Colors.grey.shade400 : const Color(0xFF5A5A5A);
    final primaryCyan = isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8);
    final greenColor = const Color(0xFF10B981);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Builder(
          builder: (context) => IconButton(
            icon: Icon(Icons.arrow_back_ios_new, color: primaryCyan),
            onPressed: () => context.pop(),
          ),
        ),
        title: Text(
          'Resumen de Mantención',
          style: TextStyle(color: textColor, fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ESTADO Y FECHA
            Center(
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: greenColor.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.check_circle_outline, color: greenColor, size: 48),
                  ),
                  const SizedBox(height: 16),
                  Text('Mantención Finalizada',
                    style: TextStyle(color: textColor, fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text('Folio $visitId • 08 Abr, 2026',
                    style: TextStyle(color: subtitleColor, fontSize: 14)),
                ],
              ),
            ),
            const SizedBox(height: 40),

            // DATOS DEL LOCAL
            Text('DATOS DEL LOCAL',
                style: TextStyle(color: subtitleColor, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(16),
                border: isDark ? Border.all(color: Colors.white.withOpacity(0.05)) : Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                children: [
                  _buildSummaryRow(Icons.storefront, 'Local', 'Mini Market Los Pinos', primaryCyan, textColor, subtitleColor),
                  const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Divider(height: 1)),
                  _buildSummaryRow(Icons.location_on_outlined, 'Dirección', 'Av. Recoleta 5400', primaryCyan, textColor, subtitleColor),
                  const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Divider(height: 1)),
                  _buildSummaryRow(Icons.kitchen, 'Equipo', 'Congeladora Horizontal FrioMax', primaryCyan, textColor, subtitleColor),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // TRABAJO REALIZADO
            Text('TRABAJO REALIZADO',
                style: TextStyle(color: subtitleColor, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(16),
                border: isDark ? Border.all(color: Colors.white.withOpacity(0.05)) : Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                children: [
                  _buildSummaryRow(Icons.build_circle_outlined, 'Acción', 'Cambio de Compresor y Carga de Gas', primaryCyan, textColor, subtitleColor),
                  const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Divider(height: 1)),
                  _buildSummaryRow(Icons.timer_outlined, 'Duración', '1 h 45 min', primaryCyan, textColor, subtitleColor),
                  const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Divider(height: 1)),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.notes, color: primaryCyan, size: 20),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Observaciones', style: TextStyle(color: subtitleColor, fontSize: 11)),
                            const SizedBox(height: 2),
                            Text('Se reemplazó compresor de 1/3 HP dañado por alza de voltaje. El equipo quedó enfriando a -18°C perfectamente. Firma de conformidad capturada.',
                              style: TextStyle(color: textColor, fontSize: 14, height: 1.4)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
            
            // BOTÓN RETORNO
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => context.pop(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryCyan,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Text('Volver al Historial',
                    style: TextStyle(color: isDark ? const Color(0xFF09101C) : Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryRow(IconData icon, String label, String value, Color iconColor, Color textColor, Color subtitleColor) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: iconColor, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(color: subtitleColor, fontSize: 11)),
              const SizedBox(height: 2),
              Text(value, style: TextStyle(color: textColor, fontSize: 14, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ],
    );
  }
}
