import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart'; // Importamos la carpeta de diseño global

void main() {
  // ProviderScope envuelve la app para que Riverpod funcione en todos lados
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 1. Escuchamos las rutas
    final router = ref.watch(routerProvider);
    // 2. Escuchamos si el usuario quiere modo Claro u Oscuro
    final themeMode = ref.watch(themeProvider); 

    return MaterialApp.router(
      title: 'FrioCheck',
      // ¡Aquí ocurre la magia! Le pasamos nuestros dos diccionarios:
      theme: AppTheme.lightTheme, 
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode, // Le decimos cuál usar ahora mismo
      routerConfig: router,
      debugShowCheckedModeBanner: false,
    );
  }
}