import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class CarrierDashboardScreen extends StatelessWidget {
  const CarrierDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Panel de Transportista', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.local_shipping, // Un camioncito para el transportista
                size: 100,
                color: isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8),
              ),
              const SizedBox(height: 24),
              const Text(
                '¡Bienvenido, Transportista!',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              const Text(
                'Esta pantalla está en construcción. Pronto podrás gestionar tus despachos y rutas desde aquí.',
                style: TextStyle(fontSize: 16, color: Colors.grey),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 48),
              
              // Botón de cerrar sesión para no quedarse atrapado
              SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton.icon(
                  onPressed: () => context.go('/login'), // Volvemos al login
                  icon: const Icon(Icons.logout, color: Colors.redAccent),
                  label: const Text('Cerrar Sesión', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
                  style: OutlinedButton.styleFrom(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}