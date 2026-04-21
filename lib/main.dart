import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart'; // Importamos la carpeta de diseño global

// ¡Arrancamos aquí! Este es el punto de entrada de toda la aplicación FrioCheck.
void main() {
  // El ProviderScope es fundamental: envuelve toda la app para que Riverpod 
  // pueda gestionar el estado (autenticación, temas, rutas) desde cualquier parte.
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Aquí es donde configuramos los dos pilares de la experiencia de usuario:
    
    // 1. El Router: Controla qué pantalla mostramos y cómo navegamos.
    final router = ref.watch(routerProvider);
    
    // 2. El Tema: Escuchamos si el usuario prefiere el modo claro u oscuro para que la app se adapte.
    final themeMode = ref.watch(themeProvider); 

    return MaterialApp.router(
      title: 'FrioCheck',
      // Definimos nuestras paletas de colores globales (vibrantes y modernas 🚀)
      theme: AppTheme.lightTheme, 
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      routerConfig: router,
      // Quitamos el banner de "debug" para que se vea más profesional desde el inicio.
      debugShowCheckedModeBanner: false,
    );
  }
}