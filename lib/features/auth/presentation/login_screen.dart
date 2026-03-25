import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import 'package:flutter_svg/flutter_svg.dart'; // Import para SVG

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  bool _isPasswordHidden = true;

  void _abrirConfiguracion() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Consumer(
          builder: (context, ref, child) {
            final themeMode = ref.watch(themeProvider);
            final isDark = themeMode == ThemeMode.dark;

            return Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Configuración del Sistema', 
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface)),
                  const SizedBox(height: 20),
                  ListTile(
                    leading: const Icon(Icons.dark_mode),
                    title: const Text('Modo Oscuro'),
                    trailing: Switch(
                      value: isDark,
                      onChanged: (val) {
                        ref.read(themeProvider.notifier).toggleTheme(val);
                      },
                    ),
                  ),
                ],
              ),
            );
          }
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 16),
              // CABECERA
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.settings, color: Colors.grey),
                    onPressed: _abrirConfiguracion,
                    tooltip: 'Configuración',
                  ),
                  TextButton.icon(
                    onPressed: () => context.push('/support'),
                    icon: const Icon(
                        Icons.info_outline,
                        size: 16,
                        color: Color(0xFF9BA4B5),
                    ),
                    label: Text(
                      'REPORTAR UN PROBLEMA', 
                      style: TextStyle(
                        color: isDark ? Colors.grey.shade400 : const Color(0xFF9BA4B5),
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 40),
              
            // LOGO SVG AQUI
              Center(
                child: SvgPicture.asset(
                  isDark ? 'assets/logos/FrioCheckDark.svg' : 'assets/logos/FrioCheckLight.svg',
                  width: 160,
                  height: 120,
                ),
              ),
              const SizedBox(height: 32),
              
              // TEXTOS DE BIENVENIDA
              Text(
                'Bienvenido de nuevo',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: colorScheme.onSurface),
              ),
              const SizedBox(height: 8),
              const Text(
                'Por favor, inicia sesión.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
              const SizedBox(height: 48),
              
              // INPUT: RUT
              Text('RUT', 
                style: TextStyle(
                  fontWeight: FontWeight.bold, 
                  letterSpacing: 1.2,
                  color: isDark ? colorScheme.primary : colorScheme.onSurface
                )
              ),
              const SizedBox(height: 8),
              const TextField(
                style: TextStyle(color: Colors.black87), // Letra negra para que se lea en fondo blanco
                decoration: InputDecoration(
                  hintText: '11.111.111-1',
                ),
              ),
              const SizedBox(height: 24),
              
              // INPUT: CONTRASEÑA
              Text('CONTRASEÑA', 
                style: TextStyle(
                  fontWeight: FontWeight.bold, 
                  letterSpacing: 1.2,
                  color: isDark ? colorScheme.primary : colorScheme.onSurface
                )
              ),
              const SizedBox(height: 8),
              TextField(
                obscureText: _isPasswordHidden,
                style: const TextStyle(color: Colors.black87),
                decoration: InputDecoration(
                  hintText: '••••••••',
                  suffixIcon: IconButton(
                    icon: Icon(
                      _isPasswordHidden ? Icons.visibility_off : Icons.visibility,
                      color: Colors.grey,
                    ),
                    onPressed: () {
                      setState(() {
                        _isPasswordHidden = !_isPasswordHidden;
                      });
                    },
                  ),
                ),
              ),
              const SizedBox(height: 32),
              
              // BOTÓN PRINCIPAL (NARANJA O AZUL)
              Container(
                height: 56,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  // Degradado naranja para oscuro, azul sólido para claro
                  gradient: isDark 
                    ? const LinearGradient(
                        colors: [Color(0xFFFA8B3B), Color(0xFFE85D04)],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      )
                    : null,
                  color: isDark ? null : const Color(0xFF2B323A),
                ),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent, // Lo hace transparente para mostrar el degradado de atrás
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () => context.push('/role-selection'),
                  child: const Text(
                    'Login',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ),
              ),
              const SizedBox(height: 40),
              
              // ENLACE: OLVIDASTE TU CONTRASEÑA
              Center(
                child: TextButton(
                  onPressed: () => context.push('/recovery-request'),
                  child: Text(
                    '¿Olvidaste tú contraseña?',
                    style: TextStyle(color: colorScheme.primary, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}