import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AppTheme {
  // 1. TEMA CLARO (El que ya teníamos)
  static final ThemeData lightTheme = ThemeData(
    brightness: Brightness.light,
    scaffoldBackgroundColor: const Color(0xFFF8F9FA), 
    primaryColor: const Color(0xFF5D5FEF), 
    colorScheme: const ColorScheme.light(
      primary: Color(0xFF5D5FEF),
      surface: Colors.white,
      onSurface: Color(0xFF1E232C), 
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
    ),
  );

  // 2. TEMA OSCURO (NUEVO: Basado en tu imagen)
  static final ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: const Color(0xFF09101C), // Azul marino súper oscuro
    primaryColor: const Color(0xFF1CB4D5), // Celeste/Cyan brillante
    colorScheme: const ColorScheme.dark(
      primary: Color(0xFF1CB4D5),
      surface: Color(0xFF09101C),
      onSurface: Colors.white, // Letras principales blancas
    ),
    // En tu diseño, los inputs siguen siendo blancos en modo oscuro
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white, 
      hintStyle: const TextStyle(color: Colors.grey),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none, // Sin borde para que se vea limpio
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF1CB4D5), width: 2), // Borde celeste al escribir
      ),
    ),
  );
}

// CONTROLADOR DE ESTADO
class ThemeNotifier extends StateNotifier<ThemeMode> {
  ThemeNotifier() : super(ThemeMode.light);

  void toggleTheme(bool isDark) {
    state = isDark ? ThemeMode.dark : ThemeMode.light;
  }
}

final themeProvider = StateNotifierProvider<ThemeNotifier, ThemeMode>((ref) {
  return ThemeNotifier();
});