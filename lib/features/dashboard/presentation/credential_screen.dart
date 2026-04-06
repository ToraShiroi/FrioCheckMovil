import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../auth/providers/auth_provider.dart';
import '../../shared/presentation/app_drawer.dart';
import '../../shared/presentation/seller_bottom_nav.dart';

String _formatRut(String? rut) {
  if (rut == null || rut.isEmpty) return 'N/A';
  final cleanRut = rut.replaceAll('.', '').replaceAll('-', '');
  if (cleanRut.length < 2) return rut;
  final body = cleanRut.substring(0, cleanRut.length - 1);
  final dv = cleanRut.substring(cleanRut.length - 1);
  final formatted = body.replaceAllMapped(
    RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
    (m) => '${m[1]}.',
  );
  return '$formatted-$dv';
}

class CredentialScreen extends ConsumerWidget {
  const CredentialScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final userName = ref.watch(userNameProvider) ?? 'Vendedor';
    final userProfile = ref.watch(userProfileProvider);
    final activeRole = ref.watch(activeRoleProvider) ?? 'VENDEDOR';

    String roleLabel = 'VENDEDOR';
    if (activeRole.toUpperCase().contains('VENDEDOR') ||
        activeRole.toUpperCase() == 'VENDOR') {
      roleLabel = 'VENDEDOR AUTORIZADO';
    } else if (activeRole.toUpperCase().contains('TECNICO') ||
        activeRole.toUpperCase() == 'TECHNICIAN') {
      roleLabel = 'TÉCNICO AUTORIZADO';
    } else if (activeRole.toUpperCase().contains('TRANSPORTISTA') ||
        activeRole.toUpperCase() == 'DRIVER') {
      roleLabel = 'TRANSPORTISTA AUTORIZADO';
    } else if (activeRole.toUpperCase().contains('MINORISTA') ||
        activeRole.toUpperCase() == 'RETAILER') {
      roleLabel = 'MINORISTA AUTORIZADO';
    }

    final userRut = userProfile?['rut'] ??
        userProfile?['identifier'] ??
        userProfile?['email'] ??
        'N/A';
    final backgroundColor =
        isDark ? const Color(0xFF09101C) : const Color(0xFFF8F9FA);
    final cardColor = isDark ? const Color(0xFF131B2A) : Colors.white;
    final primaryText = isDark ? Colors.white : const Color(0xFF1E232C);
    final secondaryText = isDark ? Colors.grey.shade400 : Colors.grey.shade600;
    final cyanColor =
        isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8);
    return Scaffold(
      backgroundColor: backgroundColor,
      drawer: const AppDrawer(currentRoute: '/seller-credential'),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        leading: Builder(
          builder: (context) => IconButton(
            icon: Icon(Icons.menu_rounded, color: cyanColor),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        title: Text('Credencial',
            style: TextStyle(
                color: primaryText, fontSize: 18, fontWeight: FontWeight.bold)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Center(
            child: Container(
              width: 320,
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: cyanColor.withOpacity(0.3), width: 2),
                boxShadow: isDark
                    ? [
                        BoxShadow(
                            color: cyanColor.withOpacity(0.1),
                            blurRadius: 30,
                            offset: const Offset(0, 10))
                      ]
                    : [
                        BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 20,
                            offset: const Offset(0, 10))
                      ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    decoration: BoxDecoration(
                      color: cyanColor.withOpacity(0.1),
                      borderRadius:
                          const BorderRadius.vertical(top: Radius.circular(22)),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.ac_unit, color: cyanColor, size: 24),
                            const SizedBox(width: 8),
                            Text(
                              'FRIOCHECK',
                              style: TextStyle(
                                  color: cyanColor,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 2.0),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text('VENDEDOR AUTORIZADO',
                            style: TextStyle(
                                color: cyanColor,
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.5)),
                      ],
                    ),
                  ),
                  Transform.translate(
                    offset: const Offset(0, -20),
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: cardColor,
                        shape: BoxShape.circle,
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: cyanColor, width: 2),
                        ),
                        child: CircleAvatar(
                          radius: 55,
                          backgroundColor: isDark
                              ? const Color(0xFF1E2A38)
                              : Colors.grey.shade200,
                          child: const Icon(Icons.person,
                              size: 60, color: Colors.grey),
                        ),
                      ),
                    ),
                  ),
                  Text(userName,
                      style: TextStyle(
                          color: primaryText,
                          fontSize: 24,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(roleLabel,
                      style: TextStyle(
                          color: secondaryText,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.5)),
                  const SizedBox(height: 16),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: isDark
                          ? Colors.white.withOpacity(0.05)
                          : Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.badge_outlined,
                            color: secondaryText, size: 16),
                        const SizedBox(width: 8),
                        Text('RUT: ${_formatRut(userRut)}',
                            style: TextStyle(
                                color: primaryText,
                                fontSize: 14,
                                fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: QrImageView(
                      data: 'FRIOCHECK|CREDENCIAL|$userName|VENDEDOR',
                      version: QrVersions.auto,
                      size: 120,
                      backgroundColor: Colors.white,
                      eyeStyle: QrEyeStyle(
                        eyeShape: QrEyeShape.square,
                        color: Colors.black87,
                      ),
                      dataModuleStyle: QrDataModuleStyle(
                        dataModuleShape: QrDataModuleShape.square,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text('Escanear para verificar identidad',
                      style: TextStyle(color: secondaryText, fontSize: 11)),
                  const SizedBox(height: 32),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: isDark
                          ? Colors.white.withOpacity(0.02)
                          : Colors.grey.shade50,
                      borderRadius: const BorderRadius.vertical(
                          bottom: Radius.circular(22)),
                    ),
                    child: Center(
                      child: Text('CREDENCIAL VÁLIDA • VENCE: DIC 2026',
                          style: TextStyle(
                              color: secondaryText,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.0)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: const SellerBottomNav(
        currentScreen: 'credential',
      ),
    );
  }
}
