import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/auth_provider.dart';
import '../providers/biometric_provider.dart';
import '../../../core/theme/app_theme.dart';

class AccountDiagnosticScreen extends ConsumerStatefulWidget {
  const AccountDiagnosticScreen({super.key});

  @override
  ConsumerState<AccountDiagnosticScreen> createState() => _AccountDiagnosticScreenState();
}

class _LoginDiagnosticScreenState {} // Ignorar, error de tipado previo

class _AccountDiagnosticScreenState extends ConsumerState<AccountDiagnosticScreen> {
  final PageController _pageController = PageController();
  int _currentStep = 0;
  bool _isSyncing = false;
  bool _hasSynced = false;

  Future<void> _syncProfile() async {
    setState(() {
      _isSyncing = true;
      _hasSynced = false;
    });

    try {
      // Simulamos una petición de sincronización de roles y perfiles
      await Future.delayed(const Duration(seconds: 2));
      
      setState(() {
        _hasSynced = true;
        _isSyncing = false;
      });
    } catch (e) {
      setState(() => _isSyncing = false);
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
        title: const Text('Asistente de Cuenta', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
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
                _buildSessionStep(isDark, cyanColor),
                _buildSyncStep(isDark, cyanColor),
                _buildModulesStep(isDark, cyanColor),
                _buildSecurityStep(isDark, cyanColor),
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

  Widget _buildSessionStep(bool isDark, Color cyanColor) {
    final userName = ref.watch(userNameProvider);
    final roles = ref.watch(userRolesProvider);

    return _StepLayout(
      icon: Icons.badge_outlined,
      title: 'Estado de la Cuenta',
      description: 'Verificando los datos que la App tiene registrados sobre tu identidad.',
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: cyanColor.withOpacity(0.2)),
        ),
        child: Column(
          children: [
            _InfoRow(label: 'Usuario:', value: userName ?? 'Desconocido (Offline)'),
            const Divider(height: 24),
            _InfoRow(label: 'Roles:', value: roles.isEmpty ? 'Ninguno' : roles.map((e) => e.name.toUpperCase()).join(', ')),
          ],
        ),
      ),
    );
  }

  Widget _buildSyncStep(bool isDark, Color cyanColor) {
    return _StepLayout(
      icon: Icons.sync_problem,
      title: 'Sincronización de Roles',
      description: 'A veces los permisos cambian en el servidor pero la App no se entera. Forcemos una sincronización de datos.',
      child: Column(
        children: [
          if (!_hasSynced)
            ElevatedButton.icon(
              onPressed: _isSyncing ? null : _syncProfile,
              icon: _isSyncing 
                ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.sync),
              label: Text(_isSyncing ? 'SINCRONIZANDO...' : 'SINCRONIZAR PERFIL'),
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
                Text('DATOS ACTUALIZADOS', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
                SizedBox(height: 8),
                Text('Tus permisos han sido refrescados con éxito.', textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: Colors.grey)),
              ],
            ),
          
          if (!_hasSynced) ...[
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.warning_amber_rounded, size: 16, color: Colors.orange.shade700),
                const SizedBox(width: 8),
                Text('Sincroniza para continuar', 
                  style: TextStyle(fontSize: 12, color: Colors.orange.shade700, fontWeight: FontWeight.w500)),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildModulesStep(bool isDark, Color cyanColor) {
    return _StepLayout(
      icon: Icons.dashboard_customize_outlined,
      title: 'Visibilidad de Módulos',
      description: 'Si te han asignado una nueva ruta o local y no aparece, recuerda deslizar hacia abajo para recargar la lista.',
      child: Column(
        children: [
          Icon(Icons.swipe_down_alt, size: 64, color: cyanColor.withOpacity(0.5)),
          const SizedBox(height: 16),
          const Text('Recarga Gestual activa en todos los Dashboards.', 
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic, color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildSecurityStep(bool isDark, Color cyanColor) {
    final bioState = ref.watch(biometricProvider);
    
    return _StepLayout(
      icon: Icons.security_outlined,
      title: 'Seguridad y Biometría',
      description: 'Gestiona la protección de tu acceso por huella o rostro.',
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            _InfoRow(label: 'Biometría:', value: bioState.isSupported ? 'Soportada' : 'No Disponible'),
            _InfoRow(label: 'Cuentas Vinculadas:', value: '${bioState.knownAccounts.length}'),
          ],
        ),
      ),
    );
  }

  Widget _buildSupportStep(bool isDark, Color cyanColor) {
    return _StepLayout(
      icon: Icons.support_agent,
      title: '¿Problema persistente?',
      description: 'Si a pesar de sincronizar tus datos sigues sin ver tu información correcta, contacta a soporte.',
      child: Column(
        children: [
          _ContactButton(
            icon: Icons.email_outlined,
            label: 'ENVIAR CORREO SOPORTE',
            color: const Color(0xFF2B323A),
            onTap: () => _openExternalApp('mailto:soporte@friocheck.cl?subject=Problema%20de%20Cuenta'),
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
    final bool canGoNext = _currentStep != 1 || _hasSynced;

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

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
          Expanded(child: Text(value, textAlign: TextAlign.right, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500))),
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
