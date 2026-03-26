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

  // Datos simulados del cliente
  final Map<String, dynamic> _clientInfo = {
    'name': 'Mini Market Los Pinos',
    'address': 'Av. Las Industrias 1420, San Miguel',
    'phone': '+56 9 8765 4321',
    'contact_person': 'Don Ricardo',
    'last_preventive': '15 Ene 2024', 
  };

  // LISTA DINÁMICA DE MÁQUINAS
  final List<Map<String, dynamic>> _machines = [
    {'id': 'MQ-001', 'name': 'Congeladora Master', 'status': 'Pendiente', 'sn': '88219'},
    {'id': 'MQ-002', 'name': 'Vitrina Bebidas', 'status': 'Pendiente', 'sn': '99102'},
  ];

  // --- LÓGICA DE NAVEGACIÓN ENCADENADA ---
  void _navigateToMachineService(int index) async {
    final machine = _machines[index];
    
    // 1. PASO: Escaneo NFC para VALIDAR ENTRADA al equipo
    final bool? accessGranted = await context.push<bool>('/nfc-scan', extra: {
      'role': 'TECHNICIAN',
      'expectedNfcId': machine['sn'], 
      'isEndingVisit': false,
    });

    // 2. PASO: Si el NFC fue exitoso (retornó true), entramos a la Hoja de Vida
    if (accessGranted == true && mounted) {
      final bool? serviceCompleted = await context.push<bool>(
        '/machine-service/${machine['id']}/${machine['sn']}'
      );

      // 3. PASO: Si el técnico terminó el reporte y escaneó el NFC de CIERRE
      if (serviceCompleted == true && mounted) {
        setState(() {
          _machines[index]['status'] = 'Revisada';
        });
        _showSnackBar('Equipo ${machine['id']} finalizado con éxito', Colors.green);
      }
    } else if (accessGranted == false) {
      _showSnackBar('Error: El Tag no coincide con el equipo seleccionado.', Colors.redAccent);
    }
  }

  void _showSnackBar(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showExitWarning() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Theme.of(context).brightness == Brightness.dark ? const Color(0xFF131B2A) : Colors.white,
        title: const Text('Visita en curso'),
        content: const Text('Debes finalizar la visita técnica antes de salir para registrar los cambios.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Entendido')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cyanColor = isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8);
    final cardColor = isDark ? const Color(0xFF131B2A) : Colors.white;
    final secondaryText = isDark ? Colors.grey.shade400 : Colors.grey.shade600;

    // --- MODO PRUEBA: Botón habilitado aunque falten máquinas ---
    bool allMachinesDone = _machines.every((m) => m['status'] == 'Revisada');
    bool bypassValidation = true; // CAMBIAR A 'FALSE' PARA ACTIVAR RESTRICCIÓN REAL

    return PopScope(
      canPop: !_isVisitActive,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _showExitWarning();
      },
      child: Scaffold(
        backgroundColor: isDark ? const Color(0xFF09101C) : const Color(0xFFF8F9FA),
        appBar: AppBar(
          title: const Text('Orden de Servicio', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          automaticallyImplyLeading: false,
          centerTitle: true,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildExpandedClientCard(isDark, cardColor, cyanColor, secondaryText),
              const SizedBox(height: 24),

              Row(
                children: [
                  Expanded(
                    child: _actionButton(
                      label: 'INCIDENTE',
                      icon: Icons.report_problem_outlined,
                      color: Colors.redAccent,
                      onTap: () => context.push('/report-incident'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _actionButton(
                      label: 'FINALIZAR',
                      icon: Icons.check_circle_outline,
                      // Habilitado visualmente si bypassValidation es true
                      color: (allMachinesDone || bypassValidation) ? cyanColor : Colors.grey,
                      onTap: (allMachinesDone || bypassValidation) ? _handleFinalize : () {
                         _showSnackBar('Aún quedan equipos pendientes', Colors.orange);
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 32),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('EQUIPOS EN LOCAL', 
                    style: TextStyle(color: secondaryText, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                  Text('${_machines.where((m) => m['status'] == 'Revisada').length}/${_machines.length} Listos', 
                    style: TextStyle(color: cyanColor, fontSize: 11, fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 16),
              
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _machines.length,
                itemBuilder: (context, index) {
                  return _buildMachineCard(index, cardColor, isDark, cyanColor, secondaryText);
                },
              ),
              
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildExpandedClientCard(bool isDark, Color cardColor, Color cyanColor, Color secondaryText) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: cyanColor.withOpacity(0.1),
                child: Icon(Icons.storefront, color: cyanColor, size: 30),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_clientInfo['name'], style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    Text('ID: ${widget.clientId}', style: TextStyle(color: cyanColor, fontWeight: FontWeight.bold, fontSize: 12)),
                  ],
                ),
              ),
            ],
          ),
          const Padding(padding: EdgeInsets.symmetric(vertical: 15), child: Divider()),
          _clientDetailRow(Icons.location_on_outlined, 'Dirección', _clientInfo['address'], secondaryText),
          const SizedBox(height: 12),
          _clientDetailRow(Icons.history, 'Última Mantención', _clientInfo['last_preventive'], secondaryText, isHighlight: true, highlightColor: cyanColor),
        ],
      ),
    );
  }

  Widget _clientDetailRow(IconData icon, String label, String value, Color secondaryText, {bool isHighlight = false, Color? highlightColor}) {
    return Row(
      children: [
        Icon(icon, size: 16, color: isHighlight ? highlightColor : Colors.grey),
        const SizedBox(width: 8),
        Text('$label: ', style: const TextStyle(fontSize: 12, color: Colors.grey)),
        Expanded(
          child: Text(value, style: TextStyle(fontSize: 12, fontWeight: isHighlight ? FontWeight.bold : FontWeight.w500, color: isHighlight ? highlightColor : null)),
        ),
      ],
    );
  }

  Widget _actionButton({required String label, required IconData icon, required Color color, required VoidCallback onTap}) {
    return ElevatedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 18, color: Colors.white),
      label: Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        padding: const EdgeInsets.symmetric(vertical: 15),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 0,
      ),
    );
  }

  Widget _buildMachineCard(int index, Color cardColor, bool isDark, Color cyanColor, Color secondaryText) {
    final m = _machines[index];
    bool isDone = m['status'] == 'Revisada';
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDone ? Colors.green.withOpacity(0.3) : Colors.transparent),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: (isDone ? Colors.green : Colors.grey).withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
            child: Icon(Icons.kitchen_outlined, color: isDone ? Colors.green : Colors.grey),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(m['name'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                Text('S/N: ${m['sn']}', style: TextStyle(fontSize: 12, color: secondaryText)),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () => _navigateToMachineService(index),
            style: ElevatedButton.styleFrom(
              backgroundColor: isDone ? Colors.green.withOpacity(0.1) : cyanColor,
              foregroundColor: isDone ? Colors.green : Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: Text(isDone ? 'COMPLETO' : 'ESCANEAR', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
          )
        ],
      ),
    );
  }

  void _handleFinalize() async {
    // 1. Pedir firma digital
    final bool? isSigned = await context.push<bool>('/digital-signature', extra: {
      'title': 'Firma de Conformidad Técnica',
      'documentId': 'Reporte de Servicio #${widget.clientId}'
    });

    // 2. Si se firmó (o quieres saltar este paso en prueba, quita el if)
    if (isSigned == true && mounted) {
      setState(() => _isVisitActive = false); // Importante: Desactiva el bloqueo de retroceso

      // 3. Navegar al escaneo final de salida
      context.push('/nfc-scan', extra: {
        'isEndingVisit': true,
        'expectedNfcId': widget.clientId,
        'role': 'TECHNICIAN',
      });
    }
  }
}