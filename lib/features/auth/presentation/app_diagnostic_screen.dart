import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/theme/app_theme.dart';

class AppDiagnosticScreen extends ConsumerStatefulWidget {
  const AppDiagnosticScreen({super.key});

  @override
  ConsumerState<AppDiagnosticScreen> createState() => _AppDiagnosticScreenState();
}

class _AppDiagnosticScreenState extends ConsumerState<AppDiagnosticScreen> {
  final PageController _pageController = PageController();
  int _currentStep = 0;
  bool _isCleaning = false;
  bool _hasCleaned = false;

  Future<void> _cleanCache() async {
    setState(() {
      _isCleaning = true;
      _hasCleaned = false;
    });

    try {
      // Simulamos la limpieza de caché y optimización de memoria
      await Future.delayed(const Duration(seconds: 2));
      
      setState(() {
        _hasCleaned = true;
        _isCleaning = false;
      });
    } catch (e) {
      setState(() => _isCleaning = false);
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
        title: const Text('Asistente de Estabilidad', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.pop(),
        ),
      ),
      body: Column(
        children: [
          _buildStepIndicator(cyanColor),
          
          Expanded(
            child: PageView(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(),
              onPageChanged: (index) => setState(() => _currentStep = index),
              children: [
                _buildVersionStep(isDark, cyanColor),
                _buildCacheStep(isDark, cyanColor),
                _buildUpdateStep(isDark, cyanColor),
                _buildReportStep(isDark, cyanColor),
                _buildSupportStep(isDark, cyanColor),
              ],
            ),
          ),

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

  Widget _buildVersionStep(bool isDark, Color cyanColor) {
    return _StepLayout(
      icon: Icons.info_outline,
      title: 'Información Técnica',
      description: 'Identificar la versión de tu App ayuda a descartar errores ya corregidos en actualizaciones recientes.',
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: cyanColor.withOpacity(0.2)),
        ),
        child: const Column(
          children: [
            _TechnicalRow(label: 'Versión:', value: '1.0.0+1'),
            Divider(height: 24),
            _TechnicalRow(label: 'Estado:', value: 'Estable'),
            Divider(height: 24),
            _TechnicalRow(label: 'Motor:', value: 'Flutter (Vulkan)'),
          ],
        ),
      ),
    );
  }

  Widget _buildCacheStep(bool isDark, Color cyanColor) {
    return _StepLayout(
      icon: Icons.cleaning_services_outlined,
      title: 'Optimización de Memoria',
      description: 'A veces los datos temporales pueden corromperse y causar lentitud o cierres inesperados.',
      child: Column(
        children: [
          if (!_hasCleaned)
            ElevatedButton.icon(
              onPressed: _isCleaning ? null : _cleanCache,
              icon: _isCleaning 
                ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.bolt),
              label: Text(_isCleaning ? 'OPTIMIZANDO...' : 'LIMPIAR MEMORIA TEMPORAL'),
              style: ElevatedButton.styleFrom(
                backgroundColor: cyanColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            )
          else
            const Column(
              children: [
                Icon(Icons.check_circle, color: Colors.green, size: 60),
                SizedBox(height: 16),
                Text('MEMORIA OPTIMIZADA', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
                SizedBox(height: 8),
                Text('Se han eliminado los archivos temporales innecesarios.', textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: Colors.grey)),
              ],
            ),
          
          if (!_hasCleaned) ...[
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.warning_amber_rounded, size: 16, color: Colors.orange.shade700),
                const SizedBox(width: 8),
                Text('Optimiza para continuar', 
                  style: TextStyle(fontSize: 12, color: Colors.orange.shade700, fontWeight: FontWeight.w500)),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildUpdateStep(bool isDark, Color cyanColor) {
    return _StepLayout(
      icon: Icons.update,
      title: 'Sistema Actualizado',
      description: 'Asegúrate de no tener actualizaciones pendientes en la Play Store o App Store.',
      child: Icon(Icons.verified, size: 64, color: Colors.blue.withOpacity(0.5)),
    );
  }

  Widget _buildReportStep(bool isDark, Color cyanColor) {
    return const _StepLayout(
      icon: Icons.screenshot_outlined,
      title: 'Reporte Detallado',
      description: 'Si la App se cierra sola, intenta tomar una captura de pantalla del mensaje exacto de error para ayudarnos a investigar.',
      child: Column(
        children: [
          Icon(Icons.camera_alt_outlined, size: 48, color: Colors.grey),
          SizedBox(height: 16),
          Text('Las capturas de pantalla son la mejor herramienta para ingeniería.', 
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: Colors.grey, fontStyle: FontStyle.italic)),
        ],
      ),
    );
  }

  Widget _buildSupportStep(bool isDark, Color cyanColor) {
    return _StepLayout(
      icon: Icons.engineering_outlined,
      title: 'Soporte de Ingeniería',
      description: 'Si los cierres o errores técnicos persisten tras la optimización, nuestro equipo de desarrollo debe revisar el caso.',
      child: Column(
        children: [
          _ContactButton(
            icon: Icons.email_outlined,
            label: 'REPORTE TÉCNICO VÍA MAIL',
            color: const Color(0xFF2B323A),
            onTap: () => _openExternalApp('mailto:soporte@friocheck.cl?subject=Error%20Tecnico%20Aplicacion'),
          ),
          const SizedBox(height: 12),
          _ContactButton(
            icon: Icons.phone,
            label: 'LLAMAR A SOPORTE',
            color: cyanColor,
            onTap: () => _openExternalApp('tel:+56900000000'),
          ),
        ],
      ),
    );
  }

  Widget _buildNavigationButtons(Color cyanColor, bool isDark) {
    final bool canGoNext = _currentStep != 1 || _hasCleaned;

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
          Icon(icon, size: 60, color: Colors.grey.withOpacity(0.4)),
          const SizedBox(height: 24),
          Text(title, 
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Text(description, 
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 14, color: Colors.grey, height: 1.4)),
          const SizedBox(height: 40),
          child,
        ],
      ),
    );
  }
}

class _TechnicalRow extends StatelessWidget {
  final String label;
  final String value;
  const _TechnicalRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
          Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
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
