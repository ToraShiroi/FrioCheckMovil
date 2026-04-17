import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:http/http.dart' as http;
import '../../../core/theme/app_theme.dart';

class LoginDiagnosticScreen extends ConsumerStatefulWidget {
  const LoginDiagnosticScreen({super.key});

  @override
  ConsumerState<LoginDiagnosticScreen> createState() => _LoginDiagnosticScreenState();
}

class _LoginDiagnosticScreenState extends ConsumerState<LoginDiagnosticScreen> {
  final PageController _pageController = PageController();
  int _currentStep = 0;
  bool _isCheckingConnection = false;
  bool? _connectionSuccess;
  bool _hasAttemptedConnection = false;

  Future<void> _checkConnection() async {
    setState(() {
      _isCheckingConnection = true;
      _connectionSuccess = null;
      _hasAttemptedConnection = true;
    });

    try {
      // Petición real al servidor de FrioCheck
      // Usamos HEAD para ser eficientes (solo cabeceras) y un timeout de 5s
      final response = await http.head(
        Uri.parse('https://app-friocheck-api-prod-v2.azurewebsites.net/api/health'),
      ).timeout(const Duration(seconds: 5));
      
      setState(() {
        // Si el servidor responde (incluso con error 404/500), hay conexión al dominio
        _connectionSuccess = response.statusCode != 0; 
        _isCheckingConnection = false;
      });
    } catch (e) {
      setState(() {
        _connectionSuccess = false;
        _isCheckingConnection = false;
      });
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
        title: const Text('Asistente de Acceso', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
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
                _buildConnectivityStep(isDark, cyanColor),
                _buildFormatStep(isDark, cyanColor),
                _buildSecurityStep(isDark, cyanColor),
                _buildRecoveryStep(isDark, cyanColor),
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

  Widget _buildConnectivityStep(bool isDark, Color cyanColor) {
    return _StepLayout(
      icon: Icons.wifi,
      title: 'Conexión a Internet',
      description: 'Muchas fallas de inicio de sesión se deben a una señal débil o falta de datos. Verifica si puedes llegar a nuestros servidores.',
      child: Column(
        children: [
          if (_connectionSuccess == null)
            ElevatedButton.icon(
              onPressed: _isCheckingConnection ? null : _checkConnection,
              icon: _isCheckingConnection 
                ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.cloud_sync),
              label: Text(_isCheckingConnection ? 'VERIFICANDO...' : 'PROBAR CONEXIÓN'),
              style: ElevatedButton.styleFrom(
                backgroundColor: cyanColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            )
          else
            Column(
              children: [
                Icon(
                  _connectionSuccess! ? Icons.check_circle : Icons.error, 
                  color: _connectionSuccess! ? Colors.green : Colors.red, 
                  size: 64
                ),
                const SizedBox(height: 16),
                Text(
                  _connectionSuccess! ? 'CONEXIÓN EXITOSA' : 'SIN CONEXIÓN AL SERVIDOR', 
                  style: TextStyle(fontWeight: FontWeight.bold, color: _connectionSuccess! ? Colors.green : Colors.red)
                ),
                const SizedBox(height: 8),
                Text(
                  _connectionSuccess! 
                    ? 'Tu internet funciona correctamente con FrioCheck.' 
                    : 'No logramos contactar al servidor. Revisa tus datos o Wi-Fi.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          if (!_hasAttemptedConnection) ...[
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

  Widget _buildFormatStep(bool isDark, Color cyanColor) {
    return _StepLayout(
      icon: Icons.edit_note,
      title: 'Formato de RUT',
      description: 'Asegúrate de ingresar tu RUT completo con puntos y guion. Ejemplo: 12.345.678-K',
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: cyanColor.withOpacity(0.3)),
        ),
        child: const Column(
          children: [
             Text('RECOMENDACIONES', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey)),
             SizedBox(height: 12),
             _FormatRule(icon: Icons.check, text: 'Usa puntos y guion siempre'),
             _FormatRule(icon: Icons.check, text: 'Si termina en K, úsala en mayúscula'),
             _FormatRule(icon: Icons.check, text: 'Revisa mayúsculas en tu clave'),
          ],
        ),
      ),
    );
  }

  Widget _buildSecurityStep(bool isDark, Color cyanColor) {
    return const _StepLayout(
      icon: Icons.lock_person,
      title: 'Bloqueo de Seguridad',
      description: 'Por seguridad, tu cuenta se bloquea temporalmente tras **3 intentos fallidos** consecutivos.',
      child: Column(
        children: [
          Icon(Icons.timer_outlined, size: 64, color: Colors.orange),
          SizedBox(height: 16),
          Text(
            'Si crees que estás bloqueado, espera 15 minutos o restablece tu contraseña en el siguiente paso.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildRecoveryStep(bool isDark, Color cyanColor) {
    return _StepLayout(
      icon: Icons.key_off,
      title: 'Restablecer Clave',
      description: 'Si no recuerdas tu contraseña, puedes solicitar un enlace de recuperación a tu correo registrado.',
      child: ElevatedButton.icon(
        onPressed: () => context.push('/recovery-request'),
        icon: const Icon(Icons.mail_lock),
        label: const Text('IR A RECUPERACIÓN'),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF2B323A),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        ),
      ),
    );
  }

  Widget _buildSupportStep(bool isDark, Color cyanColor) {
    return _StepLayout(
      icon: Icons.support_agent,
      title: 'Soporte Directo',
      description: 'Si has validado tu conexión y formato pero sigues sin poder entrar, contáctanos.',
      child: Column(
        children: [
          _ContactButton(
            icon: Icons.email_outlined,
            label: 'ENVIAR CORREO SOPORTE',
            color: const Color(0xFF2B323A),
            onTap: () => _openExternalApp('mailto:soporte@friocheck.cl?subject=Falla%20Inicio%20Sesion'),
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
    final bool canGoNext = _currentStep != 0 || _hasAttemptedConnection;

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

class _FormatRule extends StatelessWidget {
  final IconData icon;
  final String text;

  const _FormatRule({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.green),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 13))),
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
