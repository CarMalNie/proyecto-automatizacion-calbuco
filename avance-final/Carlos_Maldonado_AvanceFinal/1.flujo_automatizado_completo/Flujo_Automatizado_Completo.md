# 1. Flujo de automatización completo

Workflows publicados en n8n:

| Workflow | Nodos | Estado | Rol |
|---|---|---|---|
| `Calbuco - Flujo Final` | 57 | activo | Flujo principal: entrada Gmail, validaciones, extracción, compuertas, persistencia, notificación y ruta de error. |
| `Respuesta Finanzas` | 34 | activo | Subflujo de la respuesta de la Jefatura de Finanzas (segundo agente). |
| `Notificar` | 14 | activo | Plantillas de correo: `aviso_finanzas`, `acuse_aprobado`, `acuse_rechazado`, `solicitud_reenvio`. |
| `Guardar documento` | 5 | activo | Upsert en `documentos`, vínculo de logs y log `estado_decidido`. |
| `Crear ticket` | 5 | activo | INSERT en `tickets`, envía el ticket y marca `message_id`. |
| `Enviar ticket` | 3 | activo | Gmail del ticket al Analista de Adquisiciones. |
| `Registrar log` | 2 | activo | INSERT en `registro_logs` (`solicitud_id`, `evento`, `detalle`, `ejecucion_id`). |
| `Buscar normativa` | 6 | activo | Búsqueda vectorial sobre `conocimiento_calbuco`; usado como tool por el segundo agente. |
| `Calbuco - Buscar Proveedor (subflujo tool)` | 4 | activo | Tool del Agente Extractor (`buscar_proveedor`): consulta el padrón de proveedores. |
| `Calbuco - Error Workflow` | 3 | activo | `Error Trigger` → Code `Clasificar error` → `Registrar log` (`error_flujo`). |
| `Calbuco - Carga de base de conocimiento` | 5 | inactivo | Cargador de las políticas (no es parte del flujo). |

## Recorrido del camino principal

1. **Entrada.** `Gmail Trigger` (filtro `q` con `$env.MAIL_ANALISTA`, `in:anywhere -in:trash`) → `Mark a message as read`
   en paralelo → `¿Es respuesta de Finanzas?` (asunto con `[Aviso Finanzas]`): verdadero → `Respuesta Finanzas`;
   falso → `¿El correo trae adjunto?`.
2. **Sin adjunto.** Rama `Sin documento`: `Guardar documento (Sin documento)` → `Crear ticket (Sin documento)`
   (`Contingencia` · `Adquisiciones` · `sin_documento`).
3. **Folio y duplicado.** `Extract from File` → `Generar folio` (`nextval('documentos_folio_seq')`, formato
   `DOC-xxxx`) → `Referencia` → `¿Ya existe?` (por `mensaje_id`): un duplicado es un no-op, solo deja el log
   `validacion_duplicado`, sin correo ni ticket.
4. **Extracción.** `Entrada` → `Registrar log (recibido)` (`documento_recibido`) → `Agente Extractor`
   (`gemini-3.1-flash-lite`; herramientas `consultar_proveedor` = GET al ERP y `buscar_proveedor` = toolWorkflow) →
   `Normalizador` → `Registrar log (proveedor)` (`consulta_proveedor`).
5. **Compuertas.** `Proveedor no vigente` (`motivo_codigo` `proveedor_no_verificado`), `Faltan datos` → plantilla
   `solicitud_reenvio` (`[Solicitud Reenvio] DOC-xxxx`), `No se pudo interpretar`, `Documento vacío`,
   `Sobre el Umbral` (más de **$500.000** → `Pendiente` y aviso a la Jefatura; el borde se aprueba) y `Es un reclamo`.
6. **Persistencia.** `Guardar documento` (`Upsert documento` por `mensaje_id`, `Vincular logs`, `Registrar estado`),
   `Crear ticket` + `Enviar ticket`, y `Registrar log` tras cada paso trazado.
7. **Notificación.** `Notificar` con Switch por plantilla → Code que arma asunto y cuerpo → Gmail Send. El correo al
   proveedor usa su propia paleta («recibido y Aprobado», «recibido en revisión», «recibido y Rechazado» + motivo);
   los estados internos (`Aprobado` / `Pendiente` / `Contingencia`) y `politica_citada` no salen en el correo.

## Respuesta de la Jefatura — Caso B «Seguimiento de aprobaciones pendientes» (subflujo `Respuesta Finanzas`)

- `Correo` → `Guarda responsable` (guarda determinista: igualdad exacta de correo, rol `Jefatura de Finanzas`,
  `vigente = true`, identificador `JEF-###`; no la decide el LLM) → `¿Remitente autorizado?`.
- `Agente Finanzas` (`gemini-3.1-flash-lite` + tool `Buscar normativa`; contrato de salida `estado`, `motivo`,
  `politica_citada`). Verifica la identidad (nombre y/o código `JEF-###`) en el texto nuevo del cuerpo o firma y la
  coherencia contra POL-01…POL-07 (POL-05 autoridad, POL-06 criterios, POL-07 formato).
- `Leer dictamen` → `Aplicar dictamen`: INSERT en `respuestas_finanzas`, UPDATE en `documentos` (`estado`,
  `motivo_derivacion`, `derivado_a`, `derivado_en`, `politica_citada`, `respuesta_finanzas`,
  `respuesta_finanzas_en`, `reintentos_respuesta`, `reenvio_remitente_en`), log y `Notificar`
  (`acuse_aprobado` / `acuse_rechazado`).
- **Respuesta inválida** (remitente no verificable o cuerpo sin decisión clara): el documento queda `Pendiente`, se
  registra `respuesta_invalida` y se reenvía el aviso con asunto `[REINTENTO n] [Aviso Finanzas] DOC-xxxx`
  (`reintentos_respuesta` 0→1→2). Al **tercer intento inválido** no se reenvía más: `Contingencia` ·
  `Adquisiciones` + ticket (`respuesta_invalida` o `remitente_no_autorizado_sin_confirmacion`).
- El Error Workflow queda asignado solo a `Calbuco - Flujo Final`; en `Respuesta Finanzas` está `- No Workflow -`
  para no duplicar el log (el error del subflujo propaga el mensaje al principal).

**Doble filtro del responsable (monto > $500.000).** Para aprobar o rechazar un documento sobre el umbral, el
responsable tiene que ser legítimo y verificado: primero la guarda determinista contra `responsables` (correo
exacto, nombre y apellido, código `JEF-###`, rol `Jefatura de Finanzas`, `vigente = true`); después el
`Agente Finanzas` verifica en el cuerpo/firma la identidad y contrasta la coherencia con la normativa (POL-05
autoridad, POL-06 criterios, POL-07 formato). Los dos filtros se respaldan mutuamente para que una base de
conocimiento desactualizada o una modificación de la base no habiliten una decisión inválida; el flujo verifica
antes de que el agente decida, para no aprobar documentos que luego deriven en un pago o en un registro contable
incorrecto.

## Ruta de error

- `Agente Extractor` y `Agente Finanzas`: `Retry On Fail` 3 intentos × 1000 ms y `On Error: Continue using error
  output`.
- Flujo principal: Set `Servicio IA no disponible` → `Guardar documento (Servicio IA no disponible)` →
  `Crear ticket (Servicio IA no disponible)` (motivo `modelo_no_disponible`) → `Registrar log (error_modelo)`.
- `Respuesta Finanzas`: Set `Servicio IA no disponible (Finanzas)` → `Contingencia modelo no disponible` →
  `Crear ticket (modelo_no_disponible)` → `Registrar log (error_modelo)`.
- `Fuera de estado`: `Stop and Error` con `[DOC-xxxx]` en el mensaje.
- `Calbuco - Error Workflow`: clasifica la falla en **transitoria**, **datos** o **negocio** y la escribe en
  `registro_logs` con el caso recuperado.

## Datos y conocimiento

- Base relacional `calbuco` (contenedor `postgres`): `proveedores`, `documentos`, `responsables`,
  `respuestas_finanzas`, `tickets`, `registro_logs`. Scripts en `schema/`: `schema.sql` (consolidado),
  `03_esquema_avance_final.sql` (incremental) y `01_conocimiento_calbuco.sql` (base vectorial).
- Almacén vectorial `calbuco` (contenedor `pgvector`): `conocimiento_calbuco` con `vector(768)`, distancia coseno
  `<=>` y `LIMIT 1`; 7 filas (POL-01…POL-07). Subflujo `Buscar normativa`: `Trigger` →
  `HTTP Request Embedding` (`gemini-embedding-001`) → `Similitud` → `¿Normativa cercana?` (umbral **0,38**) →
  `Sin normativa` / `Normativa` (`politica`, `texto`, `origen`, `distancia`).
- Correos configurables por entorno: `$env.MAIL_ANALISTA` (filtro del trigger y destinatario del ticket) y
  `$env.MAIL_FINANZAS` (aviso a la Jefatura).
- Sin secretos en los nodos: credenciales por nombre (`Gmail OAuth2 API`, `Calbuco Padrón`, Postgres relacional y
  vectorial, `API Lab Calbuco`).

## Archivos de esta carpeta

- `flujos n8n/` — JSON exportados de n8n (sin claves; las credenciales viajan por nombre):
  `01_flujo_principal.json`, `02_respuesta_jefatura_finanzas.json`, `03_notificaciones.json`,
  `04_guardar_documento.json`, `05_crear_ticket.json`, `06_enviar_ticket.json`, `07_registrar_log.json`,
  `08_buscar_normativa.json`, `09_buscar_proveedor_tool.json`, `10_error_workflow.json` y
  `11_cargar_base_conocimiento.json`.
- `compose.yaml`, `compose.pgvector.yaml` y `compose.tunel.yaml` — servicios del laboratorio: `postgres`, `n8n`,
  `api-lab` y `adminer`; overlay `pgvector` (almacén vectorial, puerto 15432) y overlay del túnel con
  `URL_PUBLICA`. El `LAB_API_KEY` se lee de entorno (`${LAB_API_KEY}`).
- `.env.ejemplo` — variables de entorno de ejemplo: `POSTGRES_PASSWORD`, `LAB_API_KEY`, `MAIL_ANALISTA`,
  `MAIL_FINANZAS` y, opcionalmente, `URL_PUBLICA`.
- `schema/schema.sql` — base relacional `calbuco` (6 tablas y semillas);
  `schema/03_esquema_avance_final.sql` (incremental) y `schema/01_conocimiento_calbuco.sql` (base vectorial).

## Puesta en marcha

El paso a paso para levantar el proyecto en otra máquina (compose, bases de datos, credenciales,
variables de entorno y los tres buzones de correo) está en el [README del Avance Final](../README.md#instalación-y-ejecución-en-otra-máquina).
