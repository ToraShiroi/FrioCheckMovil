import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../shared/presentation/widgets/app_user_avatar.dart';

class CarrierClientProfileScreen extends StatelessWidget {
  final String clientId;
  
  const CarrierClientProfileScreen({super.key, required this.clientId});

  // MOCK DATA MAPPING (Debería venir de un repositorio)
  Map<String, dynamic> _getClientData(String id) {
    final clients = {
      'C-7721': {
        'name': 'Market La Esquina',
        'address': 'Av. Pajaritos 1020, Maipú, Santiago',
        'phone': '+56 9 1234 5678',
        'lat': -33.5100,
        'lng': -70.7500,
        'task': 'Entrega: 1 Freezer + 5 Cajas',
      },
      'R-4410': {
        'name': 'Botillería Oasis',
        'address': 'San Pablo 4400, Quinta Normal, Santiago',
        'phone': '+56 9 8765 4321',
        'lat': -33.4350,
        'lng': -70.6900,
        'task': 'Retiro: 2 Máquinas (Mermas)',
      },
      // ... otros clientes
    };
    return clients[id] ?? {
      'name': 'Cliente Desconocido',
      'address': 'Dirección no disponible',
      'phone': 'N/A',
      'lat': -33.4372,
      'lng': -70.6506,
      'task': 'Carga General',
    };
  }

  Future<void> _openMaps(double lat, double lng) async {
    final Uri googleMapsUrl = Uri.parse("google.navigation:q=$lat,$lng&mode=d");
    if (await canLaunchUrl(googleMapsUrl)) {
      await launchUrl(googleMapsUrl);
    } else {
      final Uri webpageUrl = Uri.parse("https://www.google.com/maps/search/?api=1&query=$lat,$lng");
      await launchUrl(webpageUrl, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _makeCall(String phone) async {
    // Limpiamos el número de espacios o caracteres no numéricos para que tel: funcione bien
    final cleanPhone = phone.replaceAll(RegExp(r'\s+'), '').replaceAll('(', '').replaceAll(')', '');
    final Uri telUri = Uri.parse("tel:$cleanPhone");
    if (await canLaunchUrl(telUri)) {
      await launchUrl(telUri);
    }
  }

  @override
  Widget build(BuildContext context) {
    final client = _getClientData(clientId);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final backgroundColor = isDark ? const Color(0xFF09101C) : const Color(0xFFF8F9FA);
    final cardColor = isDark ? const Color(0xFF131B2A) : Colors.white;
    final primaryText = isDark ? Colors.white : const Color(0xFF1E232C);
    final secondaryText = isDark ? Colors.grey.shade400 : Colors.grey.shade600;
    final primaryColor = isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: primaryColor),
          onPressed: () => context.pop(),
        ),
        title: Text('Perfil del Cliente', 
                    style: TextStyle(color: primaryText, fontSize: 18, fontWeight: FontWeight.bold)),
        actions: [
          const AppUserAvatar(),
          const SizedBox(width: 16),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            // 1. AVATAR Y NOMBRE
            const SizedBox(height: 20),
            Center(
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: primaryColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                  border: Border.all(color: primaryColor, width: 2),
                ),
                child: Icon(Icons.storefront, color: primaryColor, size: 50),
              ),
            ),
            const SizedBox(height: 24),
            Text(client['name'], 
                 style: TextStyle(color: primaryText, fontSize: 24, fontWeight: FontWeight.bold),
                 textAlign: TextAlign.center),
            Text('ID: $clientId', style: TextStyle(color: secondaryText, fontSize: 14)),
            
            const SizedBox(height: 32),

            // 2. DETALLE DE TAREA
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: primaryColor.withOpacity(0.05),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: primaryColor.withOpacity(0.2)),
              ),
              child: Row(
                children: [
                  Icon(Icons.inventory_2_outlined, color: primaryColor),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('LABOR PENDIENTE', style: TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.bold)),
                        Text(client['task'], style: TextStyle(color: primaryText, fontSize: 13, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // 3. DATOS DE CONTACTO (Tarjetas)
            _buildContactCard(
              context: context,
              icon: Icons.location_on_outlined,
              title: 'Dirección de Entrega',
              value: client['address'],
              color: primaryColor,
              cardColor: cardColor,
              primaryText: primaryText,
              onTap: () => _openMaps(client['lat'], client['lng']),
            ),
            const SizedBox(height: 16),
            _buildContactCard(
              context: context,
              icon: Icons.phone_outlined,
              title: 'Teléfono de Contacto',
              value: client['phone'],
              color: primaryColor,
              cardColor: cardColor,
              primaryText: primaryText,
              onTap: () => _makeCall(client['phone']),
              trailing: IconButton(
                icon: Icon(Icons.call, color: primaryColor, size: 22),
                onPressed: () => _makeCall(client['phone']),
              ),
            ),

            const SizedBox(height: 48),

            // 4. BOTÓN PRINCIPAL
            SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton.icon(
                onPressed: () => _openMaps(client['lat'], client['lng']),
                icon: const Icon(Icons.navigation_rounded, color: Colors.black),
                label: const Text('EMPEZAR RECORRIDO', 
                                  style: TextStyle(color: Colors.black, fontSize: 16, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 8,
                  shadowColor: primaryColor.withOpacity(0.5),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactCard({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String value,
    required Color color,
    required Color cardColor,
    required Color primaryText,
    required VoidCallback onTap,
    Widget? trailing,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withOpacity(0.05)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(color: Colors.grey, fontSize: 11)),
                  const SizedBox(height: 4),
                  Text(value, style: TextStyle(color: primaryText, fontSize: 14, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
            if (trailing != null) trailing,
          ],
        ),
      ),
    );
  }
}
