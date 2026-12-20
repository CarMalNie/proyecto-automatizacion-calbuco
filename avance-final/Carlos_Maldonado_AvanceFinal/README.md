# Avance Final — Proyecto Calbuco (Distribuidora Calbuco SpA)

Automatización en n8n del seguimiento de aprobaciones de documentos de proveedores. El flujo recibe en el buzón
del Analista de Adquisiciones (Gmail) tanto los documentos de proveedores como las respuestas de la Jefatura de
Finanzas; extrae los datos con un agente, consulta el padrón de proveedores por API y decide por reglas —umbral de
**$500.000** (el borde se aprueba) y vigencia del proveedor—. Persiste en PostgreSQL, avisa al proveedor y a la
Jefatura de Finanzas, interpreta la respuesta de la Jefatura con un segundo agente apoyado en la base de
conocimiento y deriva al Analista de Adquisiciones con un ticket cuando el caso requiere una decisión humana. La
ruta de error cubre tres categorías (transitoria, datos, negocio) con un Error Workflow propio.

## Contenido del repositorio

| Carpeta | Qué contiene |
|---|---|
| [1.flujo_automatizado_completo](1.flujo_automatizado_completo/Flujo_Automatizado_Completo.md) | Workflow principal `Calbuco - Flujo Final` (57 nodos), sus subflujos, la ruta de error, los JSON en [flujos n8n/](1.flujo_automatizado_completo/Flujo_Automatizado_Completo.md) y lo necesario para ejecutarlo en otra máquina (`compose.yaml`, `.env.ejemplo`, `schema.sql`). |
| [2.documentacion_tecnica](2.documentacion_tecnica/Documentacion_Tecnica_Calbuco.md) | Documento técnico en la plantilla `Plantilla_Diseno_Tecnico_y_Viabilidad` y los 4 diagramas en [diagramas/](2.documentacion_tecnica/diagramas/Diagramas.md). |
| [3.pruebas_ejecucion_flujo](3.pruebas_ejecucion_flujo/Pruebas_Ejecucion_Flujo.md) | Registro de pruebas: 5 funcionales (N° 1–4 y 7) y 3 de error (N° 5, 6 y 8), esperado antes / obtenido. |
| [4.backlog_16_componentes](4.backlog_16_componentes/Backlog_16_Componentes.md) | Backlog de los 16 componentes mínimos con el estado real de cada uno. |
| [5.presentacion](5.presentacion/Presentacion.md) | Presentación HTML/CSS/JS + imágenes, [video de la demo](https://drive.google.com/drive/folders/1xK7LE7Q6jiQ-AIAlaHefi5i8xcpsJLrI) en Drive, retrospectiva y roadmap. |
| [6.anexo](6.anexo/Anexo.md) | 40 pruebas de calibración del RAG, iteración del prompt del `Agente Finanzas` y el texto íntegro del prompt vigente (System Message y User Message). |

Todo el proyecto vive en este repositorio. Lo único que se aloja fuera es el **video de la presentación**, en
Drive: [carpeta del video de la demo](https://drive.google.com/drive/folders/1xK7LE7Q6jiQ-AIAlaHefi5i8xcpsJLrI) (enlazado también desde [`5.presentacion/`](5.presentacion/Presentacion.md)).

## La solución construida

- Workflows publicados: `Calbuco - Flujo Final` (57 nodos) y los subflujos `Respuesta Finanzas` (34),
  `Notificar` (14), `Guardar documento` (5), `Crear ticket` (5), `Enviar ticket` (3), `Registrar log` (2),
  `Buscar normativa` (6), `Calbuco - Buscar Proveedor (subflujo tool)` (4) y `Calbuco - Error Workflow` (3).
  `Calbuco - Carga de base de conocimiento` es el cargador de políticas (inactivo).
- Base relacional `calbuco` (contenedor `postgres`): `proveedores`, `documentos`, `responsables`,
  `respuestas_finanzas`, `tickets`, `registro_logs`; `schema.sql` consolidado.
- Almacén vectorial `calbuco` (contenedor `pgvector`): `conocimiento_calbuco` con 7 filas (POL-01…POL-07);
  umbral de `Buscar normativa` en **0,38** tras 40 pruebas.
- Guarda determinista de remitente contra `responsables` (identificador `JEF-###`), hasta 2 reenvíos
  `[REINTENTO n]` y ticket al Analista en el tercer intento inválido.
- Ruta de error: `Retry On Fail` 3×1000 ms + `On Error` en `Agente Extractor` y `Agente Finanzas`,
  `Servicio IA no disponible`, `Fuera de estado` (`Stop and Error`) y Error Workflow con 3 categorías.

## Instalación y ejecución en otra máquina

Todo el paso a paso se ejecuta desde la carpeta `1.flujo_automatizado_completo/` (donde están los compose, el
`schema/` y los JSON de `flujos n8n/`):

```bash
cd 1.flujo_automatizado_completo
```

1. Copiar `.env.ejemplo` a `.env` y completar `POSTGRES_PASSWORD`, `LAB_API_KEY`, `MAIL_ANALISTA`,
   `MAIL_FINANZAS` (y `URL_PUBLICA` si se usa el túnel).
2. Levantar los servicios: `docker compose -f compose.yaml -f compose.pgvector.yaml up -d` (agregar
   `-f compose.tunel.yaml` para el túnel).
3. Cargar las bases:
   - En el servicio `postgres`: crear la base `calbuco` (el contenedor solo crea la base `n8n`) y ejecutar
     `schema/schema.sql` en ella:
     `docker compose exec postgres psql -U n8n -d postgres -c "CREATE DATABASE calbuco;"` y luego
     `docker compose exec -T postgres psql -U n8n -d calbuco < schema/schema.sql`.
   - En el servicio `pgvector`, base `calbuco`: ejecutar `schema/01_conocimiento_calbuco.sql` y cargar las
     políticas POL-01…POL-07 con el workflow `Calbuco - Carga de base de conocimiento` (inactivo).
   - `schema/03_esquema_avance_final.sql` es el incremental del laboratorio.
   - Actualizar en `responsables` la fila de la Jefatura de Finanzas con el correo real (el seed trae
     `jefatura.finanzas@ejemplo.cl`, `JEF-000`): `correo` igual a `MAIL_FINANZAS`, `rol = 'Jefatura de Finanzas'`,
     `vigente = true`, `identificador = 'JEF-###'`.
4. Importar en n8n los JSON de `flujos n8n/` (Workflows → Import from File) y crear las credenciales con estos
   nombres (los nodos las referencian por nombre):
   - `Gmail OAuth2 API (Analista)` — cuenta Gmail del Analista (lectura y envío).
   - `Google Drive OAuth2 API (Analista)` — misma cuenta del Analista con Google Drive habilitado (subida y descarga
     del PDF).
   - `Google Gemini(PaLM) Api account` — API key de Google Gemini (modelo y embeddings).
   - `Calbuco Padrón` — Postgres `postgres`, base `calbuco`, usuario `n8n` y la clave de `POSTGRES_PASSWORD`.
   - `Postgres Vectorial` — Postgres `pgvector`, base `calbuco`, usuario `n8n` y la clave de `POSTGRES_PASSWORD`.
   - `LAB_API_KEY` no es credencial de n8n: la usa el tool `consultar_proveedor` desde `$env.LAB_API_KEY`.
5. En `Upload file` (flujo principal) reemplazar la URL de la carpeta de Drive
   (`https://drive.google.com/drive/u/0/folders/1XO9TS1LLsT-OH06M9IA_Oj00BiE9HqP7`) por una carpeta propia de
   Drive; el subflujo `Notificar` descarga el PDF desde el `documento_ref` que guardó ese nodo.
6. Publicar/activar los workflows y asignar `Calbuco - Error Workflow` a `Calbuco - Flujo Final`; el cargador
   `Calbuco - Carga de base de conocimiento` queda inactivo.
7. Probar con un correo al buzón del Analista (ver
   `../3.pruebas_ejecucion_flujo/Pruebas_Ejecucion_Flujo.md`).

### Verificación de esta sección

La secuencia de instalación se recorrió el 20-12-2026 contra el contenido del repositorio (qué archivo nombra cada
paso, variables del `compose.yaml`, nombres de credencial de los JSON exportados, tablas y seed de `schema/schema.sql`,
y el corpus del cargador de políticas). La revisión la hizo el asistente de IA que acompañó la construcción del
proyecto; no es una revisión independiente de un tercero.

Hallazgo y ajuste: el archivo de ejemplo de entorno no traía `LAB_API_KEY`, que piden el paso 1 y el `compose.yaml`;
se agregó la variable con su marcador (`LAB_API_KEY=<CLAVE_API_LAB>`) y quedó alineado con el paso 1 y con
`Flujo_Automatizado_Completo.md`. Sin otros faltantes: los servicios `postgres`, `n8n`, `api-lab` y `pgvector` de
los compose; `schema/schema.sql` contiene las seis tablas, sus `CHECK` y el seed de `responsables` (`JEF-000`, correo
de ejemplo que el paso 3 manda reemplazar); el cargador `Calbuco - Carga de base de conocimiento` lleva las siete POL
en el nodo `Documentos` (POL-05 v2) y el embeddings de 768 dimensiones; los cinco nombres de credencial del paso 4
son los que referencian los JSON; y `Upload file` apunta a una carpeta de Drive de ejemplo que el paso 5 manda
reemplazar.

### Los tres buzones de correo (roles)

| Rol | Variable | Qué hace |
|---|---|---|
| Analista de Adquisiciones | `MAIL_ANALISTA` | Buzón que n8n lee (`Gmail Trigger`) y desde el que envía acuses, avisos y tickets (`Gmail OAuth2 API (Analista)` y `Google Drive OAuth2 API (Analista)`). |
| Jefatura de Finanzas | `MAIL_FINANZAS` | Recibe el aviso `[Aviso Finanzas]` y responde en el hilo; debe estar en `responsables` (correo exacto, rol `Jefatura de Finanzas`, `vigente = true`, `JEF-###`). Sin credencial en n8n. |
| Proveedor | — | Tercer buzón (cualquiera, distinto del Analista) que envía las facturas al Analista. No lleva variable de entorno: el flujo toma el remitente del correo recibido (`remitente`) y responde a esa dirección. |

**Límites declarados**: modelo de IA de la capa gratuita — **Gemini 3.1 Flash Lite** (cuota y límite de tasa:
429/503, sin SLA, latencia variable) — mitigado con `Retry On Fail` 3×1000 ms y la ruta `Servicio IA no
disponible` → ticket `modelo_no_disponible` + log `error_modelo`; acuse al proveedor en `Contingencia` por
respuesta inválida o remitente no autorizado (hoy solo ticket); una persona por correo en `responsables`; supuesto
de un adjunto por correo (`attachment_0`) y de buzón del Analista exclusivo para documentos comerciales;
sincronización paginada del padrón ERP; falsos positivos de contenido del RAG; respuesta de Finanzas con
`[Aviso Finanzas]` sin folio ni hilo coincidente → `Fuera de estado`.

No hay credenciales ni claves en el repositorio: los workflows referencian las credenciales por nombre y los correos
se configuran con variables de entorno (`$env.MAIL_ANALISTA`, `$env.MAIL_FINANZAS`).
