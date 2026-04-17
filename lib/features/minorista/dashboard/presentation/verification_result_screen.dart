import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class VerificationResultScreen extends StatelessWidget {
  final String? qrData;
  const VerificationResultScreen({super.key, this.qrData});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cyanColor = isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8);

    // Lógica sencilla de parseo
    bool isValid = false;
    String name = 'Desconocido';
    String rut = 'N/A';
    String role = 'Personal Externo';

    if (qrData != null && qrData!.startsWith('FRIOCHECK|CREDENCIAL|')) {
      final parts = qrData!.split('|');
      if (parts.length >= 5) {
        isValid = true;
        name = parts[2];
        rut = parts[3];
        role = parts[4];
      }
    }

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF09101C) : const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text('Resultado de Verificación', 
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.close, color: isDark ? Colors.white : Colors.black),
          onPressed: () => context.pop(),
        ),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Icono de Estado
              _buildStatusIcon(isValid, cyanColor),
              const SizedBox(height: 32),
              
              // Título de Estado
              Text(
                isValid ? 'CREDENCIAL VERIFICADA' : 'CREDENCIAL NO VÁLIDA',
                style: TextStyle(
                  fontSize: 22, 
                  fontWeight: FontWeight.w900,
                  color: isValid ? Colors.green : Colors.red,
                  letterSpacing: 1.0,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                isValid 
                  ? 'Esta persona está autorizada por FrioCheck.'
                  : 'El código escaneado no pertenece al sistema.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.grey, fontSize: 13),
              ),

              const SizedBox(height: 48),

              // Datos del Funcionario
              if (isValid) 
                _buildInfoCard(isDark, cyanColor, name, rut, role),

              const SizedBox(height: 56),

              // Botón Volver
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: () => context.pop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isValid ? Colors.green : Colors.grey.shade800,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('LISTO', 
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusIcon(bool isValid, Color cyanColor) {
    return Container(
      width: 120, height: 120,
      decoration: BoxDecoration(
        color: isValid 
          ? Colors.green.withOpacity(0.1) 
          : Colors.red.withOpacity(0.1),
        shape: BoxShape.circle,
        border: Border.all(
          color: isValid ? Colors.green : Colors.red,
          width: 4,
        ),
      ),
      child: Icon(
        isValid ? Icons.check_rounded : Icons.priority_high_rounded,
        size: 70,
        color: isValid ? Colors.green : Colors.red,
      ),
    );
  }

  Widget _buildInfoCard(bool isDark, Color cyanColor, String name, String rut, String role) {
    final cardColor = isDark ? const Color(0xFF131B2A) : Colors.white;
    
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: cyanColor.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10, offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        children: [
          Text(name.toUpperCase(),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
          const SizedBox(height: 4),
          Text(role,
              style: TextStyle(color: cyanColor, fontWeight: FontWeight.bold, fontSize: 11, letterSpacing: 1.5)),
          const Divider(height: 32),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('IDENTIFICACIÓN', style: TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.bold)),
              Text(rut, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
            ],
          ),
          const SizedBox(height: 8),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('EMPRESA', style: TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.bold)),
              Text('FRIOCHECK CHILE', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ],
          ),
        ],
      ),
    );
  }
}
