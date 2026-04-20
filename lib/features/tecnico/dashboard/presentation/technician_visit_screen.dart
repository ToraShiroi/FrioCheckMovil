import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../services/api_service.dart';
import '../../../../core/constants/app_constants.dart';
import 'technician_visit_provider.dart';
import '../../../../core/services/navigation_blocker.dart';

class TechnicianVisitScreen extends ConsumerStatefulWidget {
  final String clientId;
  final Map<String, dynamic>? preFetchedMachine; // Nuevo: Soporte para datos ya consultados

  const TechnicianVisitScreen({
    super.key, 
    required this.clientId,
    this.preFetchedMachine,
  });

  @override
  ConsumerState<TechnicianVisitScreen> createState() => _TechnicianVisitScreenState();
}

class _TechnicianVisitScreenState extends ConsumerState<TechnicianVisitScreen> {
  bool _isVisitActive = true;
  bool _isLoading = true;
  String _clientName = 'Cargando...';
  String _clientIdDisplay = '---';
  String? _storeId;

  @override
  void initState() {
    super.initState();
    // Solo listener nativo
    NavigationBlocker.setupNativeListener(() {
      if (_isVisitActive) {
        _showExitWarning();
      } else {
        context.pop();
      }
    });

    // Limpiamos máquinas previas para evitar ver datos de otro local un segundo
    Future.microtask(() => ref.read(technicianVisitProvider.notifier).clearMachines());
    _loadRealData();
  }

  @override
  void dispose() {
    super.dispose();
  }

  String _normalize(String text) => text.trim().toLowerCase()
      .replaceAll(RegExp(r'[áàäâ]'), 'a')
      .replaceAll(RegExp(r'[éèëê]'), 'e')
      .replaceAll(RegExp(r'[íìïî]'), 'i')
      .replaceAll(RegExp(r'[óòöô]'), 'o')
      .replaceAll(RegExp(r'[úùüû]'), 'u')
      .replaceAll(RegExp(r'[ñ]'), 'n');

  Future<void> _loadRealData() async {
    setState(() => _isLoading = true);
    try {
      debugPrint('DEBUG TECNICO: Iniciando carga robusta para ${widget.clientId}');
      
      Map<String, dynamic>? machineData;

      // 1. Resolvemos el NFC ID o usamos los datos pre-cargados
      if (widget.preFetchedMachine != null) {
        machineData = widget.preFetchedMachine;
        debugPrint('DEBUG TECNICO: Usando datos de máquina pre-cargados');
      } else {
        final scanResult = await ApiService().scanMachineByNfc(widget.clientId, null, null);
        if (scanResult != null && scanResult['found'] == true) {
          machineData = scanResult['machine'];
        }
      }
      
      if (!mounted) return;

      if (machineData != null) {
        final data = machineData!; // Captura local para promoción de tipo estable
        _storeId = data['storeId']?.toString();
        
        debugPrint('DEBUG TECNICO: Máquina encontrada. storeId: $_storeId');

        // Extraer datos inmediatos
        final storeObj = data['store'] is Map ? data['store'] : {};
        setState(() {
          _clientName = storeObj['name'] ?? data['location_name'] ?? 'Local Registrado';
          
          final String rawId = _storeId ?? 'N/A';
          _clientIdDisplay = rawId.length > 8 ? rawId.substring(0, 8) : rawId;
        });

        // 2. Cargamos TODOS los activos y el sector para cruce de datos (Estilo Vendedor)
        final results = await Future.wait([
          ApiService().getAllMachines(),
          (_storeId != null && _storeId!.isNotEmpty) ? ApiService().getStoreById(_storeId!) : Future.value(null),
        ]);

        if (mounted) {
          final List<dynamic> allMachines = results[0] as List<dynamic>? ?? [];
          final Map<String, dynamic>? sectorData = results[1] as Map<String, dynamic>?;

          // 3. Normalizar nombre para el filtro
          final currentStoreName = _normalize(_clientName);
          debugPrint('DEBUG TECNICO: Filtrando vitrinas para: "$currentStoreName"');

          // 4. Filtrar máquinas por ID o por Nombre coincidente
          final filtered = allMachines.where((m) {
            final mStoreName = _normalize(
              m['storeName'] ?? 
              m['stores_name'] ?? 
              (m['store'] != null ? m['store']['name'] : '') ?? 
              ''
            );
            final mStoreId = (m['storeId'] ?? m['store_id'] ?? '').toString();

            bool matchByName = currentStoreName.isNotEmpty && mStoreName == currentStoreName;
            bool matchById = _storeId != null && _storeId!.isNotEmpty && mStoreId == _storeId;

            return matchByName || matchById;
          }).toList();

          setState(() {
            if (sectorData != null) {
              _clientName = sectorData['name'] ?? _clientName;
              
              final String finalStoreId = (sectorData['id'] ?? _storeId ?? 'N/A').toString();
              _clientIdDisplay = finalStoreId.length > 8 ? finalStoreId.substring(0, 8) : finalStoreId;
            }
            
            final List<MachineState> machineStates = filtered.map((m) {
              return MachineState(
                id: (m['id'] ?? '').toString(),
                name: m['model'] ?? m['name'] ?? m['Equipo'] ?? 'Equipo genérico',
                sn: m['serialNumber'] ?? m['serial_number'] ?? m['serial'] ?? 'S/N',
                status: MachineStatus.pendiente,
              );
            }).toList();
            
            ref.read(technicianVisitProvider.notifier).setMachines(machineStates);
            debugPrint('DEBUG TECNICO: Carga completa. Máquinas encontradas: ${machineStates.length}');
          });
        }
      } else {
        setState(() {
          _clientName = 'No encontrado';
          _clientIdDisplay = '---';
        });
      }
    } catch (e) {
      debugPrint('DEBUG TECNICO ERROR: $e');
      if (mounted) setState(() => _clientName = 'Error de conexión');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // Bloqueo de salida (Igual que el vendedor)
  void _showExitWarning() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Theme.of(context).brightness == Brightness.dark ? const Color(0xFF131B2A) : Colors.white,
        title: const Text('Visita en curso'),
        content: const Text('Es necesario finalizar la visita para salir.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Ok')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cyanColor = isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8);
    final cardColor = isDark ? const Color(0xFF131B2A) : Colors.white;

    // Consumiendo el estado de las máquinas desde el provider
    final machines = ref.watch(technicianVisitProvider);
    final allDone = ref.watch(technicianVisitProvider.notifier).areAllMachinesReady;

    return PopScope(
      canPop: !_isVisitActive,
      onPopInvokedWithResult: (didPop, result) {
        debugPrint('DEBUG NAV: Pop invoked in TechnicianVisit. didPop: $didPop');
        if (didPop) return;
        _showExitWarning();
      },
      child: Scaffold(
        backgroundColor: isDark ? const Color(0xFF09101C) : const Color(0xFFF8F9FA),
        appBar: AppBar(
          automaticallyImplyLeading: false,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => context.pop(),
          ),
          title: const Text('Visita Técnica'),
          centerTitle: true,
          actions: const [
            SizedBox(width: 48), // Espaciador para equilibrar el leading
          ],
        ),
        body: _isLoading 
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              // Info del Cliente Breve
              _buildClientHeader(isDark, cyanColor),
              const SizedBox(height: 24),

              // Botones de Acción
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => context.push('/report-incident'),
                      icon: const Icon(Icons.report_problem_outlined, size: 18),
                      label: const Text('Incidente'),
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: (allDone || AppConstants.kDemoMode) ? () => _handleFinalize() : null,
                      icon: const Icon(Icons.check_circle_outline, size: 18),
                      label: const Text('Finalizar'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: allDone ? cyanColor : Colors.grey.shade400,
                        foregroundColor: allDone ? const Color(0xFF1E232C) : Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),

              // Listado de Máquinas a Escanear
              Align(
                alignment: Alignment.centerLeft,
                child: Text('MÁQUINAS EN LOCAL', style: TextStyle(color: cyanColor, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
              ),
              const SizedBox(height: 16),
              ...machines.map((m) => _buildMachineCard(m, cardColor, isDark, cyanColor)),
            ],
          ),
        ),
      ),
    );
  }

  // --- WIDGETS DE APOYO ---
  Widget _buildClientHeader(bool isDark, Color cyanColor) {
    return Column(
      children: [
        CircleAvatar(radius: 40, backgroundColor: cyanColor.withOpacity(0.1), child: Icon(Icons.storefront, color: cyanColor, size: 40)),
        const SizedBox(height: 12),
        Text(_clientName, textAlign: TextAlign.center, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        Text('ID Cliente: #$_clientIdDisplay', style: TextStyle(color: cyanColor, fontWeight: FontWeight.bold, fontSize: 12)),
      ],
    );
  }

  Widget _buildMachineCard(MachineState m, Color cardColor, bool isDark, Color cyanColor) {
    bool isDone = m.status == MachineStatus.listo;
    bool isPending = m.status == MachineStatus.pendiente;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isDone ? Colors.green.withOpacity(0.5) : Colors.transparent),
      ),
      child: Row(
        children: [
          Icon(Icons.kitchen, color: isDone ? Colors.green : (isPending ? Colors.grey : cyanColor)),
          const SizedBox(width: 16),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(m.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                Text('S/N: ${m.sn}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () {
              // Navegar al detalle pre-inspección de la máquina 
              // (En este flujo, al ingresar ya pedirá el NFC)
              context.push('/technician-machine/${m.id}');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: isDone ? Colors.green : cyanColor, 
              foregroundColor: isDone ? Colors.white : const Color(0xFF1E232C),
              padding: const EdgeInsets.symmetric(horizontal: 8)
            ),
            child: Text(isDone ? 'LISTO' : (isPending ? 'PENDIENTE' : 'EN PROGRESO')),
          )
        ],
      ),
    );
  }

  void _handleFinalize() async {
    // 1. Pedir firma del cliente
    final bool? isSigned = await context.push<bool>('/digital-signature', extra: {
      'title': 'Firma de Conformidad Técnica',
      'documentId': 'Reporte de Servicio'
    });

    if (isSigned == true && mounted) {
      // 2. Desactivar el bloqueo de salida del PopScope
      setState(() => _isVisitActive = false);

      // 3. Hacer Check-out obligatorio (CON ANCLA DE SEGURIDAD)
      context.push('/nfc-scan', extra: {
        'isEndingVisit': true,
        'expectedNfcId': widget.clientId,
        'expectedStoreId': _storeId, // PASAR ANCLA PARA VALIDACIÓN
        'role': 'technician',
      });
    }
  }
}