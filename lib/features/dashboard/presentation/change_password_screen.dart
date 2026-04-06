import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../auth/providers/auth_provider.dart';

class ChangePasswordScreen extends ConsumerStatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  ConsumerState<ChangePasswordScreen> createState() =>
      _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends ConsumerState<ChangePasswordScreen> {
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _storage = const FlutterSecureStorage();

  bool _obscureCurrent = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;
  bool _isLoading = false;

  bool _hasMinLength = false;
  bool _hasNumberOrSymbol = false;

  @override
  void initState() {
    super.initState();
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

  Future<void> _updatePassword() async {
    if (_newPasswordController.text != _confirmPasswordController.text) {
      _showToast('Las contraseñas nuevas no coinciden', isError: true);
      return;
    }

    if (!_hasMinLength || !_hasNumberOrSymbol) {
      _showToast('La nueva contraseña no cumple los requisitos', isError: true);
      return;
    }

    setState(() => _isLoading = true);

    try {
      final token = await _storage.read(key: 'auth_token');
      if (token == null) {
        _showToast('Sesión expirada. Inicia sesión nuevamente.', isError: true);
        return;
      }

      final userProfile = ref.read(userProfileProvider);
      final userId = userProfile?['id']?.toString();
      if (userId == null) {
        _showToast('Error al obtener usuario. Inicia sesión nuevamente.',
            isError: true);
        return;
      }

      final response = await http
          .patch(
            Uri.parse(
                'https://friocheck-api-b9eqhbd5ddevfbat.canadacentral-01.azurewebsites.net/api/v1/users/$userId/change-password'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: jsonEncode({
              'currentPassword': _currentPasswordController.text,
              'newPassword': _newPasswordController.text,
            }),
          )
          .timeout(const Duration(seconds: 15));

      if (mounted) {
        if (response.statusCode == 200) {
          _showToast('¡Contraseña cambiada exitosamente!', isError: false);
          await Future.delayed(const Duration(seconds: 2));
          if (mounted) context.pop();
        } else if (response.statusCode == 401) {
          _showToast('Contraseña actual incorrecta', isError: true);
        } else {
          final errorData = jsonDecode(response.body);
          _showToast(errorData['message'] ?? 'Error al cambiar contraseña',
              isError: true);
        }
      }
    } catch (e) {
      if (mounted) {
        _showToast('Error de conexión. Intenta más tarde.', isError: true);
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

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
        behavior: SnackBarBehavior.floating,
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
                onPressed: _isLoading ? null : _updatePassword,
                child: _isLoading
                    ? const SizedBox(
                        height: 24,
                        width: 24,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2))
                    : const Text('Actualizar Contraseña',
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
