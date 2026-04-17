# Registro de Mejoras de Estabilidad

## Resumen
Se han identificado y resuelto varios "Edge Cases" relacionados con operaciones asíncronas que causaban cierres inesperados (crashes) en entornos de red lenta o tras múltiples reintentos de escaneo.

## Problemas Resueltos

### 1. Looking up a deactivated widget's ancestor
- **Causa**: Se intentaba mostrar un `SnackBar` usando un `BuildContext` que ya no pertenecía a un widget activo (por ejemplo, si el usuario salía de la pantalla durante un escaneo pendiente).
- **Solución**: Se implementó una captura del `ScaffoldMessengerState` al inicio del método. Así, el mensaje se envía al controlador de la UI de forma segura incluso si el contexto original se invalida.

### 2. Bad state: Cannot use "ref" after the widget was disposed
- **Causa**: Proveedores de Riverpod (`ref.read`) eran invocados dentro de un `Future.delayed` o después de un `await` cuando el widget ya había sido destruido.
- **Solución**: Se añadieron guardas de montaje (`if (!mounted) return;`) antes de cualquier acceso a `ref` o llamadas a `setState`.

### 3. Native Hardware Hang (ReaderMode)
- **Causa**: El sensor NFC de Android quedaba bloqueado si una lectura no se cerraba correctamente.
- **Solución**: Se añadió una llamada obligatoria a `cancelScan()` antes de cada nueva solicitud de lectura y en el `dispose()` del widget.

## Mejores Prácticas Adoptadas
1. **Captura previa**: Capturar estados globales (Messenger, Theme) antes de brechas asíncronas.
2. **Mounted Guard**: Verificar siempre `mounted` tras un `await`.
3. **Hardware Clean-up**: Liberar siempre recursos nativos durante el ciclo de vida del widget.

---
[[Project-Status-April-2026|Volver al Índice]]
