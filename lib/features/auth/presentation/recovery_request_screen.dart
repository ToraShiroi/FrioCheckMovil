import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class RecoveryRequestScreen extends StatefulWidget {
  const RecoveryRequestScreen({super.key});

  @override
  State<RecoveryRequestScreen> createState() => _RecoveryRequestScreenState();
}

class _RecoveryRequestScreenState extends State<RecoveryRequestScreen> {
  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 16),
              // CABECERA: Reportar Problema
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () => context.push('/support'),
                  icon: const Icon(Icons.info_outline, size: 16, color: Color(0xFFFA8B3B)),
                  label: const Text(
                    'REPORTAR UN PROBLEMA',
                    style: TextStyle(
                      color: Color(0xFFFA8B3B), // Naranja en ambos temas para destacar
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      letterSpacing: 1.0,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 40),
              
              // TARJETA CENTRAL
              Container(
                padding: const EdgeInsets.all(24.0),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF131B2A) : Colors.white, // Color de la tarjeta
                  borderRadius: BorderRadius.circular(20),
                  border: isDark ? Border.all(color: Colors.grey.withOpacity(0.1)) : null,
                  boxShadow: isDark ? [] : [
                    BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 20, offset: const Offset(0, 10)),
                  ],
                ),
                child: Column(
                  children: [
                    // ÍCONO NARANJA
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFA8B3B), Color(0xFFE85D04)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(color: const Color(0xFFE85D04).withOpacity(0.4), blurRadius: 15, offset: const Offset(0, 5)),
                        ],
                      ),
                      child: const Icon(Icons.check, color: Colors.white, size: 40),
                    ),
                    const SizedBox(height: 24),
                    
                    Text('Recuperar\ncontraseña',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: colorScheme.onSurface, height: 1.2),
                    ),
                    const SizedBox(height: 12),
                    const Text('Ingresa tu RUT para continuar con el\nproceso',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                    const SizedBox(height: 32),
                    
                    // INPUT: RUT
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text('RUT', 
                        style: TextStyle(fontWeight: FontWeight.bold, color: isDark ? colorScheme.primary : const Color(0xFF2B323A), fontSize: 12, letterSpacing: 1.0)
                      ),
                    ),
                    const SizedBox(height: 8),
                    const TextField(
                      style: TextStyle(color: Colors.black87),
                      decoration: InputDecoration(hintText: '12.345.678-9'),
                    ),
                    const SizedBox(height: 24),
                    
                    // BOTÓN CONTINUAR
                    Container(
                      width: double.infinity,
                      height: 56,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        gradient: const LinearGradient(colors: [Color(0xFFFA8B3B), Color(0xFFE85D04)], begin: Alignment.topCenter, end: Alignment.bottomCenter),
                      ),
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent, shadowColor: Colors.transparent,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        // Simulamos que el servidor procesa y avanza a la pantalla de éxito
                        onPressed: () => context.push('/recovery-success'),
                        child: const Text('CONTINUAR', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 1.0)),
                      ),
                    ),
                    const SizedBox(height: 24),
                    
                    // VOLVER AL INICIO
                    TextButton.icon(
                      onPressed: () => context.pop(), // Regresa a la pantalla anterior
                      icon: Icon(Icons.arrow_back, size: 16, color: isDark ? colorScheme.primary : const Color(0xFFE85D04)),
                      label: Text('Volver al inicio de sesión', style: TextStyle(color: isDark ? colorScheme.primary : const Color(0xFFE85D04))),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),
              
              // FOOTER
              const Divider(),
              const SizedBox(height: 16),
              const Center(child: Text('© 2026 Sistema de Recuperación de Cuentas', style: TextStyle(color: Colors.grey, fontSize: 12))),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}