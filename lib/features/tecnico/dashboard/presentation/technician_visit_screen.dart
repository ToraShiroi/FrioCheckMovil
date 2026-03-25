import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class TechnicianVisitScreen extends StatefulWidget {
  final String clientId;
  const TechnicianVisitScreen({super.key, required this.clientId});

  @override
  State<TechnicianVisitScreen> createState() => _TechnicianVisitScreenState();
}

class _TechnicianVisitScreenState extends State<TechnicianVisitScreen> {
  bool _isVisitActive = true;

  // Lista de máquinas en este local
  final List<Map<String, dynamic>> _machines = [
    {'id': 'MQ-001', 'name': 'Congeladora Master', 'status': 'Pendiente', 'sn': '88219'},
    {'id': 'MQ-002', 'name': 'Vitrina Bebidas', 'status': 'Revisada', 'sn': '99102'},
  ];

  // Bloqueo de salida (Igual que el vendedor)
  void _showExitWarning() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Theme.of(context).brightness == Brightness.dark ? const Color(0xFF131B2A) : Colors.white,
        title: const Text('Visita en curso'),
        content: const Text('Debes finalizar la visita técnica antes de salir.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Ok')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cyanColor = isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8);
    final cardColor = isDark ? const Color(0xFF131B2A) : Colors.white;

    return PopScope(
      canPop: !_isVisitActive,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _showExitWarning();
      },
      child: Scaffold(
        backgroundColor: isDark ? const Color(0xFF09101C) : const Color(0xFFF8F9FA),
        appBar: AppBar(
          title: const Text('Perfil del Cliente (Técnico)', style: TextStyle(fontSize: 16)),
          automaticallyImplyLeading: false,
          centerTitle: true,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              // Info del Cliente Breve
              _buildClientHeader(isDark, cyanColor),
              const SizedBox(height: 24),

              // Botones de Acción
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => context.push('/report-incident'),
                      icon: const Icon(Icons.report_problem_outlined, size: 18),
                      label: const Text('Incidente'),
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        // Aquí el técnico firma y luego hace el Check-out
                        _handleFinalize();
                      },
                      icon: const Icon(Icons.check_circle_outline, size: 18),
                      label: const Text('Finalizar'),
                      style: ElevatedButton.styleFrom(backgroundColor: cyanColor),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),

              // Listado de Máquinas a Escanear
              Align(
                alignment: Alignment.centerLeft,
                child: Text('MÁQUINAS EN LOCAL', style: TextStyle(color: cyanColor, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
              ),
              const SizedBox(height: 16),
              ..._machines.map((m) => _buildMachineCard(m, cardColor, isDark, cyanColor)),
            ],
          ),
        ),
      ),
    );
  }

  // --- WIDGETS DE APOYO ---
  Widget _buildClientHeader(bool isDark, Color cyanColor) {
    return Column(
      children: [
        CircleAvatar(radius: 40, backgroundColor: cyanColor.withOpacity(0.1), child: Icon(Icons.storefront, color: cyanColor, size: 40)),
        const SizedBox(height: 12),
        const Text('Mini Market Los Pinos', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        Text('ID Cliente: #88291', style: TextStyle(color: cyanColor, fontWeight: FontWeight.bold, fontSize: 12)),
      ],
    );
  }

  Widget _buildMachineCard(Map<String, dynamic> m, Color cardColor, bool isDark, Color cyanColor) {
    bool isDone = m['status'] == 'Revisada';
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isDone ? Colors.green.withOpacity(0.5) : Colors.transparent),
      ),
      child: Row(
        children: [
          Icon(Icons.kitchen, color: isDone ? Colors.green : Colors.grey),
          const SizedBox(width: 16),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(m['name'], style: const TextStyle(fontWeight: FontWeight.bold)),
                Text('S/N: ${m['sn']}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () {
              // TODO: Escanear la máquina individual y abrir ventana de reparación
            },
            style: ElevatedButton.styleFrom(backgroundColor: isDone ? Colors.green : cyanColor, padding: const EdgeInsets.symmetric(horizontal: 8)),
            child: Text(isDone ? 'REVISADA' : 'ESCANEAR'),
          )
        ],
      ),
    );
  }

  void _handleFinalize() async {
    // 1. Pedir firma del cliente
    final bool? isSigned = await context.push<bool>('/digital-signature', extra: {
      'title': 'Firma de Conformidad Técnica',
      'documentId': 'Reporte de Servicio'
    });

    if (isSigned == true && mounted) {
      // 2. Desactivar el bloqueo de salida del PopScope
      setState(() => _isVisitActive = false);

      // 3. Hacer Check-out obligatorio
      // IMPORTANTE: Aquí le recordamos a la pantalla NFC que somos TÉCNICOS
      context.push('/nfc-scan', extra: {
        'isEndingVisit': true,           // Indica que es salida (Check-out)
        'expectedNfcId': widget.clientId, // El ID del local que debe coincidir
        'role': 'technician',            // <--- VITAL para que te mande a tu dashboard
      });
    }
  }
}