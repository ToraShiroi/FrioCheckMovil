import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class SimpleCustomerProfileScreen extends StatelessWidget {
  const SimpleCustomerProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final backgroundColor =
        isDark ? const Color(0xFF09101C) : const Color(0xFFF8F9FA);
    final cardColor = isDark ? const Color(0xFF131B2A) : Colors.white;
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
          icon:
              Icon(Icons.arrow_back, color: isDark ? primaryCyan : primaryCyan),
          onPressed: () => context.pop(),
        ),
        title: Text('Detalle de Visita',
            style: TextStyle(
                color: primaryText, fontSize: 18, fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. CABECERA DEL CLIENTE
            Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color:
                        const Color(0xFF6B705C), // Color oliva característico
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.storefront,
                      color: Colors.white, size: 30),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Mini Market Los Pinos',
                          style: TextStyle(
                              color: primaryText,
                              fontSize: 20,
                              fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text('ID: #88291 • Activo',
                          style: TextStyle(
                              color: isDark ? primaryCyan : primaryCyan,
                              fontSize: 12,
                              fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),

            // 2. UBICACIÓN Y CONTACTO
            Text('INFORMACIÓN GENERAL',
                style: TextStyle(
                    color: secondaryText,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5)),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                    color: isDark
                        ? Colors.white.withOpacity(0.05)
                        : Colors.grey.shade200),
              ),
              child: Column(
                children: [
                  _buildInfoRow(
                      Icons.location_on_outlined,
                      'Dirección',
                      'Av. Las Industrias 1420, San Miguel',
                      primaryText,
                      secondaryText,
                      primaryCyan),
                  const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Divider(height: 1)),
                  _buildInfoRow(
                      Icons.person_outline,
                      'Encargado',
                      'Roberto Sánchez',
                      primaryText,
                      secondaryText,
                      primaryCyan),
                  const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Divider(height: 1)),
                  _buildInfoRow(
                      Icons.phone_outlined,
                      'Teléfono',
                      '+56 9 1234 5678',
                      primaryText,
                      secondaryText,
                      primaryCyan),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // 3. MÁQUINAS INSTALADAS
            Text('ACTIVOS REFRIGERADOS',
                style: TextStyle(
                    color: secondaryText,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5)),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                    color: isDark
                        ? Colors.white.withOpacity(0.05)
                        : Colors.grey.shade200),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isDark
                          ? primaryCyan.withOpacity(0.1)
                          : primaryCyan.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Icons.kitchen,
                        color: isDark ? primaryCyan : const Color(0xFF00B4D8),
                        size: 28),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Congeladora Horizontal 500L',
                            style: TextStyle(
                                color: primaryText,
                                fontSize: 14,
                                fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Text('Modelo: FrioMax Pro • Serie: SN-88219',
                            style:
                                TextStyle(color: secondaryText, fontSize: 11)),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(Icons.check_circle,
                                color: const Color(0xFF10B981), size: 14),
                            const SizedBox(width: 4),
                            Text('Operativa',
                                style: TextStyle(
                                    color: const Color(0xFF10B981),
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold)),
                          ],
                        )
                      ],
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

  Widget _buildInfoRow(IconData icon, String label, String value,
      Color primaryText, Color secondaryText, Color iconColor) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: iconColor, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(color: secondaryText, fontSize: 11)),
              const SizedBox(height: 2),
              Text(value,
                  style: TextStyle(
                      color: primaryText,
                      fontSize: 14,
                      fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ],
    );
  }
}
