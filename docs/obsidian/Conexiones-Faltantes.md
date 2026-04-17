# Conexiones Faltantes y Bypasses Técnicos (Ecosistema Total)

## 1. Mantenimiento y Técnico
*   **Firma Digital (`DigitalSignatureScreen.dart`)**: Captura bytes pero no los sube al servidor (Simulación activa).
*   **Finalización de Visita**: El botón de cierre manual es temporal; debe conectarse al endpoint `/v1/visits/finalize`.
*   **Reportes de Mantenimiento**: Los formularios de `MaintenanceReportScreen` y `RepairReportScreen` necesitan conectar sus botones de "Guardar" con el API para persistir los estados de las piezas.

## 2. Logística y Transportista
*   **Indicadores de Turno**: Los campos de "Kilómetros recorridos" y "Entregas realizadas" en el `DriverDashboardScreen` están hardcodeados en el UI.
*   **Validación de Carga**: El flujo de escaneo NFC para el transportista debe diferenciar entre "Validación de Salida" y "Prueba de Entrega" (POD).
*   **Estado del Vehículo**: El checklist de `CarrierTruckScreen` debe persistir el estado del camión antes de iniciar la ruta.

## 3. Minorista (Cliente Final)
*   **Estado de Cuenta Financial**: La deuda pendiente y facturas en `AccountStatementScreen` son datos de ejemplo. Falta conexión con el ERP/Core financiero de FrioCheck.
*   **Mis Máquinas del Local**: Si bien la API trae la lista, la telemetría en tiempo real (temperatura actual) no está conectada al flujo de IoT.
*   **Solicitud de Vendedor/Soporte**: Estos botones deben disparar notificaciones push o webhooks hacia el sistema de despacho.

## 4. Flujo de Autenticación y Soporte
*   **Recuperación de Clave**: `RecoveryRequestScreen` requiere integración con un servicio de mailer (SendGrid/SMTP) vía el backend.
*   **Centro de Soporte**: El envío de "Tickets de Problema" de la App debe mapearse al endpoint `POST /v1/support-tickets`.

## 5. Infraestructura Global
*   **Modo Offline (Crucial)**: Sin persistencia local (`Hive`/`Sqflite`), el 100% de la operatividad de los 4 roles se pierde al entrar en cámaras de frío o zonas rurales.
*   **Notificaciones en Tiempo Real (FCM)**: Necesario para asignar rutas dinámicas a transportistas o alertar a minoristas sobre su pedido.

---
[[Project-Status-April-2026|Volver al Índice]]
