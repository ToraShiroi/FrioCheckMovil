import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class CustomerVisitScreen extends StatefulWidget {
  final String nfcId;

  const CustomerVisitScreen({super.key, required this.nfcId});

  @override
  State<CustomerVisitScreen> createState() => _CustomerVisitScreenState();
}

class _CustomerVisitScreenState extends State<CustomerVisitScreen> {
  bool _isVisitActive = true;

  void _showExitWarning() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Theme.of(context).brightness == Brightness.dark
            ? const Color(0xFF131B2A)
            : Colors.white,
        title: Row(
          children: [
            const Icon(Icons.warning_amber_rounded, color: Color(0xFF00E5FF)),
            const SizedBox(width: 8),
            Text('Visita en curso',
                style: TextStyle(
                    color: Theme.of(context).brightness == Brightness.dark
                        ? Colors.white
                        : Colors.black)),
          ],
        ),
        content: Text(
            'No puedes salir de esta pantalla sin finalizar la visita actual.',
            style: TextStyle(
                color: Theme.of(context).brightness == Brightness.dark
                    ? Colors.grey.shade400
                    : Colors.grey.shade700)),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Entendido',
                  style: TextStyle(
                      color: Color(0xFF00E5FF), fontWeight: FontWeight.bold))),
        ],
      ),
    );
  }

  void _endVisit() {
    setState(() => _isVisitActive = false);
    context.push('/nfc-scan',
        extra: {'isEndingVisit': true, 'expectedNfcId': widget.nfcId});
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final backgroundColor =
        isDark ? const Color(0xFF09101C) : const Color(0xFFF8F9FA);
    final cardColor = isDark ? const Color(0xFF131B2A) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF1E232C);
    final headerColor =
        isDark ? const Color(0xFF1CB4D5) : const Color(0xFF1E232C);
    final orangeColor = const Color(0xFF00E5FF);
    final redAlertColor = const Color(0xFFEF4444); // Rojo para incidentes

    return PopScope(
      canPop: !_isVisitActive,
      onPopInvokedWithResult: (bool didPop, dynamic result) {
        if (didPop) return;
        _showExitWarning();
      },
      child: Scaffold(
        backgroundColor: backgroundColor,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          automaticallyImplyLeading: false,
          title: Text('Perfil del Cliente',
              style: TextStyle(
                  color: textColor, fontSize: 16, fontWeight: FontWeight.bold)),
          centerTitle: true,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Column(
            children: [
              // CABECERA
              Stack(
                alignment: Alignment.bottomRight,
                children: [
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: isDark
                            ? const LinearGradient(
                                colors: [Color(0xFF1CB4D5), Color(0xFF00E5FF)])
                            : null,
                        color: isDark ? null : Colors.grey.shade200),
                    child: CircleAvatar(
                        radius: 45,
                        backgroundColor: Colors.grey.shade300,
                        child: const Icon(Icons.storefront,
                            size: 40, color: Colors.grey)),
                  ),
                  Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                        color: backgroundColor, shape: BoxShape.circle),
                    child: const CircleAvatar(
                        radius: 12,
                        backgroundColor: Color(0xFF00E5FF),
                        child:
                            Icon(Icons.check, color: Colors.white, size: 14)),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text('Distribuidora Sol',
                  style: TextStyle(
                      color: textColor,
                      fontSize: 22,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text('ID Cliente: #88291',
                  style: TextStyle(
                      color: isDark ? const Color(0xFF1CB4D5) : orangeColor,
                      fontSize: 12,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 24),

              // BOTONES PRINCIPALES (MODIFICADOS PARA AGREGAR "MERMAS")
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        context.push('/customer-history');
                      },
                      icon: const Icon(Icons.history,
                          color: Colors.white, size: 16),
                      label: const Text('Ver\nHistorial',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 11,
                              height: 1.1)),
                      style: ElevatedButton.styleFrom(
                          backgroundColor: orangeColor,
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12))),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        context.push('/catalog');
                      },
                      icon: Icon(Icons.shopping_cart_outlined,
                          color: orangeColor, size: 16),
                      label: Text('Realizar\nPedido',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              color: orangeColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 11,
                              height: 1.1)),
                      style: ElevatedButton.styleFrom(
                          backgroundColor: isDark
                              ? orangeColor.withOpacity(0.1)
                              : const Color(0xFFFEF0E6),
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12))),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => context.push('/mermas'),
                      icon: Icon(Icons.delete_outline,
                          color: orangeColor, size: 16),
                      label: Text('Mermas',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              color: orangeColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 11,
                              height: 1.1)),
                      style: ElevatedButton.styleFrom(
                          backgroundColor: isDark
                              ? orangeColor.withOpacity(0.1)
                              : const Color(0xFFFEF0E6),
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12))),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // --- NUEVO: BOTÓN REPORTAR INCIDENTE ---
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => context.push('/report-incident'),
                  icon: Icon(Icons.warning_amber_rounded,
                      color: redAlertColor, size: 18),
                  label: Text('Reportar Incidente',
                      style: TextStyle(
                          color: redAlertColor, fontWeight: FontWeight.bold)),
                  style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      backgroundColor: redAlertColor.withOpacity(0.05),
                      side: BorderSide(color: redAlertColor.withOpacity(0.5)),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12))),
                ),
              ),
              const SizedBox(height: 12),

              // BOTÓN FINALIZAR VISITA
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _endVisit,
                  icon: Icon(Icons.check_circle, color: orangeColor, size: 18),
                  label: Text('Finalizar Visita',
                      style: TextStyle(
                          color: orangeColor, fontWeight: FontWeight.bold)),
                  style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      side: BorderSide(
                          color: isDark
                              ? Colors.white.withOpacity(0.1)
                              : Colors.grey.shade300),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12))),
                ),
              ),
              const SizedBox(height: 32),

              // INFORMACIÓN DE CONTACTO
              _buildSectionTitle('INFORMACIÓN DE CONTACTO', headerColor),
              Container(
                decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                        color: isDark
                            ? Colors.white.withOpacity(0.05)
                            : Colors.grey.shade200)),
                child: Column(
                  children: [
                    ListTile(
                      leading: _buildIconBox(Icons.phone, isDark, orangeColor),
                      title: Text('Teléfono',
                          style: TextStyle(
                              color: Colors.grey.shade500, fontSize: 10)),
                      subtitle: Text('+56 9 8765 4321',
                          style: TextStyle(
                              color: textColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 14)),
                      trailing:
                          Icon(Icons.message, color: orangeColor, size: 20),
                    ),
                    Divider(
                        color: isDark
                            ? Colors.white.withOpacity(0.05)
                            : Colors.grey.shade200,
                        height: 1),
                    ListTile(
                      leading: _buildIconBox(Icons.email, isDark, orangeColor),
                      title: Text('Email',
                          style: TextStyle(
                              color: Colors.grey.shade500, fontSize: 10)),
                      subtitle: Text('contacto@distrisol.cl',
                          style: TextStyle(
                              color: textColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 14)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // UBICACIÓN
              _buildSectionTitle('UBICACIÓN', headerColor),
              Container(
                decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                        color: isDark
                            ? Colors.white.withOpacity(0.05)
                            : Colors.grey.shade200)),
                child: Column(
                  children: [
                    Container(
                      height: 120,
                      decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF1E2A38)
                              : const Color(0xFFE2E8F0),
                          borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(16))),
                      child: Center(
                          child: Icon(Icons.location_on,
                              color: orangeColor, size: 40)),
                    ),
                    ListTile(
                      leading: Icon(Icons.map, color: orangeColor),
                      title: Text('Av. Las Torres 450, Peñalolén',
                          style: TextStyle(
                              color: textColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 13)),
                      subtitle: Text('Región Metropolitana, Chile',
                          style: TextStyle(
                              color: Colors.grey.shade500, fontSize: 11)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // DETALLES DEL NEGOCIO
              _buildSectionTitle('DETALLES DEL NEGOCIO', headerColor),
              Row(
                children: [
                  Expanded(
                      child: _buildDetailCard(
                          'VITRINAS',
                          '4 Unidades',
                          Icons.kitchen,
                          cardColor,
                          textColor,
                          isDark,
                          orangeColor)),
                  const SizedBox(width: 12),
                  Expanded(
                      child: _buildDetailCard(
                          'ÚLTIMA VISITA',
                          '24 Oct 2023',
                          Icons.calendar_today,
                          cardColor,
                          textColor,
                          isDark,
                          orangeColor)),
                ],
              ),
              const SizedBox(height: 24),

              // ACTIVIDAD RECIENTE
              _buildSectionTitle('ACTIVIDAD RECIENTE', headerColor),
              Container(
                decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                        color: isDark
                            ? Colors.white.withOpacity(0.05)
                            : Colors.grey.shade200)),
                child: Column(
                  children: [
                    _buildActivityTile(
                        'Pedido Entregado',
                        'Orden #4521 - \$45.000 CLP',
                        'AYER',
                        Icons.shopping_bag,
                        cardColor,
                        textColor,
                        isDark,
                        orangeColor),
                    Divider(
                        color: isDark
                            ? Colors.white.withOpacity(0.05)
                            : Colors.grey.shade200,
                        height: 1),
                    _buildActivityTile(
                        'Nueva Nota',
                        'Interés en nueva línea de productos congelados.',
                        '3 DÍAS',
                        Icons.chat_bubble,
                        cardColor,
                        textColor,
                        isDark,
                        orangeColor),
                  ],
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Align(
          alignment: Alignment.centerLeft,
          child: Text(title,
              style: TextStyle(
                  color: color,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.0))),
    );
  }

  Widget _buildIconBox(IconData icon, bool isDark, Color orangeColor) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
          color:
              isDark ? orangeColor.withOpacity(0.1) : const Color(0xFFFEF0E6),
          borderRadius: BorderRadius.circular(8)),
      child: Icon(icon, color: orangeColor, size: 18),
    );
  }

  Widget _buildDetailCard(String title, String value, IconData icon,
      Color cardColor, Color textColor, bool isDark, Color orangeColor) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
              color: isDark
                  ? Colors.white.withOpacity(0.05)
                  : Colors.grey.shade200)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: orangeColor, size: 14),
              const SizedBox(width: 6),
              Text(title,
                  style: TextStyle(
                      color: Colors.grey.shade500,
                      fontSize: 10,
                      fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 8),
          Text(value,
              style: TextStyle(
                  color: textColor, fontSize: 16, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildActivityTile(
      String title,
      String subtitle,
      String date,
      IconData icon,
      Color cardColor,
      Color textColor,
      bool isDark,
      Color orangeColor) {
    return ListTile(
      leading: _buildIconBox(icon, isDark, orangeColor),
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title,
              style: TextStyle(
                  color: textColor, fontWeight: FontWeight.bold, fontSize: 13)),
          Text(date,
              style: TextStyle(
                  color: Colors.grey.shade500,
                  fontSize: 9,
                  fontWeight: FontWeight.bold)),
        ],
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 4.0),
        child: Text(subtitle,
            style: TextStyle(color: Colors.grey.shade500, fontSize: 11)),
      ),
    );
  }
}
