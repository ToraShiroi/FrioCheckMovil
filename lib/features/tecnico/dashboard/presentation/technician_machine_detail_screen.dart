import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../asset/data/asset_repository.dart';

class TechnicianMachineDetailScreen extends ConsumerWidget {
  final String machineId;

  const TechnicianMachineDetailScreen({super.key, required this.machineId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final assetAsync = ref.watch(assetDataProvider(machineId));
    
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final backgroundColor = isDark ? const Color(0xFF09101C) : const Color(0xFFF8F9FA);
    final cardColor = isDark ? const Color(0xFF131B2A) : Colors.white;
    final primaryText = isDark ? Colors.white : const Color(0xFF1E232C);
    final secondaryText = isDark ? Colors.grey.shade400 : Colors.grey.shade600;
    final primaryCyan = isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: primaryCyan),
          onPressed: () => context.pop(),
        ),
        title: Text(
          'Detalle Pre-Inspección',
          style: TextStyle(color: primaryText, fontSize: 18, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: assetAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error al cargar datos: $err', style: const TextStyle(color: Colors.red))),
        data: (asset) => SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // CABECERA VISUAL
                      Center(
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                color: primaryCyan.withOpacity(0.1),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(Icons.kitchen_rounded, color: primaryCyan, size: 64),
                            ),
                            const SizedBox(height: 20),
                            Text('MÁQUINA NO VERIFICADA', 
                                 style: TextStyle(color: isDark ? Colors.amber.shade300 : Colors.amber.shade700, fontWeight: FontWeight.bold, fontSize: 11, letterSpacing: 1.5)),
                            const SizedBox(height: 8),
                            Text(asset.model,
                              style: TextStyle(color: primaryText, fontSize: 24, fontWeight: FontWeight.bold),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 40),

                      // ÁREA DE DETALLES TÉCNICOS DECLARADOS EN EL LOCAL
                      Text('DATOS GENERALES DE INVENTARIO', 
                           style: TextStyle(color: secondaryText, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: cardColor,
                          borderRadius: BorderRadius.circular(20),
                          border: isDark ? Border.all(color: Colors.white.withOpacity(0.05)) : Border.all(color: Colors.grey.shade200),
                          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), offset: const Offset(0, 4), blurRadius: 10)],
                        ),
                        child: Column(
                          children: [
                            _buildDataRow('Modelo / Nombre', asset.model, primaryText, secondaryText),
                            const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Divider(height: 1)),
                            _buildDataRow('S/N Identificador', asset.serialNumber, primaryText, secondaryText),
                            const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Divider(height: 1)),
                            _buildDataRow('Ubicación Declarada', asset.location, primaryText, secondaryText),
                            const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Divider(height: 1)),
                            _buildDataRow('Condición Previa', asset.status, primaryText, secondaryText),
                          ],
                        ),
                      ),
                      
                      const SizedBox(height: 32),
                      
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isDark ? Colors.amber.withOpacity(0.1) : Colors.amber.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: isDark ? Colors.amber.withOpacity(0.2) : Colors.amber.withOpacity(0.3)),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.info_outline, color: isDark ? Colors.amber.shade300 : Colors.amber.shade700),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'El acceso a la hoja de vida técnica y herramientas de reparación están bloqueadas hasta validar que se encuentra en la ubicación.',
                                style: TextStyle(color: isDark ? Colors.amber.shade200 : Colors.amber.shade900, fontSize: 12, height: 1.4, fontWeight: FontWeight.w500),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              // BOTÓN DE ACCESO NFC INFERIOR
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: backgroundColor,
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), offset: const Offset(0, -4), blurRadius: 10)],
                ),
                child: SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      context.push('/nfc-scan', extra: {
                        'role': 'technician',
                        'machineId': machineId, 
                        'expectedNfcId': asset.nfcTagId, 
                        'expectedStoreId': asset.storeId, // ANCLA DE SEGURIDAD (Doble capa)
                        'nextRoute': '/asset/$machineId', 
                      });
                    },
                    icon: const Icon(Icons.contactless_rounded, size: 24, color: Colors.white),
                    label: const Text('ESCANEAR ACCESO', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold, letterSpacing: 1.0)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryCyan,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                      elevation: 4,
                      shadowColor: primaryCyan.withOpacity(0.4),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDataRow(String label, String value, Color primaryText, Color secondaryText) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: secondaryText, fontSize: 13)),
        const SizedBox(width: 16),
        Expanded(
          child: Text(value, 
            style: TextStyle(color: primaryText, fontSize: 13, fontWeight: FontWeight.w600),
            textAlign: TextAlign.end,
          ),
        ),
      ],
    );
  }
}
