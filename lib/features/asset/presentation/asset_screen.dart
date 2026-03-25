import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/asset_model.dart';
import '../data/asset_repository.dart';

class AssetScreen extends ConsumerWidget {
  final String assetId;
  const AssetScreen({super.key, required this.assetId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final assetAsync = ref.watch(assetDataProvider(assetId));
    final userRole = ref.watch(currentUserRoleProvider);

    return Scaffold(
      appBar: AppBar(title: Text('Detalle de Activo #$assetId')),
      body: assetAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error al cargar activo: $err')),
        data: (asset) => Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildInfoCard(asset),
              const SizedBox(height: 24),
              Text("Acciones Disponibles (${userRole.name.toUpperCase()})", 
                   style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              const SizedBox(height: 16),
              Expanded(child: _buildRoleActions(userRole)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard(Asset asset) {
    return Card(
      elevation: 4,
      child: ListTile(
        leading: const Icon(Icons.ac_unit, color: Colors.blue, size: 40),
        title: Text(asset.model, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text("📍 ${asset.location}\n🟢 Estado: ${asset.status}"),
      ),
    );
  }

  Widget _buildRoleActions(UserRole role) {
    switch (role) {
      case UserRole.vendedor:
        return ListView(children: [
          _actionBtn("Check-in Visita", Icons.login),
          _actionBtn("Crear Pedido", Icons.shopping_cart),
          _actionBtn("Ver Historial Consumo", Icons.history),
        ]);
      case UserRole.tecnico:
        return ListView(children: [
          _actionBtn("Iniciar Reparación", Icons.build),
          _actionBtn("Hoja de Vida Digital", Icons.timeline),
          _actionBtn("Certificar Calidad", Icons.verified_user),
        ]);
      default:
        return const Center(child: Text("Funcionalidades en desarrollo para este rol"));
    }
  }

  Widget _actionBtn(String label, IconData icon) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon, color: const Color(0xFF0D47A1)),
        title: Text(label),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () {}, // CORREGIDO: Usamos onTap en lugar de onPressed
      ),
    );
  }
}