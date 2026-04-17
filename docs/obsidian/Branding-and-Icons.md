# Guía de Branding e Iconos Oficiales

## Resumen
Se ha actualizado la imagen oficial de la aplicación FrioCheck reemplazando los iconos genéricos de Flutter por la nueva identidad visual corporativa.

## Activos Generados

### 1. Icono Maestro
- **Ruta**: `assets/logos/icon_launcher.png`
- **Descripción**: Icono de alta resolución (1024x1024) que sirve como base para todas las exportaciones nativas.

### 2. Integración en Android
Se implementó el sistema de **Adaptive Icons** para compatibilidad total con dispositivos modernos (Android 8.0+).
- **Foreground**: `ic_launcher_foreground.png` (Logo central).
- **Background**: Color plano `#1a1c1e` (Sleek Dark).
- **Legacy Mipmaps**: Generados para todas las densidades (hdpi, xhdpi, xxhdpi, etc.).

### 3. Integración en iOS
Se generó el set completo de `AppIcon.appiconset` en `ios/Runner/Assets.xcassets`, cubriendo todos los tamaños requeridos por el App Store (iPhone, iPad, Marketing).

## Instrucciones de Actualización
Si se decide cambiar el logo en el futuro, se debe reemplazar el archivo en `assets/logos/icon_launcher.png` y regenerar los mipmaps utilizando las herramientas de Flutter o el script de Antigravity.

---
[[Project-Status-April-2026|Volver al Índice]]
