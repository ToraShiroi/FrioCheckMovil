import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../shared/presentation/widgets/visual_log_picker.dart';

class MaintenanceReportScreen extends StatefulWidget {
  final String assetId;
  const MaintenanceReportScreen({super.key, required this.assetId});

  @override
  State<MaintenanceReportScreen> createState() => _MaintenanceReportScreenState();
}

class _MaintenanceReportScreenState extends State<MaintenanceReportScreen> {
  final Map<String, bool> _tasks = {
    'Limpieza de Condensador': false,
    'Limpieza de Evaporador': false,
    'Verificación de Sellos de Puerta': false,
    'Control de Temperatura': false,
    'Verificación de Ciclo de Deshielo': false,
    'Limpieza de Drenaje': false,
  };

  final TextEditingController _notesController = TextEditingController();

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
        title: const Text('Reporte de Mantención', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: primaryCyan),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('ID EQUIPO: ${widget.assetId}', 
                 style: TextStyle(color: primaryCyan, fontWeight: FontWeight.bold, fontSize: 12)),
            const SizedBox(height: 24),
            
            Text('TAREAS REALIZADAS', 
                 style: TextStyle(color: textColor.withOpacity(0.5), fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
            const SizedBox(height: 16),
            
            Container(
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade200),
              ),
              child: Column(
                children: _tasks.keys.map((task) {
                  return CheckboxListTile(
                    title: Text(task, style: TextStyle(color: textColor, fontSize: 14)),
                    value: _tasks[task],
                    activeColor: primaryCyan,
                    checkColor: Colors.black,
                    onChanged: (val) => setState(() => _tasks[task] = val ?? false),
                  );
                }).toList(),
              ),
            ),
            
            const SizedBox(height: 32),
            
            VisualLogPicker(
              assetId: widget.assetId,
              onImagesChanged: (images) {
                // Aquí se podrían persistir las imágenes en un provider o base de datos local
              },
            ),

            const SizedBox(height: 32),
            
            Text('OBSERVACIONES GENERALES', 
                 style: TextStyle(color: textColor.withOpacity(0.5), fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
            const SizedBox(height: 16),
            
            TextField(
              controller: _notesController,
              maxLines: 4,
              style: TextStyle(color: textColor),
              decoration: InputDecoration(
                hintText: 'Describe cualquier hallazgo relevante...',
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
            ),
            
            const SizedBox(height: 40),
            
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Reporte de mantenimiento guardado'), backgroundColor: Colors.green)
                  );
                  context.pop();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryCyan,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: const Text('GUARDAR Y CONTINUAR', 
                           style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
