import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../services/api_service.dart';
import 'package:FrioCheck/features/shared/presentation/widgets/app_user_avatar.dart';
import '../domain/asset_model.dart';
import '../data/asset_repository.dart';
import '../../tecnico/dashboard/presentation/technician_visit_provider.dart';

class AssetScreen extends ConsumerStatefulWidget {
  final String assetId;
  const AssetScreen({super.key, required this.assetId});

  @override
  ConsumerState<AssetScreen> createState() => _AssetScreenState();
}

class _AssetScreenState extends ConsumerState<AssetScreen> {
  // Estado local para feedback visual
  bool _isUpdating = false;

  // Lógica del modal
  void _showStatusSelector(BuildContext context, bool isDark) {
    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? const Color(0xFF1A2232) : Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) {
        return SafeArea(
          child: Wrap(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text('Actualizar Estado en Servidor', style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontSize: 16, fontWeight: FontWeight.bold)),
              ),
              _buildStatusOption(ctx, 'Operativo', Icons.check_circle_outline, Colors.green, 'ACTIVE'),
              _buildStatusOption(ctx, 'En Mantención', Icons.handyman, Colors.blue, 'MAINTENANCE'),
              _buildStatusOption(ctx, 'Requiere Reparación', Icons.build, isDark ? Colors.amber.shade400 : Colors.amber.shade700, 'REPAIR_PENDING'),
              _buildStatusOption(ctx, 'Falla Crítica', Icons.error_outline, Colors.redAccent, 'INACTIVE'),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatusOption(BuildContext ctx, String label, IconData icon, Color color, String apiValue) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(label, style: TextStyle(color: isDark ? Colors.white : Colors.black87)),
      onTap: () async {
        Navigator.of(ctx).pop(); // Cerramos el bottom sheet
        
        setState(() => _isUpdating = true);
        try {
          final success = await ApiService().updateMachineStatus(widget.assetId, apiValue);
          
          if (mounted) {
            if (success) {
              // Forzamos la recarga de datos para que el Panel de Operaciones se actualice solo
              ref.invalidate(assetDataProvider(widget.assetId));
              
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Estado "$label" guardado en el servidor'),
                  backgroundColor: Colors.green,
                  behavior: SnackBarBehavior.floating,
                )
              );
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Error al sincronizar con el servidor'),
                  backgroundColor: Colors.redAccent,
                  behavior: SnackBarBehavior.floating,
                )
              );
            }
          }
        } finally {
          if (mounted) setState(() => _isUpdating = false);
        }
      },
    );
  }

  void _showExitWarning(BuildContext context, Color primaryColor) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF131B2A) : Colors.white,
        title: Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: isDark ? Colors.amber.shade400 : Colors.amber.shade700),
            const SizedBox(width: 8),
            const Text('Acción Requerida'),
          ],
        ),
        content: const Text('No puede salir hasta finalizar el escaneo de salida de la máquina.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Entendido', style: TextStyle(color: primaryColor)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final assetAsync = ref.watch(assetDataProvider(widget.assetId));
    final userRole = ref.watch(currentUserRoleProvider);
    
    // VERIFICAR SI LA MÁQUINA ESTÁ LISTA PARA LIBERAR EL BLOQUEO
    final machines = ref.watch(technicianVisitProvider);
    final isMachineDone = machines.any((m) => m.id == widget.assetId && m.status == MachineStatus.listo);

    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    final backgroundColor = isDark ? const Color(0xFF09101C) : const Color(0xFFF8F9FA);
    final cardColor = isDark ? const Color(0xFF131B2A) : Colors.white;
    final primaryText = isDark ? Colors.white : const Color(0xFF1E232C);
    final secondaryText = isDark ? Colors.grey.shade400 : Colors.grey.shade600;
    
    final primaryColor = userRole == UserRole.tecnico 
        ? (isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8))
        : (isDark ? const Color(0xFF3B82F6) : const Color(0xFF2563EB));

    return PopScope(
      canPop: userRole != UserRole.tecnico || isMachineDone,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _showExitWarning(context, primaryColor);
      },
      child: Stack(
        children: [
          Scaffold(
            backgroundColor: backgroundColor,
            appBar: AppBar(
              title: Text('Panel de Operaciones', style: TextStyle(color: primaryText, fontSize: 18, fontWeight: FontWeight.bold)),
              backgroundColor: Colors.transparent,
              elevation: 0,
              leading: IconButton(
                icon: Icon(Icons.arrow_back_ios_new, color: primaryColor),
                onPressed: () {
                  if (userRole == UserRole.tecnico) {
                    _showExitWarning(context, primaryColor);
                  } else {
                    context.pop();
                  }
                },
              ),
              centerTitle: true,
              actions: [
                AppUserAvatar(),
                const SizedBox(width: 16),
              ],
            ),
        body: assetAsync.when(
          loading: () => Center(child: CircularProgressIndicator(color: primaryColor)),
          error: (err, _) => Center(child: Text('Error al cargar activo: $err', style: const TextStyle(color: Colors.red))),
          data: (asset) => Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildInfoCard(
                  asset: asset, 
                  cardColor: cardColor, 
                  isDark: isDark, 
                  primaryColor: primaryColor, 
                  primaryText: primaryText, 
                  secondaryText: secondaryText,
                  userRole: userRole,
                  context: context
                ),
                const SizedBox(height: 32),
                Text("ACCIONES DE TERRENO", 
                     style: TextStyle(color: secondaryText, fontWeight: FontWeight.bold, fontSize: 11, letterSpacing: 1.5)),
                const SizedBox(height: 16),
                Expanded(child: _buildRoleActions(userRole, primaryColor, cardColor, isDark, primaryText, context, widget.assetId, asset)),
              ],
            ),
          ),
        ),
      ),
      if (_isUpdating)
        Container(
          color: Colors.black.withOpacity(0.4),
          child: const Center(
            child: CircularProgressIndicator(color: Colors.white),
          ),
        ),
    ],
  ),
);
}

  Widget _buildInfoCard({
    required Asset asset, 
    required Color cardColor, 
    required bool isDark, 
    required Color primaryColor, 
    required Color primaryText, 
    required Color secondaryText,
    required UserRole userRole,
    required BuildContext context
  }) {
    // MAPEAMOS EL STATUS DEL BACKEND A ICONOS Y COLORES
    IconData statusIcon = Icons.check_circle_outline;
    Color statusColor = Colors.green;
    
    if (asset.status == 'INACTIVE') {
      statusIcon = Icons.error_outline;
      statusColor = Colors.redAccent;
    } else if (asset.status == 'MAINTENANCE') {
      statusIcon = Icons.handyman;
      statusColor = Colors.blue;
    } else if (asset.status == 'REPAIR_PENDING') {
      statusIcon = Icons.build;
      statusColor = isDark ? Colors.amber.shade400 : Colors.amber.shade700;
    }

    // Traducción visual amigable
    final displayStatus = asset.status == 'ACTIVE' ? 'Operativo' :
                         asset.status == 'INACTIVE' ? 'Inactivo/Falla' :
                         asset.status == 'MAINTENANCE' ? 'En Mantención' :
                         asset.status == 'REPAIR_PENDING' ? 'Req. Reparación' : asset.status;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        border: isDark ? Border.all(color: Colors.white.withOpacity(0.05)) : Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15, offset: const Offset(0, 5))
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: primaryColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.ac_unit, color: primaryColor, size: 36),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(asset.model, style: TextStyle(color: primaryText, fontWeight: FontWeight.bold, fontSize: 18)),
                    const SizedBox(height: 4),
                    Text("ID: ${asset.id}", style: TextStyle(color: primaryColor, fontSize: 12, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Estado Dinámico (Clickeable si es técnico)
              InkWell(
                onTap: userRole == UserRole.tecnico ? () => _showStatusSelector(context, isDark) : null,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: userRole == UserRole.tecnico ? Colors.grey.withOpacity(0.1) : Colors.transparent,
                    borderRadius: BorderRadius.circular(8)
                  ),
                  child: Row(
                    children: [
                      Icon(statusIcon, color: statusColor, size: 16),
                      const SizedBox(width: 6),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text('Estado', style: const TextStyle(fontSize: 10, color: Colors.grey)),
                              if (userRole == UserRole.tecnico)
                                const Icon(Icons.arrow_drop_down, color: Colors.grey, size: 14)
                            ],
                          ),
                          Text(displayStatus, style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: primaryText)),
                        ],
                      )
                    ],
                  ),
                ),
              ),
              // Ubicación Original (Intocable)
              Row(
                children: [
                  Icon(Icons.location_on_outlined, color: isDark ? Colors.amber.shade400 : Colors.amber.shade700, size: 16),
                  const SizedBox(width: 6),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Ubicación', style: TextStyle(fontSize: 10, color: Colors.grey)),
                      Text(asset.location.split(' ').first, style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: primaryText)),
                    ],
                  )
                ],
              )
            ],
          )
        ],
      ),
    );
  }

  Widget _buildRoleActions(UserRole role, Color primaryColor, Color cardColor, bool isDark, Color primaryText, BuildContext context, String assetId, Asset asset) {
    switch (role) {
      case UserRole.vendedor:
        return ListView(children: [
          _actionBtn("Check-in Visita", Icons.login, primaryColor, cardColor, isDark, primaryText, () {}),
          _actionBtn("Crear Pedido", Icons.shopping_cart, primaryColor, cardColor, isDark, primaryText, () {}),
          _actionBtn("Ver Historial Consumo", Icons.history, primaryColor, cardColor, isDark, primaryText, () {}),
        ]);
      case UserRole.tecnico:
        return ListView(children: [
          _actionBtn("Mantenimiento de máquina", Icons.handyman, primaryColor, cardColor, isDark, primaryText, () {
            context.push('/maintenance-report/$assetId');
          }),
          _actionBtn("Reparar máquina", Icons.build, primaryColor, cardColor, isDark, primaryText, () {
            context.push('/repair-report/$assetId');
          }),
          _actionBtn("Historial", Icons.timeline, primaryColor, cardColor, isDark, primaryText, () => context.push('/asset-history/$assetId')),
          
          const SizedBox(height: 24),
          
          // Botón especial para SALIR de la máquina con NFC
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton.icon(
              onPressed: () {
                // Lanzar NFC Scan para cerrar el trabajo
                context.push('/nfc-scan', extra: {
                  'role': 'technician',
                  'isMachineExit': true, // Nuevo flag para identificar que cerramos una máquina
                  'machineId': assetId,
                  'expectedNfcId': asset.nfcTagId, // Validación estricta: debe ser el tag de ESTA máquina
                  'nextRoute': '/technician-visit/CLIENT_BACK', // Usaremos un flag para volver
                });
              },
              icon: const Icon(Icons.contactless_rounded, color: Colors.white),
              label: const Text('FINALIZAR Y ESCANEAR', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ]);
      default:
        return const Center(child: Text("Funcionalidades en desarrollo para este rol"));
    }
  }

  Widget _actionBtn(String label, IconData icon, Color primaryColor, Color cardColor, bool isDark, Color primaryText, VoidCallback onTap) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: isDark ? Border.all(color: Colors.white.withOpacity(0.02)) : Border.all(color: Colors.grey.shade200),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade100,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: primaryColor, size: 22),
        ),
        title: Text(label, style: TextStyle(color: primaryText, fontWeight: FontWeight.bold, fontSize: 14)),
        trailing: Icon(Icons.arrow_forward_ios, size: 14, color: isDark ? Colors.grey.shade600 : Colors.grey.shade400),
        onTap: onTap,
      ),
    );
  }
}