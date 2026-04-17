# Inconsistencias y Duplicación de Código (Ecosistema Global)

## 1. Duplicación en Dashboards (Silos de Código)
Cada uno de los 4 roles (Vendedor, Minorista, Técnico, Transportista) implementa su propio sistema de pestañas (`BottomNavigationBar`) e `IndexedStack` de forma independiente.
*   **Problema**: Cambiar un color de marca o un estilo de navegación requiere tocar 4 archivos distintos.
*   **Inconsistencia**: El dashboard del técnico usa `ConsumerStatefulWidget` mientras que el del minorista usa `StatefulWidget` común, fragmentando el uso de Riverpod.
*   **Solución**: Crear un `BaseDashboardWrapper` que gestione el `AppDrawer` y la navegación inferior de forma genérica.

## 2. Fragmentación en la Visualización de Mapas
Existen al menos 3 implementaciones de mapas:
1. `CustomerMapScreen` (Vendedor)
2. `TechnicianMapScreen` (Técnico)
3. `CarrierRouteScreen` (Transportista)
*   **Problema**: La lógica de `google_maps_flutter` para permisos de ubicación y carga de estilos se repite 3 veces.
*   **Solución**: Unificar en un `FrioCheckMapView` que reciba una lista de `MapMarker` genéricos.

## 3. Inconsistencias en Modelos de Datos y Roles
*   **Lenguaje de Roles**: El código alterna entre `DRIVER` / `TRANSPORTISTA` / `CARRIER` y `MINORISTA` / `RETAILER`.
    *   *Ubicación*: `LoginScreen.dart` y `app_router.dart` tienen mapeos "sucios" para manejar estas variaciones del backend.
*   **Formato de IDs**: El Transportista maneja `order_id`, el Técnico `ticket_id` y el Vendedor `visit_id`. Sin embargo, todos representan una "parada en ruta".
    *   **Solución**: Crear un modelo `RouteStop` común para los 3 perfiles de campo.

## 4. Redundancia en "Olvide Contraseña" y Soporte
Hay lógica de validación de emails y RUT duplicada entre `LoginScreen`, `RecoveryRequestScreen` y `SupportCenterScreen`.
*   **Solución**: Mover validadores a `lib/core/utils/validators.dart`.

---
[[Project-Status-April-2026|Volver al Índice]]
