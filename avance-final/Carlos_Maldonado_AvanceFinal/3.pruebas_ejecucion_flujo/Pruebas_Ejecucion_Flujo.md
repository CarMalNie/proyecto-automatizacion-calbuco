# 3. Pruebas de ejecución del flujo

Registro de pruebas del Avance Final: **5 pruebas funcionales** (N° 1–4 y 7) y **3 casos de error** (N° 5, 6 y 8),
que cubren las tres categorías de falla —datos, negocio y transitoria—. Cada fila registra la descripción del caso,
el resultado esperado y el resultado obtenido.

| N° | Prueba | Descripción | Resultado esperado | Resultado obtenido | Análisis/Conclusión |
|---|---|---|---|---|---|
| 1 | Funcional: Camino principal (< $500.000) | Factura por debajo del umbral de $500.000, de proveedor vigente y con todos los datos: se aprueba automáticamente y se avisa al proveedor. | Datos extraídos: Factura · 184.500 · 07-12-2026 · 79.555.111-6. Estado Aprobado · destino Area de Finanzas; acuse `[Documento Aprobado] DOC-xxxx` al proveedor. | DOC-0002, DOC-0003 y DOC-0005: Factura · 184.500 · 2026-12-07 · 79.555.111-6 → Aprobado · Area de Finanzas; acuse al proveedor. | Coincide. Camino principal verificado. |
| 2 | Funcional: Sobre el umbral con respuesta válida | Factura sobre $500.000: queda Pendiente, se avisa a la Jefatura de Finanzas y con una respuesta válida y firmada (nombre empleador responsable + código empleador finanzas JEF-001) se aprueba. | Datos extraídos: Factura · 755.700 · 16-12-2026 · 79.555.111-6. Estado Pendiente (`monto_sobre_umbral`); aviso `[Aviso Finanzas]` a la Jefatura con PDF adjunto; respuesta válida → Aprobado · Area de Finanzas · POL-06 · log `respuesta_finanzas`; acuse `[Documento Aprobado]` al proveedor. | DOC-0009: Factura · 755.700 · 2026-12-16 · 79.555.111-6 → Pendiente → respuesta válida → Aprobado · Area de Finanzas · POL-06; acuse enviado. DOC-0008 mismo camino (POL-05). | Coincide. Camino sobre el umbral completo verificado. |
| 3 | Funcional: Respuesta inválida — reintentos y Contingencia | Respuesta de la Jefatura inválida (sin firma o ambigua) → reintentos `[REINTENTO n]`; a la tercera inválida pasa a Contingencia + Adquisiciones + ticket. | Respuesta 1/Respuesta 2 → estado Pendiente, log `reenvio_enviado` (reintento 1 y 2) y correo `[REINTENTO n] [Aviso Finanzas]`; respuesta 3 válida → Aprobado + acuse; 3.ª inválida → Contingencia · Adquisiciones · ticket `respuesta_invalida` · logs `derivado_adquisiciones` y `ticket_enviado`. | DOC-0011: respuesta 1 sin firma → Pendiente POL-05 (reintento 1); respuesta 2 ambigua → Pendiente POL-06 (reintento 2); respuesta 3 válida → Aprobado POL-06. DOC-0012: 3 respuestas inválidas → Contingencia · Adquisiciones · ticket 002 (`respuesta_invalida`). | Coincide. Prueba válida con el prompt ajustado: respuesta sin firma → Pendiente / POL-05; respuesta ambigua → Pendiente / POL-06; respuesta válida → Aprobado / POL-06; tercer intento inválido → Contingencia + Adquisiciones + ticket 002. |
| 4 | Funcional: Duplicado | Reentrega del mismo correo (mismo `mensaje_id`): no se crea documento nuevo y queda el log de validación de duplicado. | Sin fila nueva en `documentos`; log `validacion_duplicado` con el folio nuevo (DOC-0004). | Reentrega del mismo correo: sin fila nueva; queda la validación de duplicado (folio nuevo DOC-0004). | Coincide. |
| 5 | Error de datos: Sin adjunto | Correo sin documento adjunto: deriva al Analista con ticket, sin reintentar. | Contingencia · Adquisiciones · motivo `sin_documento`; ticket 001; logs `estado_decidido` y `ticket_enviado`; correo `[TICKET 001] DOC-0006` al Analista. | DOC-0006: Contingencia · Adquisiciones · `sin_documento`; ticket 001 al Analista. | Coincide. Categoría datos cubierta. |
| 6 | Error de negocio: Respuesta sobre documento no Pendiente | Respuesta de la Jefatura sobre un documento que ya no está Pendiente: Stop and Error y registro en el Error Workflow. | Stop and Error con `[DOC-0011] estado Aprobado`; el Error Workflow clasifica la falla como negocio y registra `error_flujo` en `registro_logs`. | Respuesta extra sobre DOC-0011 (ya Aprobado) → Stop and Error → Error Workflow → `error_flujo` (negocio). | Coincide. Categoría negocio cubierta. |
| 7 | Funcional: Caso límite ($500.000 / $500.001) | Monto exactamente en el umbral: $500.000 se aprueba; $500.001 pasa a Pendiente. | $500.000 → Aprobado automático; $500.001 → Pendiente con motivo `monto_sobre_umbral` y aviso a la Jefatura. | DOC-0015: Factura · 500.000 · 2026-12-19 · 79.555.111-6 → Aprobado · Area de Finanzas. DOC-0016: Factura · 500.001 → Pendiente · Jefatura de Finanzas · `monto_sobre_umbral`; aviso enviado. | Coincide. Prueba límite cumplida. |
| 8 | Error transitorio: Gemini 4xx/5xx | Falla del modelo Gemini (4xx/5xx) en `Agente Extractor` y `Agente Finanzas`: reintentos y derivación al Analista. | 3 reintentos × 1000 ms; salida de error → Contingencia · Adquisiciones · `modelo_no_disponible`; ticket `modelo_no_disponible`; log `error_modelo`. | `Agente Extractor`: DOC-0013 → Contingencia · Adquisiciones · `modelo_no_disponible`; ticket. `Agente Finanzas`: DOC-0014 → Contingencia · Adquisiciones · `modelo_no_disponible`; ticket. | Coincide. Categoría transitoria cubierta en los dos agentes. |

Las 40 pruebas de calibración del RAG (umbral de `Buscar normativa`) están en el
[anexo](../6.anexo/Anexo.md).

## Vigencia

Declaración de vigencia de la planilla (su hoja «Vigencia 20-12-2026», que no forma parte del repositorio) transcripta
a este registro: las ocho pruebas se confirman vigentes el 20-12-2026 contra la instancia actual.

| N.º | Prueba | Confirmada vigente | Fecha de re-ejecución |
|---|---|---|---|
| 1 | Funcional: camino principal (< $500.000) | Sí | 20-12-2026 |
| 2 | Funcional: sobre el umbral con respuesta válida | Sí | 20-12-2026 |
| 3 | Funcional: respuesta inválida — reintentos y Contingencia | Sí | 20-12-2026 |
| 4 | Funcional: duplicado | Sí | 20-12-2026 |
| 5 | Error de datos: sin adjunto | Sí | 20-12-2026 |
| 6 | Error de negocio: respuesta sobre documento no Pendiente | Sí | 20-12-2026 |
| 7 | Funcional: caso límite ($500.000 / $500.001) | Sí | 20-12-2026 |
| 8 | Error transitorio: Gemini 4xx/5xx | Sí | 20-12-2026 |
