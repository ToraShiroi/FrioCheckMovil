import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

class SimpleCustomerProfileScreen extends StatelessWidget {
  const SimpleCustomerProfileScreen({super.key});

  Future<void> _makeCall(String phone) async {
    // Limpieza de caracteres para el dialer
    final cleanPhone = phone.replaceAll(RegExp(r'\s+'), '').replaceAll('(', '').replaceAll(')', '');
    final Uri telUri = Uri.parse("tel:$cleanPhone");
    if (await canLaunchUrl(telUri)) {
      await launchUrl(telUri);
    }
  }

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

    const String customerPhone = '+56 9 1234 5678';

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon:
              Icon(Icons.arrow_back_ios_new, color: primaryCyan),
          onPressed: () => context.pop(),
        ),
        title: Text('Perfil del Cliente',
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
                    color: primaryCyan.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: primaryCyan, width: 1),
                  ),
                  child: Icon(Icons.storefront,
                      color: primaryCyan, size: 30),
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
                              color: primaryCyan,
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
                      icon: Icons.location_on_outlined,
                      label: 'Dirección',
                      value: 'Av. Las Industrias 1420, San Miguel',
                      primaryText: primaryText,
                      secondaryText: secondaryText,
                      iconColor: primaryCyan),
                  const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Divider(height: 1)),
                  _buildInfoRow(
                      icon: Icons.person_outline,
                      label: 'Encargado',
                      value: 'Roberto Sánchez',
                      primaryText: primaryText,
                      secondaryText: secondaryText,
                      iconColor: primaryCyan),
                  const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Divider(height: 1)),
                  _buildInfoRow(
                      icon: Icons.phone_outlined,
                      label: 'Teléfono',
                      value: customerPhone,
                      primaryText: primaryText,
                      secondaryText: secondaryText,
                      iconColor: primaryCyan,
                      trailing: IconButton(
                        icon: Icon(Icons.call, color: primaryCyan, size: 20),
                        onPressed: () => _makeCall(customerPhone),
                      )),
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
                      color: primaryCyan.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Icons.kitchen,
                        color: primaryCyan,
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
                            const Icon(Icons.check_circle,
                                color: Color(0xFF10B981), size: 14),
                            const SizedBox(width: 4),
                            Text('Operativa',
                                style: TextStyle(
                                    color: const Color(0xFF10B981).withOpacity(0.9),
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

  Widget _buildInfoRow({
    required IconData icon, 
    required String label, 
    required String value,
    required Color primaryText, 
    required Color secondaryText, 
    required Color iconColor,
    Widget? trailing
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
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
        if (trailing != null) trailing,
      ],
    );
  }
}
