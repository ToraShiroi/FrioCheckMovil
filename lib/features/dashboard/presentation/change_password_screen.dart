import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  // Controladores de texto
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  // Visibilidad de contraseñas
  bool _obscureCurrent = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;

  // Validaciones en tiempo real
  bool _hasMinLength = false;
  bool _hasNumberOrSymbol = false;

  @override
  void initState() {
    super.initState();
    // Escuchar los cambios en la nueva contraseña para actualizar los tickets verdes
    _newPasswordController.addListener(_validatePassword);
  }

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _validatePassword() {
    final text = _newPasswordController.text;
    setState(() {
      _hasMinLength = text.length >= 8;
      _hasNumberOrSymbol = text.contains(RegExp(r'[0-9!@#\$%^&*(),.?":{}|<>]'));
    });
  }

  // --- LÓGICA DE SIMULACIÓN PARA EL TOAST ---
  void _updatePassword() {
    // 1. Validar que las contraseñas nuevas coincidan
    if (_newPasswordController.text != _confirmPasswordController.text) {
      _showToast('Las contraseñas nuevas no coinciden', isError: true);
      return;
    }

    // 2. Validar que cumpla las reglas
    if (!_hasMinLength || !_hasNumberOrSymbol) {
      _showToast('La nueva contraseña no cumple los requisitos', isError: true);
      return;
    }

    // 3. Simular conexión al servidor (La contraseña "real" es 123456)
    if (_currentPasswordController.text == '123456') {
      _showToast('¡Contraseña cambiada exitosamente!', isError: false);
      context.pop(); // Regresar al perfil después del éxito
    } else {
      _showToast('Contraseña actual incorrecta', isError: true);
    }
  }

  // Creador del "Toast" nativo
  void _showToast(String message, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(isError ? Icons.error_outline : Icons.check_circle_outline,
                color: Colors.white),
            const SizedBox(width: 12),
            Expanded(
                child: Text(message,
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold))),
          ],
        ),
        backgroundColor: isError ? Colors.redAccent : Colors.green,
        behavior: SnackBarBehavior.floating, // Hace que flote como un Toast
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(20),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final backgroundColor =
        isDark ? const Color(0xFF09101C) : const Color(0xFFF8F9FA);
    final textColor = colorScheme.onSurface;
    final labelColor = isDark
        ? const Color(0xFF1CB4D5)
        : const Color(0xFF374151); // Cyan oscuro o gris oscuro
    final inputFillColor = isDark ? const Color(0xFF131B2A) : Colors.white;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back,
              color:
                  isDark ? const Color(0xFF1CB4D5) : const Color(0xFF00E5FF)),
          onPressed: () => context.pop(),
        ),
        title: Text('Cambiar Contraseña',
            style: TextStyle(
                color: textColor, fontSize: 16, fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Establece tu nueva\ncontraseña',
                style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                    height: 1.2)),
            const SizedBox(height: 12),
            Text(
                'Asegúrate de que sea una contraseña segura que no uses en otros sitios.',
                style: TextStyle(
                    fontSize: 14,
                    color:
                        isDark ? Colors.grey.shade400 : Colors.grey.shade600)),
            const SizedBox(height: 32),

            // CAMPO: CONTRASEÑA ACTUAL
            Text('CONTRASEÑA ACTUAL',
                style: TextStyle(
                    color: labelColor,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.0)),
            const SizedBox(height: 8),
            _buildPasswordField(
                hint: 'Introduce tu contraseña actual',
                controller: _currentPasswordController,
                obscureText: _obscureCurrent,
                fillColor: inputFillColor,
                isDark: isDark,
                onToggleVisibility: () =>
                    setState(() => _obscureCurrent = !_obscureCurrent)),
            const SizedBox(height: 24),

            // CAMPO: NUEVA CONTRASEÑA
            Text('NUEVA CONTRASEÑA',
                style: TextStyle(
                    color: labelColor,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.0)),
            const SizedBox(height: 8),
            _buildPasswordField(
                hint: 'Mínimo 8 caracteres',
                controller: _newPasswordController,
                obscureText: _obscureNew,
                fillColor: inputFillColor,
                isDark: isDark,
                onToggleVisibility: () =>
                    setState(() => _obscureNew = !_obscureNew)),
            const SizedBox(height: 12),

            // REQUISITOS DE CONTRASEÑA
            _buildRequirementRow('Mínimo 8 caracteres', _hasMinLength, isDark),
            const SizedBox(height: 8),
            _buildRequirementRow(
                'Incluye un número o símbolo', _hasNumberOrSymbol, isDark),
            const SizedBox(height: 24),

            // CAMPO: CONFIRMAR NUEVA CONTRASEÑA
            Text('CONFIRMAR NUEVA CONTRASEÑA',
                style: TextStyle(
                    color: labelColor,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.0)),
            const SizedBox(height: 8),
            _buildPasswordField(
                hint: 'Repite la nueva contraseña',
                controller: _confirmPasswordController,
                obscureText: _obscureConfirm,
                fillColor: inputFillColor,
                isDark: isDark,
                onToggleVisibility: () =>
                    setState(() => _obscureConfirm = !_obscureConfirm)),
            const SizedBox(height: 40),

            // BOTÓN ACTUALIZAR
            Container(
              width: double.infinity,
              height: 56,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                gradient: const LinearGradient(
                    colors: [Color(0xFF00E5FF), Color(0xFF00E5FF)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter),
              ),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12))),
                onPressed: _updatePassword,
                child: const Text('Actualizar Contraseña',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white)),
              ),
            ),
            const SizedBox(height: 16),

            // BOTÓN CANCELAR
            SizedBox(
              width: double.infinity,
              height: 56,
              child: TextButton(
                onPressed: () => context.pop(),
                child: Text('CANCELAR',
                    style: TextStyle(
                        color: isDark
                            ? Colors.grey.shade300
                            : const Color(0xFF1E232C),
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.0)),
              ),
            )
          ],
        ),
      ),
    );
  }

  // --- WIDGETS AUXILIARES ---

  Widget _buildPasswordField(
      {required String hint,
      required TextEditingController controller,
      required bool obscureText,
      required Color fillColor,
      required bool isDark,
      required VoidCallback onToggleVisibility}) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      style: TextStyle(color: isDark ? Colors.white : Colors.black87),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 14),
        filled: true,
        fillColor: fillColor,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(
                color: isDark
                    ? Colors.white.withOpacity(0.1)
                    : Colors.grey.shade300)),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(
                color: isDark
                    ? Colors.white.withOpacity(0.05)
                    : Colors.grey.shade200)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF00E5FF))),
        suffixIcon: IconButton(
          icon: Icon(
              obscureText
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
              color: Colors.grey.shade500,
              size: 20),
          onPressed: onToggleVisibility,
        ),
      ),
    );
  }

  Widget _buildRequirementRow(String text, bool isMet, bool isDark) {
    return Row(
      children: [
        Icon(isMet ? Icons.check_circle : Icons.radio_button_unchecked,
            color: isMet ? Colors.green : Colors.grey.shade500, size: 16),
        const SizedBox(width: 8),
        Text(text,
            style: TextStyle(
                color: isMet
                    ? (isDark ? Colors.grey.shade300 : Colors.black87)
                    : Colors.grey.shade500,
                fontSize: 12)),
      ],
    );
  }
}
