import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/auth_provider.dart';
import '../../nfc_scan/presentation/nfc_scan_controller.dart';
import '../../../core/theme/app_theme.dart';

class NfcDiagnosticScreen extends ConsumerStatefulWidget {
  const NfcDiagnosticScreen({super.key});

  @override
  ConsumerState<NfcDiagnosticScreen> createState() => _NfcDiagnosticScreenState();
}

class _NfcDiagnosticScreenState extends ConsumerState<NfcDiagnosticScreen> {
  final PageController _pageController = PageController();
  int _currentStep = 0;
  bool _nfcAvailable = false;
  bool _nfcEnabled = false;
  bool _isCheckingHardware = true;
  String? _testTagId;
  bool _isScanningTest = false;
  bool _hasAttemptedScan = false; // Nuevo: Rastrea si se intentó la prueba

  @override
  void initState() {
    super.initState();
    _checkInitialHardware();
  }

  Future<void> _checkInitialHardware() async {
    setState(() => _isCheckingHardware = true);
    try {
      // Intentamos un escaneo "fantasma" o simplemente usamos el repo para validar
      // En una implementación real, el repo debería tener un método 'isAvailable'
      // Por ahora simulamos basado en la respuesta del repo
      await Future.delayed(const Duration(seconds: 1));
      
      // En este ecosistema, si falla el scan lanza Exception con UNAVAILABLE o DISABLED
      // Simulamos éxito por ahora para la UI, pero el repo se encarga de la verdad
      setState(() {
        _nfcAvailable = true; 
        _nfcEnabled = true;
        _isCheckingHardware = false;
      });
    } catch (e) {
      setState(() {
        _nfcAvailable = e.toString().contains('UNAVAILABLE') ? false : true;
        _nfcEnabled = e.toString().contains('DISABLED') ? false : true;
        _isCheckingHardware = false;
      });
    }
  }

  Future<void> _runLifeTest() async {
    setState(() {
      _isScanningTest = true;
      _testTagId = null;
      _hasAttemptedScan = true; // Marcamos que ya se intentó
    });

    try {
      final nfcRepo = ref.read(nfcRepositoryProvider);
      final tagId = await nfcRepo.scanNfc();
      setState(() {
        _testTagId = tagId;
        _isScanningTest = false;
      });
    } catch (e) {
      setState(() => _isScanningTest = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error en la prueba: ${e.toString().replaceAll('Exception: ', '')}')),
        );
      }
    }
  }

  Future<void> _openExternalApp(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cyanColor = isDark ? AppTheme.primaryCyanDark : AppTheme.primaryCyanLight;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Asistente NFC', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.pop(),
        ),
      ),
      body: Column(
        children: [
          // INDICADOR DE PASOS
          _buildStepIndicator(cyanColor),
          
          Expanded(
            child: PageView(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(),
              onPageChanged: (index) => setState(() => _currentStep = index),
              children: [
                _buildHardwareStep(isDark, cyanColor),
                _buildPositionStep(isDark, cyanColor),
                _buildInterferenceStep(isDark, cyanColor),
                _buildTestStep(isDark, cyanColor),
                _buildResolutionStep(isDark, cyanColor),
              ],
            ),
          ),

          // BOTONES DE NAVEGACIÓN
          _buildNavigationButtons(cyanColor, isDark),
        ],
      ),
    );
  }

  Widget _buildStepIndicator(Color activeColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
      child: Row(
        children: List.generate(5, (index) {
          final isActive = index <= _currentStep;
          return Expanded(
            child: Container(
              height: 4,
              margin: const EdgeInsets.symmetric(horizontal: 2),
              decoration: BoxDecoration(
                color: isActive ? activeColor : Colors.grey.withOpacity(0.2),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildHardwareStep(bool isDark, Color cyanColor) {
    return _StepLayout(
      icon: Icons.developer_board,
      title: 'Estado del Hardware',
      description: 'Verificando si tu dispositivo soporta NFC y si el sensor está encendido.',
      child: _isCheckingHardware 
        ? const CircularProgressIndicator()
        : Column(
            children: [
              _StatusTile(
                label: 'Soporte NFC',
                status: _nfcAvailable,
                isDark: isDark,
              ),
              const SizedBox(height: 12),
              _StatusTile(
                label: 'Sensor Activado',
                status: _nfcEnabled,
                isDark: isDark,
              ),
              if (!_nfcEnabled) ...[
                const SizedBox(height: 24),
                TextButton.icon(
                  onPressed: () {}, // Debería abrir ajustes del sistema
                  icon: const Icon(Icons.settings),
                  label: const Text('IR A CONFIGURACIÓN'),
                )
              ]
            ],
          ),
    );
  }

  Widget _buildPositionStep(bool isDark, Color cyanColor) {
    return _StepLayout(
      icon: Icons.vibration,
      title: 'Posicionamiento',
      description: 'El sensor NFC suele estar en la parte superior central de la espalda de tu teléfono, cerca de la cámara.',
      child: Container(
        height: 180,
        width: 120,
        decoration: BoxDecoration(
          border: Border.all(color: cyanColor.withOpacity(0.5), width: 2),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
              top: 20,
              child: Container(
                width: 40, height: 10,
                decoration: BoxDecoration(color: Colors.grey.withOpacity(0.3), borderRadius: BorderRadius.circular(5)),
              ),
            ),
            Icon(Icons.contactless, color: cyanColor, size: 48),
            // Animación de ondas (podría añadirse después)
          ],
        ),
      ),
    );
  }

  Widget _buildInterferenceStep(bool isDark, Color cyanColor) {
    return const _StepLayout(
      icon: Icons.phonelink_erase,
      title: 'Fuera Interferencias',
      description: 'Las carcasas gruesas o con anillos metálicos bloquean la señal NFC. Asegúrate de no tener imanes o tarjetas de crédito entre el teléfono y el activo.',
      child: Icon(Icons.do_not_disturb_on_total_silence, size: 80, color: Colors.orange),
    );
  }

  Widget _buildTestStep(bool isDark, Color cyanColor) {
    return _StepLayout(
      icon: Icons.radar,
      title: 'Prueba de Vida',
      description: 'Escanea cualquier tarjeta con chip o dispositivo NFC para confirmar que tu antena recibe señal.',
      child: Column(
        children: [
          if (_testTagId == null)
            ElevatedButton.icon(
              onPressed: _isScanningTest ? null : _runLifeTest,
              icon: _isScanningTest 
                ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.sensors),
              label: Text(_isScanningTest ? 'ESCANEANDO...' : 'PROBAR ESCÁNER'),
              style: ElevatedButton.styleFrom(
                backgroundColor: cyanColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            )
          else
            Column(
              children: [
                const Icon(Icons.check_circle, color: Colors.green, size: 64),
                const SizedBox(height: 16),
                const Text('¡CONEXIÓN DETECTADA!', 
                  style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
                const SizedBox(height: 8),
                Text('Hardware ID: $_testTagId', style: const TextStyle(fontSize: 10, color: Colors.grey)),
              ],
            ),
          if (!_hasAttemptedScan) ...[
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.warning_amber_rounded, size: 16, color: Colors.orange.shade700),
                const SizedBox(width: 8),
                Text('Realiza la prueba para continuar', 
                  style: TextStyle(fontSize: 12, color: Colors.orange.shade700, fontWeight: FontWeight.w500)),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildResolutionStep(bool isDark, Color cyanColor) {
    return _StepLayout(
      icon: Icons.support_agent,
      title: '¿Necesitas más ayuda?',
      description: 'Si tu hardware funciona pero no puedes leer el activo, puede ser una falla del chip físico de la máquina.',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('VÍAS DE REPORTE DIRECTO', 
            style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.2, color: Colors.grey)),
          const SizedBox(height: 16),
          _ContactButton(
            icon: Icons.email_outlined,
            label: 'ENVIAR CORREO SOPORTE',
            color: const Color(0xFF2B323A),
            onTap: () => _openExternalApp('mailto:soporte@friocheck.cl?subject=Falla%20Lectura%20NFC'),
          ),
          const SizedBox(height: 12),
          _ContactButton(
            icon: Icons.phone,
            label: 'LLAMAR A SOPORTE',
            color: cyanColor,
            onTap: () => _openExternalApp('tel:+56900000000'), // Reemplazar por real
          ),
        ],
      ),
    );
  }

  Widget _buildNavigationButtons(Color cyanColor, bool isDark) {
    // Bloqueamos la navegación en el paso 4 si no se ha intentado el escaneo
    final bool canGoNext = _currentStep != 3 || _hasAttemptedScan;

    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (_currentStep > 0)
            TextButton(
              onPressed: () => _pageController.previousPage(
                duration: const Duration(milliseconds: 300), 
                curve: Curves.easeInOut
              ),
              child: const Text('ATRÁS'),
            )
          else
            const SizedBox.shrink(),
          
          if (_currentStep < 4)
            ElevatedButton(
              onPressed: !canGoNext ? null : () => _pageController.nextPage(
                duration: const Duration(milliseconds: 300), 
                curve: Curves.easeInOut
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: isDark ? cyanColor : const Color(0xFF2B323A),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 32),
              ),
              child: const Text('SIGUIENTE'),
            )
          else
            ElevatedButton(
              onPressed: () => context.pop(),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 32),
              ),
              child: const Text('FINALIZAR'),
            ),
        ],
      ),
    );
  }
}

class _StepLayout extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final Widget child;

  const _StepLayout({
    required this.icon,
    required this.title,
    required this.description,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 64, color: Colors.grey.withOpacity(0.5)),
          const SizedBox(height: 24),
          Text(title, 
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Text(description, 
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 14, color: Colors.grey, height: 1.5)),
          const SizedBox(height: 48),
          child,
        ],
      ),
    );
  }
}

class _StatusTile extends StatelessWidget {
  final String label;
  final bool status;
  final bool isDark;

  const _StatusTile({required this.label, required this.status, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          Icon(
            status ? Icons.check_circle : Icons.error,
            color: status ? Colors.green : Colors.red,
          ),
        ],
      ),
    );
  }
}

class _ContactButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ContactButton({required this.icon, required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(width: 12),
            Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
          ],
        ),
      ),
    );
  }
}
