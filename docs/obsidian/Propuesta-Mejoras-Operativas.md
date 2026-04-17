# Propuesta de Mejoras Operativas: FrioCheck 2.0

Este documento desglosa las funcionalidades clave para potenciar la App, separadas por módulos y tareas accionables para facilitar su implementación secuencial.

---

## PARTE 1: Digitalización Total (Reportes PDF)
**Objetivo:** Eliminar el uso de papel y formalizar el servicio técnico y de transporte.

- [ ] **Integración de Motor PDF**: Añadir librería `pdf` y `printing` para generación de documentos en el dispositivo.
- [ ] **Diseño de Plantilla**: Crear el layout profesional con el logo de FrioCheck, datos del acta, firma digital y coordenadas GPS de la visita.
- [ ] **Flujo de Envío**: Implementar función de "Enviar Copia al Cliente" vía email automático tras finalizar la firma.
- [ ] **Historial de Reportes**: Permitir al Minorista descargar reportes PDF de visitas anteriores desde su sección de "Mis Máquinas".

---

## PARTE 2: Verificación Visual (Evidencia Fotográfica)
**Objetivo:** Proteger la responsabilidad civil de FrioCheck ante reclamos de daños.

- [ ] **Módulo de Captura**: Integrar `image_picker` en el flujo de inspección técnica y de entrega de logística.
- [ ] **Bitácora Visual**: Permitir capturar hasta 4 fotos (frente, laterales, motor) al retirar o entregar un activo.
- [ ] **Marcado de Agua**: Añadir fecha, hora y ID del activo directamente sobre la imagen capturada para validez técnica.
- [ ] **Compresión Dinámica**: Optimizar las fotos antes de la subida para no saturar el almacenamiento ni los datos del usuario.

---

## PARTE 3: Robustez en Terreno (Offline-First)
**Objetivo:** Garantizar el funcionamiento en cámaras de frío y zonas rurales sin señal.

- [ ] **Persistencia Local**: Implementar base de datos local (p. ej. `isar` o `hive`) para guardar transacciones NFC y firmas.
- [ ] **Cola de Sincronización (Queue)**: Crear un servicio de fondo que detecte conectividad y suba los datos pendientes automáticamente.
- [ ] **Indicador de Estado**: Añadir un ícono en la barra superior que muestre "Sincronizando..." o "Datos Pendientes" al usuario.
- [ ] **Caché de Mapas**: Permitir visualizar la ruta guardada previamente aunque se pierda el GPS/Internet momentáneamente.

---

## PARTE 4: Monitoreo y Experiencia (Logística Real-Time)
**Objetivo:** Mejorar la satisfacción del cliente minorista mediante transparencia informativa.

- [ ] **Notificaciones Push**: Implementar Firebase Cloud Messaging (FCM) para alertas de "Técnico en camino" o "Pedido Despachado".
- [ ] **Tracking para el Cliente**: Habilitar una vista de mapa para el Minorista donde vea la ubicación -en tiempo real- del transportista asignado.
- [ ] **Sistema de Alertas Críticas**: Notificar al Técnico si una máquina en su historial reporta temperaturas fuera de rango (IoT).

---

> [!TIP]
> **Prioridad Recomendada**: 
> 1. **Offline-First**: Es la necesidad técnica más urgente para los trabajadores de campo.
> 2. **Reportes PDF**: Es la funcionalidad que más valor comercial aporta de cara al cliente final.

---
[[Roadmap-Comercial-100|Volver al Roadmap Global]]
