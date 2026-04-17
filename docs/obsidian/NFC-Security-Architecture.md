# Arquitectura de Seguridad NFC

## Resumen
Se ha implementado un sistema de validación de **Doble Factor Estricto** para garantizar que el técnico solo pueda acceder a los activos que tiene frente a él, eliminando el riesgo de errores de identificación o bypass mediante tags genéricos.

## Componentes Técnicos

### 1. Validación Cruzada (Double-Check)
En `NfcScanScreen.dart`, el proceso de validación ahora verifica dos condiciones obligatorias antes de permitir el ingreso:
- **UID Físico**: El ID único del chip NFC debe coincidir con el campo `nfcTagId` esperado del activo.
- **Machine ID**: El ID interno de la máquina (resuelto por el backend a partir del tag) debe coincidir con el `machineId` que el usuario seleccionó en la UI.

### 2. Motor de Lectura Dual (NDEF + UID)
Para maximizar la compatibilidad con diferentes tipos de tags:
1. **Intento NDEF**: Busca contenido estructurado (JSON). Si lo encuentra, extrae el campo `uid`.
2. **Fallback UID**: Si el tag está vacío o no es NDEF, el sistema lee el ID físico del chip mediante `scanNfc()`.

### 3. Limpieza de Hardware (ReaderMode)
Antes de cada intento de escaneo, se invoca `nfcRepo.cancelScan()`. Esto asegura que el `ReaderMode` de Android se reinicie, evitando que el sensor quede en un estado de "espera infinita" tras un error de lectura previo.

## Archivos Relacionados
- [[lib/features/nfc_scan/presentation/nfc_scan_screen.dart]]
- [[android/app/src/main/kotlin/com/example/horvex/MainActivity.kt]]

---
[[Project-Status-April-2026|Volver al Índice]]
