import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:FrioCheck/features/shared/presentation/widgets/app_user_avatar.dart';

class AssetHistoryScreen extends StatelessWidget {
  final String assetId;

  const AssetHistoryScreen({super.key, required this.assetId});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    final backgroundColor = isDark ? const Color(0xFF09101C) : const Color(0xFFF8F9FA);
    final primaryCyan = isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8);
    final primaryText = isDark ? Colors.white : const Color(0xFF1E232C);
    final secondaryText = isDark ? Colors.grey.shade400 : Colors.grey.shade600;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: Text('Hoja de Vida', style: TextStyle(color: primaryText, fontSize: 18, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Builder(
          builder: (context) => IconButton(
            icon: Icon(Icons.arrow_back_ios_new, color: primaryCyan),
            onPressed: () => context.pop(),
          ),
        ),
        centerTitle: true,
        actions: [
          AppUserAvatar(),
          const SizedBox(width: 16),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Cabecera ID
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: primaryCyan.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                    child: Text(assetId, style: TextStyle(color: primaryCyan, fontWeight: FontWeight.bold, fontSize: 12)),
                  ),
                  const SizedBox(width: 12),
                  Text('Historial de Intervenciones', style: TextStyle(color: secondaryText, fontSize: 13, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
            const SizedBox(height: 16),
            
            // TIMELINE 
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 40),
                children: [
                  _buildTimelineNode(
                    isDark: isDark,
                    isFirst: true,
                    isLast: false,
                    date: '05 Abr, 2026',
                    title: 'Reparación de Compresor',
                    tech: 'Téc. Juan Pérez',
                    notes: 'Se acudió por llamado de emergencia (Motor fundido). Se reemplazó el compresor principal y se realizó carga de fluido refrigerante.',
                    isRepair: true,
                  ),
                  _buildTimelineNode(
                    isDark: isDark,
                    isFirst: false,
                    isLast: false,
                    date: '10 Feb, 2026',
                    title: 'Mantención Preventiva',
                    tech: 'Téc. Carlos Medina',
                    notes: 'Limpieza profunda de condensador, verificación técnica de voltajes y cambio preventivo de filtro deshidratador.',
                    isRepair: false,
                  ),
                  _buildTimelineNode(
                    isDark: isDark,
                    isFirst: false,
                    isLast: true,
                    date: '15 Nov, 2025',
                    title: 'Instalación y Puesta en Marcha',
                    tech: 'Dep. Logística',
                    notes: 'Instalación inicial del equipo en el local. Configuración de termostato a -18°C. Operativo.',
                    isRepair: false,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimelineNode({
    required bool isDark,
    required bool isFirst,
    required bool isLast,
    required String date,
    required String title,
    required String tech,
    required String notes,
    required bool isRepair,
  }) {
    final statusColor = isRepair ? (isDark ? Colors.amber.shade400 : Colors.amber.shade700) : const Color(0xFF10B981); // Ámbar (Reparación) o Verde (Prevención)
    final cardColor = isDark ? const Color(0xFF131B2A) : Colors.white;
    final primaryText = isDark ? Colors.white : const Color(0xFF1E232C);
    final secondaryText = isDark ? Colors.grey.shade400 : Colors.grey.shade600;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Conector Visual (Línea de Vida)
          SizedBox(
            width: 30,
            child: Column(
              children: [
                Container(
                  width: 2, 
                  height: isFirst ? 30 : 0, 
                  color: isFirst ? Colors.transparent : (isDark ? Colors.white12 : Colors.grey.shade300)
                ),
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Container(
                    width: 12, height: 12,
                    decoration: BoxDecoration(color: statusColor, shape: BoxShape.circle),
                  ),
                ),
                Expanded(
                  child: Container(
                    width: 2, 
                    color: isLast ? Colors.transparent : (isDark ? Colors.white12 : Colors.grey.shade300)
                  )
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          // Contenido de la Tarjeta
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(bottom: 24),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(16),
                border: isDark ? Border.all(color: Colors.white.withOpacity(0.05)) : Border.all(color: Colors.grey.shade200),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(color: statusColor.withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
                        child: Text(date, style: TextStyle(color: statusColor, fontSize: 10, fontWeight: FontWeight.bold)),
                      ),
                      Row(
                        children: [
                          Icon(Icons.person_outline, size: 12, color: secondaryText),
                          const SizedBox(width: 4),
                          Text(tech, style: TextStyle(color: secondaryText, fontSize: 10, fontWeight: FontWeight.bold)),
                        ],
                      )
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(title, style: TextStyle(color: primaryText, fontSize: 15, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(notes, style: TextStyle(color: secondaryText, fontSize: 12, height: 1.4)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
