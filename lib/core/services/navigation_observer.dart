import 'package:flutter/material.dart';
import 'navigation_blocker.dart';

/**
 * AppNavigationObserver se encarga de monitorear la navegación de Flutter
 * y sincronizar automáticamente el estado del blindaje de hardware.
 */
class AppNavigationObserver extends NavigatorObserver {
  // Lista de rutas donde el blindaje de hardware DEBE estar activo.
  // GoRouter utiliza el path como nombre de la ruta si no se especifica otro.
  static const List<String> _protectedRoutes = [
    '/login',
    '/role-selection',
    '/home', // Vendedor Dashboard
    '/retailer-dashboard',
    '/technician-dashboard',
    '/carrier-dashboard',
    '/customer-visit',
  ];

  // Helper para verificar si una ruta es protegida (soporta rutas dinámicas con /:id)
  bool _isRouteProtected(String? routeName) {
    if (routeName == null) return false;
    
    // Verificación exacta
    if (_protectedRoutes.contains(routeName)) return true;
    
    // Verificación de rutas dinámicas (ej: /technician-visit/123)
    if (routeName.startsWith('/technician-visit/')) return true;
    if (routeName.startsWith('/carrier-visit/')) return true;
    
    return false;
  }

  void _handleRouteChange(Route? route) {
    final routeName = route?.settings.name;
    final isProtected = _isRouteProtected(routeName);
    
    debugPrint('DEBUG NAV: Navigating to $routeName. Protected: $isProtected');
    NavigationBlocker.setBackBlocked(isProtected);
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);
    _handleRouteChange(route);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPop(route, previousRoute);
    // Al hacer pop, la ruta activa es la anterior (previousRoute)
    _handleRouteChange(previousRoute);
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
    _handleRouteChange(newRoute);
  }
}
