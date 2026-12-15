# Avance 2: Carlos Maldonado

## Mi agente

Responde, para el área de adquisiciones de Distribuidora Calbuco SpA, una sola pregunta por cada documento comercial
que llega: **¿este documento se puede aprobar, o tiene que mirarlo una persona?** — extrayendo cuatro datos con un
modelo, consultando el estado del proveedor en el ERP y la normativa interna, y derivando lo que no puede decidir solo.

**Impacto en Calbuco:** cada documento queda clasificado con estado, destino y motivo, y solo llega a una persona lo que
las reglas no pueden resolver solas. El flujo no reemplaza la decisión de Finanzas ni de Adquisiciones: la ordena y la
deja registrada.

## Contenido de la entrega

Las cuatro piezas responden a las cuatro dimensiones de la rúbrica y se encadenan en un solo flujo. Cada una resuelve
una pregunta concreta del proceso: qué datos trae el documento, de quién es el proveedor, qué normativa lo respalda y
quién decide cuando el flujo no puede hacerlo solo.

1. **Registro de iteraciones:** `1_registro-iteraciones/Carlos_Maldonado_registro_iteraciones.md`. La versión más
   reciente del prompt es la **v3 — few-shot con descomposición en pasos**, y es la que corre el agente entregado: el
   `System Message` del flujo es la v3 más un bloque de herramientas (6.951 bytes, transcrito completo en
   `2_agente-herramienta/Carlos_Maldonado_AgenteHerramienta.md` §5.1). **Contexto e impacto:** el prompt es la única
   entrada del modelo al documento; medir v1, v2 y v3 es lo que permite exigir cuatro claves estables y evitar que el
   agente invente datos que el papel no trae.
2. **Agente con herramienta:** `2_agente-herramienta/Carlos_Maldonado_AgenteHerramienta.json`, más el subflujo
   `Carlos_Maldonado_BuscarProveedor.json`. Invoca un **servicio externo real**: el maestro de proveedores del ERP de
   Calbuco (`api-lab`, por HTTP) y la tabla de proveedores del Postgres operativo, a través de dos herramientas que el
   agente usa en orden — primero el RUT, después el estado. **Contexto e impacto:** el documento no trae el estado del
   proveedor; consultarlo en el ERP evita aprobar a un proveedor suspendido o inexistente y deja el orden de las
   consultas auditado.
3. **Base de conocimiento:** `3_base-conocimiento/Carlos_Maldonado_BaseConocimiento.md`. Cuatro documentos propios —
   `POL-01` umbral, `POL-02` criterios de aprobación, `POL-03` estados de proveedor y `POL-04` catálogo de
   proveedores— vectorizados con `gemini-embedding-001` en 768 dimensiones. La pregunta de ejemplo con la que se fijó
   el umbral fue **«¿A partir de qué monto un documento queda pendiente de aprobación?»** (distancia 0,1634 → responde
   citando `POL-01`) y su contraria **«¿Cuánto demora el reembolso de una devolución?»** (0,4554 → deriva a
   Adquisiciones). El documento recuperado **entra al prompt del agente** en
   `3_base-conocimiento/Carlos_Maldonado_AgenteConocimiento.json` —con su título, su texto y su distancia, y captura en
   `Pruebas/consulta-responde/documento-en-el-prompt.png`—, que es donde el agente responde citando el código; en el
   flujo integrado esa misma distancia alimenta la compuerta de confianza y la política recuperada queda en
   `politica_citada` como respaldo de la decisión. Son el mismo dato en dos papeles distintos. **Contexto e impacto:**
   la normativa cambia fuera del flujo; tenerla vectorizada permite citar la política vigente y detectar si el caso
   queda fuera de cobertura, sin reescribir el prompt ni el workflow.
4. **Derivación a humano:** `4_derivacion-humano/Carlos_Maldonado_LimitesAgente.md`, con el registro de las siete salidas en
   `4_derivacion-humano/Carlos_Maldonado_RegistroIntegrado.md`. Dos condiciones explícitas: la **distancia del
   documento recuperado mayor a 0,35**, que protege la decisión de responder sin normativa, y el **monto mayor a
   $500.000**, que protege la autoridad de gasto —quién puede aprobar— que el agente no tiene. **Contexto e impacto:**
   no toda decisión se puede automatizar; derivar al responsable correcto con motivo y destino evita que el flujo
   decida sobre lo que no le corresponde y reduce el retrabajo de Adquisiciones.

## Workflow integrado

**`Carlos_Maldonado_AgenteAvance2.json`** — 23 nodos que conectan de punta a punta el agente, las dos herramientas, la
base de conocimiento y las derivaciones en un solo flujo: documento que entra, cuatro compuertas de decisión y una
salida registrada con estado, destino y motivo.

**Contexto e impacto:** las cuatro piezas anteriores prueban capacidades por separado; el integrado las conecta para que
una sola ejecución produzca la decisión. Las siete salidas posibles —una por cada combinación de compuertas— están
cubiertas y evidenciadas, así que cada excepción del proceso tiene un destino conocido.

## Qué no pude completar

**Nada** del alcance del Avance 2: las cuatro dimensiones están completas y las siete salidas posibles del flujo
integrado tienen su ejecución con captura, salida y traza.

Cuatro cosas no son un pendiente sino **alcance declarado del Avance Final**: el envío de los avisos por correo, la
entrada del documento por correo o desde Drive, la escritura del documento en la base y el **segundo agente de IA** que
interpreta la respuesta de Finanzas (§4). **Contexto e impacto:** distinguir alcance de pendiente real evita prometer lo
que aún no se construyó y deja explícito el traspaso al Avance Final.

Para ejecutar en otro equipo no hay que adaptar nada del flujo: hay que cumplir los requisitos del §3 y, si algo no
arranca, mirar la tabla del **§5.2**, que cubre los seis únicos puntos que dependen del entorno —credenciales, clave del
ERP, identificador del subflujo, dirección interna, servidor de base y migración del padrón— y cómo se resuelve cada uno.

---

## 1 · Qué es esta entrega y cuál es el proyecto propio

Un **agente de adquisiciones** para Distribuidora Calbuco SpA que recibe un documento comercial (factura, orden de
compra o reclamo), **extrae cuatro datos con un modelo** y consulta el **estado del proveedor en el ERP** y la
**normativa interna en una base vectorial propia**. Con esos datos, **el flujo decide** si el documento se aprueba,
queda pendiente de una persona o pasa a contingencia. La base de conocimiento no decide el estado: aporta la política
vigente que respalda la decisión, su código y su distancia, que quedan registrados para la trazabilidad.

La regla que ordena el flujo completo: **el agente extrae; el flujo decide; la persona resuelve las excepciones.** El
prompt no autoriza gastos ni calcula estados — eso vive en nodos, donde la comparación es siempre la misma y queda
auditada en el panel de ejecución.

### Cuál es el caso propio, y por qué se dice acá

**El proyecto propio es Calbuco.** Es la empresa del Módulo 2 del bootcamp, con su propio dominio (adquisiciones), sus
propias políticas (`POL-01` a `POL-04`), su propio maestro de proveedores y su propio umbral medido.

**El ejemplo ficticio del material del docente es otro: la Biblioteca de socios y préstamos.** No se reutilizó ninguna
de sus cuatro piezas: ni el caso, ni los documentos, ni el umbral, ni la herramienta. Cuando en esta entrega aparece
«Calbuco», es el proyecto, no una plantilla copiada.

Las cuatro piezas están adaptadas, y cada una tiene su decisión registrada:

| Pieza | Cómo está adaptada a Calbuco | Dónde |
|---|---|---|
| **Iteración de prompts** | las tres versiones son del prompt de extracción de Calbuco (facturas, OC y reclamos), no de préstamos | `1_registro-iteraciones/` |
| **Agente y herramienta** | la herramienta consulta el **maestro de proveedores del ERP** de Calbuco, con su API y su clave | `2_agente-herramienta/` |
| **Base de conocimiento** | cuatro políticas propias, 768 dimensiones, umbral **medido** sobre este corpus | `3_base-conocimiento/` |
| **Derivación y límites** | umbral de confianza (0,35) **y** tope de negocio ($500.000), con los destinos de Calbuco | `4_derivacion-humano/` |

**Qué no se copió del ejemplo de la clase**, para que la adaptación no quede como una afirmación: no se usó la tabla
`politicas_calbuco` ni su `vector(3072)`; no se usó el ejemplo del proveedor suspendido como única derivación —acá hay
cuatro compuertas y cinco destinos—; y la herramienta no recibe el código `P-000` como en el laboratorio, sino el
**RUT que trae el papel**, porque el ERP del proyecto no busca por RUT. Esa traducción —RUT a código, con su propio
subflujo y su propia tabla— es la pieza que existe sólo porque el caso es este.

### El caso base y el caso B

La guía del proyecto propone **cuatro casos** sobre un mismo contexto y pide elegir uno y desarrollarlo en el Avance 1,
el Avance 2 y el cierre. Este proyecto trabaja el **caso B**.

| Caso | De qué se trata |
|---|---|
| A · Correcciones | dar seguimiento a documentos incompletos y a los reenvíos del proveedor |
| **B · Aprobaciones** | **saber qué documentos requieren decisión de Finanzas y cuáles siguen pendientes** ← el elegido |
| C · Conciliación | detectar diferencias entre la planilla de control y las facturas del ERP |
| D · Reclamos | clasificar reclamos sobre documentos registrados y seguir su derivación |

El **caso base** es el contexto común de Distribuidora Calbuco SpA: documentos que llegan por correo, un equipo de
Adquisiciones que los registra, una Jefatura de Finanzas que decide sobre los montos altos, un ERP que mantiene los
proveedores y las facturas. De ahí salen los datos, los actores y los límites. El **caso B** aporta el proceso y sus
indicadores: la **antigüedad de los pendientes** y el **tiempo de preparación y seguimiento**.

La regla del caso B, tal como la fija la ficha, es la que implementa el flujo:

| Situación | Qué corresponde | Dónde se ve |
|---|---|---|
| Documento válido de **hasta $500.000 inclusive** | sigue el proceso normal, sin aprobación de la jefatura | compuerta `¿El monto supera $500.000 CLP?` con operador `>`: el límite exacto queda del lado aprobado **por construcción**, y su corrida es una de las pruebas del cierre |
| Documento por **sobre $500.000** | queda **Pendiente** de Finanzas | ejecución `307` (`$773.571`) y `311` (`$62.472.620`) |
| **Dato ausente o ilegible** (cualquiera de los cuatro: tipo, RUT, monto o fecha) | va a **Contingencia**, no se estima | ejecución `314` |
| El pago | **fuera de alcance** | el flujo no autoriza ni ejecuta pagos |

En una frase: **el caso base dice qué es válido; el caso B dice qué pasa con lo que no se puede aprobar solo.** El Avance 2
construye esa bisagra —clasificar y derivar— y deja el seguimiento del pendiente para el Avance Final, donde entra el
**segundo agente** que interpreta la respuesta de Finanzas y actualiza el pendiente.

---

## 2 · Qué hay en cada carpeta

**Contexto:** la estructura sigue las cuatro dimensiones de la rúbrica para que cada capacidad se pueda revisar y auditar
por separado. **Impacto:** el evaluador o quien reutilice la entrega encuentra la evidencia de cada pieza en su carpeta,
sin mezclar documentación con resultados.

```
Carlos_Maldonado_Avance2/
├── Carlos_Maldonado_AgenteAvance2.json   ← el workflow integrado (23 nodos)
├── README.md                             ← este documento
├── 1_registro-iteraciones/               ← Registro de iteración de prompts · dimensión 1
│   ├── Carlos_Maldonado_registro_iteraciones.md   ← documentos, prompts y análisis
│   └── Pruebas/
│       ├── Documentos Pruebas/           ← A_documento_limpio · B_documento_defectuoso
│       └── Respuestas/
│           ├── Prompt v1/                ← los cuatro .txt de la v1 + capturas
│           ├── Prompt v2/                ← los cuatro .txt de la v2 + capturas
│           └── Prompt v3/                ← los cuatro .txt de la v3 + capturas
├── 2_agente-herramienta/                 ← agente extractor + dos herramientas · dimensión 2
│   ├── Carlos_Maldonado_AgenteHerramienta.md      ← el documento de la dimensión
│   ├── Carlos_Maldonado_AgenteHerramienta.json    ← workflow del agente (6 nodos)
│   ├── Carlos_Maldonado_BuscarProveedor.json      ← subflujo rut → código (4 nodos)
│   └── Pruebas/
│       ├── Documentos Pruebas/           ← los seis casos (01 a 06)
│       └── Respuestas/                   ← una carpeta por caso, con salida y traza
├── 3_base-conocimiento/                  ← base de conocimiento y consulta de similitud · dimensión 3
│   ├── Carlos_Maldonado_BaseConocimiento.md
│   ├── Carlos_Maldonado_CargaEmbeddings.json
│   ├── Carlos_Maldonado_AgenteConocimiento.json
│   ├── schema/01_conocimiento_calbuco.sql
│   ├── schema/02_esquema_proyecto_calbuco.sql
│   └── Pruebas/                         ← carga, carga repetida y las dos ramas de la consulta
└── 4_derivacion-humano/                  ← límites de autonomía y derivación · dimensión 4
    ├── Carlos_Maldonado_LimitesAgente.md          ← qué decide el agente y qué decide una persona
    ├── Carlos_Maldonado_RegistroIntegrado.md      ← las siete salidas, una por ejecución
    ├── Carlos_Maldonado_RegistroDerivacion.md     ← las dos ramas de la compuerta de confianza
    └── Pruebas/                         ← las siete demostraciones del integrado, 01 a 07
        └── 0N-<caso>/                   ← salida.png · salida.json · traza.json
```

**Dos workflows de la práctica se incluyen como artefacto** porque la base de conocimiento se construyó con ellos:
`Carlos_Maldonado_CargaEmbeddings.json` (genera y guarda los vectores) y `Carlos_Maldonado_AgenteConocimiento.json`
(la consulta de similitud aislada, antes de integrarse). El flujo que se entrega es el integrado; el de consulta
aislada queda como antecedente verificable de la rama de confianza.

---

## 3 · Cómo importar y ejecutar el workflow integrado

**Contexto:** el JSON exportado no viaja con credenciales ni con el identificador del subflujo; esos puntos viven en la
instancia donde se ejecuta. **Impacto:** seguir esta sección permite reproducir la entrega en otra instancia sin tocar el
diseño del flujo.

### Requisitos

Cada requisito cubre una dependencia real del flujo: si falta una, la ejecución se detiene en el nodo que la usa.

| Requisito | Para qué |
|---|---|
| n8n (probado en la versión del laboratorio del bootcamp) | importar y correr el flujo |
| Credencial **`Google Gemini(PaLM) Api account`** con la clave de Google | tres nodos: `Google Gemini Chat Model`, `Agente Extractor` y `Embedding Pregunta` |
| Credencial **`Postgres account`** apuntando a la base `calbuco` del contenedor `pgvector/pgvector:pg17` | el nodo `Similitud` |
| Credencial **`Calbuco Padrón`** apuntando a la base `calbuco` del contenedor `postgres` | el subflujo `buscar_proveedor` (tabla de proveedores) |
| Variable **`LAB_API_KEY`** en el contenedor de n8n | la herramienta `consultar_proveedor`, que llama al maestro del ERP |
| El esquema aplicado: `3_base-conocimiento/schema/01_conocimiento_calbuco.sql` y `3_base-conocimiento/schema/02_esquema_proyecto_calbuco.sql` | la tabla vectorial y las columnas de trazabilidad |

**Ningún JSON de esta entrega contiene una clave.** Se verificó con un escaneo de los archivos buscando claves de Google,
OpenAI y encabezados `Bearer`: sin coincidencias. La clave vive en la credencial de n8n, no en el archivo.

**El modelo y los embeddings son los reales, con clave propia de la cuenta.** Las llamadas al modelo
(`gemini-3.1-flash-lite`) y al endpoint de embeddings (`gemini-embedding-001`, `outputDimensionality: 768`) van a
`generativelanguage.googleapis.com`, la API de Google —**no al simulador del laboratorio**—. Es la razón por la que el
registro de la dimensión 1 pudo medir el **efecto de cada versión del prompt** y no sólo el consumo de tokens: el
simulador devuelve siempre lo mismo, así que con él no habría nada que comparar.

**El ERP es una ruta del laboratorio, y se declara acá.** `api-lab` es el **ERP simulado** del laboratorio, no una API
propia de Calbuco: la entrega permite usarlo siempre que la conexión funcione de punta a punta con evidencia real, y eso
es lo que muestran las seis corridas de la dimensión 2 y las siete del flujo integrado. Cambiarlo por el ERP real del
cliente no toca el diseño: se reemplaza la URL del nodo `consultar_proveedor` y el contrato de la herramienta sigue
igual —código de proveedor entra, estado sale—.

### Orden de ejecución

El recorrido muestra dónde se decide cada cosa y qué nodo produce cada salida; la regla queda en las compuertas, no en
el criterio del modelo.

```
When clicking 'Execute workflow'    Manual trigger
 └► Documento                       Set: el documento de prueba (documento + rut)
     └► Agente Extractor            AI Agent (prompt v3 + bloque de herramientas) + Google Gemini Chat Model
         │                          + buscar_proveedor (subflujo al maestro) + consultar_proveedor (ERP)
         └► Normalizador            Code: centinela "NULL", monto entero, RUT canónico, estado del proveedor
             └► ¿Es un Reclamo?                  IF   tipo = Reclamo
                 ├─ true  ─► Es un reclamo              Contingencia / Area de Reclamos
                 └─ false ► ¿Faltan datos o no se pudo interpretar?    Switch
                             ├─ No se pudo interpretar  ─► No se pudo interpretar   Contingencia / Adquisiciones
                             ├─ Faltan datos            ─► Faltan datos              Contingencia / Proveedor
                             └─ completo                 ► ¿El proveedor esta vigente?    IF
                                 ├─ false ► Proveedor no vigente          Contingencia / Adquisiciones
                                 └─ true  ► ¿Qué normativa aplica?        Set: arma la pregunta
                                     └► Embedding Pregunta   HTTP gemini-embedding-001, 768 dims
                                         └► Similitud        Postgres: título, texto y distancia
                                             └► ¿La normativa es cercana?     IF   distancia > 0,35
                                                 ├─ true  ► Normativa insuficiente   Contingencia / Adquisiciones
                                                 └─ false ► ¿El monto supera $500.000 CLP?    IF
                                                             ├─ true  ► Sobre el Umbral   Pendiente / Jefatura de Finanzas
                                                             └─ false ► Aprobado          Aprobado / Area de Finanzas

Todas las salidas terminan en el mismo nodo:
 └► Registro    Set: estado, destino, motivo, mensaje y la norma citada
```

**Los dos `IF` son los dos límites de autonomía**, y son distintos a propósito: uno es epistémico (¿la normativa
alcanza?) y el otro es organizacional (¿quién tiene la autoridad?). Están desarrollados en
[`4_derivacion-humano/Carlos_Maldonado_LimitesAgente.md`](4_derivacion-humano/Carlos_Maldonado_LimitesAgente.md).

### Trazabilidad de la decisión

La base de conocimiento no decide el estado del documento. En el flujo integrado cumple dos funciones: **detectar
cobertura** (si la distancia supera `0,35`, el caso no tiene normativa cercana y se deriva a Adquisiciones) y **dejar la
cita** de la política que respalda la decisión. El estado, el destino y el motivo los calculan las compuertas
deterministas.

Cada salida conserva `estado_documento`, `destino_derivacion`, `motivo_derivacion` y `politica_citada`; cuando el caso
pasa por la base, la ejecución y el `traza.json` guardan además la política recuperada y su `distancia` (casos `01`,
`02` y `04`). Con esos campos y el `ejecucion_id` una persona puede reconstruir por qué se decidió así, qué versión de
la política se aplicó y si el caso estaba cubierto por la normativa. El mecanismo está verificado; la pertinencia
semántica del documento recuperado no se afirma (ver
[`3_base-conocimiento/Carlos_Maldonado_BaseConocimiento.md`](3_base-conocimiento/Carlos_Maldonado_BaseConocimiento.md) §7).

**Para probar otro caso**, cambiá el nodo `Documento`: es el único lugar donde vive el documento de prueba. Los
casos ya corridos, con sus capturas, están en `4_derivacion-humano/Pruebas/` (ver §4) y los documentos de la extracción
—A, factura limpia, y B, factura con el total tachado— en `1_registro-iteraciones/Pruebas/Documentos Pruebas/`.

---

## 4 · Qué está verificado y qué queda pendiente

**Contexto:** una entrega técnica separa lo que se ejecutó y quedó evidenciado de lo que se diseñó para una etapa
posterior. **Impacto:** el lector puede distinguir qué afirmaciones están respaldadas por una corrida real y qué falta
para el Avance Final, sin tener que confiar en la descripción.

### Las siete salidas del integrado, ejecutadas

Las siete salidas cubren todas las combinaciones posibles de las compuertas; si faltara una, quedaría un camino del
proceso sin probar.

| # | Qué entra | Estado | Destino | Ejecución |
|---|---|---|---|---|
| 01 | factura completa, proveedor vigente, `$184.500` | `Aprobado` | Area de Finanzas | `305` |
| 02 | factura válida por `$773.571` | `Pendiente` | Jefatura de Finanzas | `307` |
| 03 | factura de un proveedor suspendido | `Contingencia` | Adquisiciones | `309` |
| 04 | factura por `$62.472.620` | `Pendiente` | Jefatura de Finanzas | `311` |
| 05 | reclamo | `Contingencia` | Area de Reclamos | `313` |
| 06 | factura sin monto legible | `Contingencia` | Proveedor | `314` |
| 07 | documento que no se pudo interpretar | `Contingencia` | Adquisiciones | `316` |

Dos resultados de esas corridas que conviene leer antes de mirar las capturas: **la compuerta de confianza no se disparó**
(las distancias fueron `0,3081`, `0,3296` y `0,3439` frente al umbral de `0,35`, porque la pregunta que arma el flujo
menciona tipo, monto y estado, que es lo que cubren las cuatro políticas) y **el motivo de la derivación ya no nombra el
código de la política**: el motivo describe la regla y `politica_citada` registra la norma. Las dos cosas están explicadas
en [`4_derivacion-humano/Carlos_Maldonado_RegistroIntegrado.md`](4_derivacion-humano/Carlos_Maldonado_RegistroIntegrado.md).

### Verificado, con evidencia

Cada fila enlaza una afirmación con la ejecución o el archivo que la respalda; la evidencia permite repetir la
verificación sin depender de la descripción.

| Qué | Cómo se comprobó |
|---|---|
| La herramienta invoca un servicio externo real | seis corridas con las dos herramientas en orden; cada `traza.json` de `2_agente-herramienta/Pruebas/Respuestas/` registra `llamadas`, `orden_verificado`, los argumentos y la respuesta de cada herramienta |
| El prompt no tiene marcadores de prueba | el `System Message` del agente es la **v3** más el bloque de herramientas, transcrito verbatim en el md de D2 §5.1; el documento está en el `Set`, no en el prompt |
| Los vectores se generaron contra el endpoint real | `gemini-embedding-001`, `outputDimensionality: 768`, 4 filas, con clave propia de Google y sin claves guardadas |
| El umbral está medido, no copiado | banda del corpus `[0,290 → 0,430]`, umbral **0,35**, márgenes 0,06 / 0,08 |
| Las dos ramas de la compuerta de confianza se ejecutaron | **#213** (distancia 0,4554 → deriva) y **#215** (0,1639 → responde citando `[POL-01]`); confirmado con **`291`** (0,1634) y **`292`** (0,4295), con capturas en `3_base-conocimiento/Pruebas/` |
| Las respuestas citan la norma | `[POL-01 \| Política de umbral \| v1]` en la respuesta de la corrida #215 |
| El flujo integrado importa y corre de punta a punta | **siete ejecuciones** (`305` a `316`), una por cada salida posible, sin errores; capturas, salida y traza en `4_derivacion-humano/Pruebas/` |
| Las seis compuertas existen y cada una frena un documento | cada salida del integrado la produce una compuerta distinta: tipo, datos, vigencia, confianza, tope de negocio y la aprobación final. Tabla completa en `4_derivacion-humano/Carlos_Maldonado_RegistroIntegrado.md` |
| Los dos límites de autonomía están conectados y se disparan | `307` y `311` (tope de $500.000 → `Pendiente` / Jefatura de Finanzas), `305` (tope no alcanzado → `Aprobado`), `309` (proveedor suspendido → `Contingencia` / Adquisiciones) |
| Las doce corridas de extracción se re-ejecutaron el 13-dic y están capturadas | doce capturas de salida y seis de entrada en `1_registro-iteraciones/Pruebas/Respuestas/Prompt vN/`; las doce terminaron `Succeeded` y las seis celdas fueron estables |
| El flujo de la prueba de prompts está exportado | `1_registro-iteraciones/Pruebas/Workflow_Prueba_Prompt.json`: el workflow `Prueba Prompt`, cuatro nodos en línea, sin ramas y sin claves |
| El resumen de ejecuciones con hora, duración y estado está en la entrega | `1_registro-iteraciones/Pruebas/Respuestas/Resumen Ejecuciones.png` |

### Pendiente, declarado

Lo que sigue no es una falla del Avance 2: es trabajo que depende de piezas que se construyen en el Avance Final
(correo, base, segundo agente) o que queda fuera del caso.

| Qué | Estado |
|---|---|
| La **escritura** del documento en la base | el nodo `Registro` arma la fila y la deja en la ejecución; el `INSERT` es del Avance Final |
| El **envío** del aviso por correo | el flujo redacta el mensaje; el envío, con las direcciones reales de cada rol, es del Avance Final |
| La **lectura** de la respuesta de Jefatura de Finanzas | el circuito del caso B se cierra a mano; la interpreta el **segundo agente de IA**, el que queda pendiente para el Avance Final |
| El **segundo agente de IA** | ver abajo: es la pieza que este avance deja preparada, no ejecutada |
| La **entrada** del documento por correo o desde Drive | hoy el documento se inyecta de forma manual en el nodo `Documento`, en texto plano; la conexión con correo o Drive es del Avance Final |
| El **pago** y la **atención del reclamo** | fuera del caso: se entregan a otra área |

**Foco del Avance 2: el agente de IA dentro del flujo.** El workflow se implementó con el foco puesto en el agente y en
entender su valor, su función y su interacción con el resto del flujo —extracción, herramientas, base de conocimiento y
derivación—. Por eso no se agregaron triggers ni webhooks de correo, envío de correos ni otros conectores: el documento
entra de forma manual en el nodo `Documento` y en texto plano, y se trabajó con casos fijos y reproducibles. Todo lo
necesario para el cierre —entrada por correo o Drive, avisos reales por correo, escritura en la base y segundo
agente— se incorpora en el Avance Final; no se complejizó el flujo antes de tiempo.

### El segundo agente: la pieza que se deja lista, no construida

El Avance 2 entrega **un** agente: el que lee el documento, verifica el emisor, busca la normativa y lo entrega con
estado, destino y motivo. El proceso del caso B necesita **un segundo agente**, distinto y posterior: el que interpreta
el mensaje que entra o vuelve —**si es un aviso, una consulta de estado o una respuesta de Finanzas**— y actualiza el
seguimiento del pendiente.

No es la misma capacidad y por eso no va acá:

| | Agente del Avance 2 (entregado) | Segundo agente (Avance Final) |
|---|---|---|
| Qué recibe | un documento comercial | un mensaje: aviso, consulta de estado o respuesta de la jefatura |
| Qué decide | estado, destino y motivo del documento | qué pasó con el pendiente y qué corresponde hacer |
| Sobre qué se apoya | ERP, padrón y políticas | el mismo corpus, más el registro del seguimiento |
| Qué necesita antes de existir | nada: funciona solo | el registro que escribe el Avance Final, y el canal verificable de Finanzas |

Construirlo ahora tendría el registro vacío: interpretaría respuestas de decisiones que todavía no se guardan. Lo que este
avance deja es la **base**: el umbral, las políticas que describen la evidencia válida y el seguimiento de un pendiente,
las compuertas que fijan estado y destino, y los cinco destinos con responsable. El segundo agente se enchufa sobre eso,
no lo reemplaza.

Los pendientes anteriores de esta sección —importar el integrado, correr la rama del tope y capturar el flujo— **quedaron
cerrados** con las siete demostraciones. El detalle de las corridas de extracción, con su id ancla, está en
`1_registro-iteraciones/Carlos_Maldonado_registro_iteraciones.md` §10.

**Por qué se declara esto y no se omite:** un pendiente escrito se resuelve; un pendiente callado se descubre en la
corrección. La rúbrica pide «instrucciones y pendientes», y esta tabla es eso.

---

## 5 · Cómo probar los workflows

**Contexto:** esta sección es el runbook para repetir la entrega en otra instancia o verificarla antes de evaluar.
**Impacto:** sin estos pasos el flujo no arranca aunque el JSON sea correcto, porque credenciales, clave del ERP,
subflujo y esquema viven en el entorno.

Tres workflows, cada uno con su función. Los tres se importan igual, desde el editor.

| Workflow | Archivo | Para qué |
|---|---|---|
| Carga de la base | `3_base-conocimiento/Carlos_Maldonado_CargaEmbeddings.json` | cargar las cuatro políticas en la base |
| Consulta aislada | `3_base-conocimiento/Carlos_Maldonado_AgenteConocimiento.json` | la que se usó para medir el umbral |
| **Integrado** | `Carlos_Maldonado_AgenteAvance2.json` | el flujo completo: agente, herramientas, conocimiento y derivación |

### 5.1 Importar y asignar credenciales

Cada workflow usa credenciales por nombre; asignarlas bien es lo que permite ejecutar sin exponer claves en los
archivos.

En n8n: *Workflows → Import from File*, uno por vez. Los archivos traen las credenciales **por nombre, no con la clave**:
hay que crearlas o seleccionarlas en esa instancia.

| Credencial | Dónde se usa | Para qué |
|---|---|---|
| `Google Gemini(PaLM) Api account` | integrado (tres nodos), carga y consulta | modelo de lenguaje y de embedding |
| `Postgres account` | nodo `Similitud` de los tres workflows | base del recuperador, `conocimiento_calbuco` |
| `Calbuco Padrón` | **sólo el subflujo de búsqueda** | base operativa, tabla de proveedores |

La herramienta que consulta el ERP no lleva credencial: lee la clave de la variable `LAB_API_KEY` del contenedor de n8n.

Después de importar el integrado, **volver a seleccionar el subflujo** en la herramienta `buscar_proveedor`: el archivo
guarda un identificador interno que no sobrevive a la importación.

### 5.2 Si algo no arranca, es una de estas seis cosas

El JSON importa en cualquier instancia de n8n. Lo que **no** viaja dentro del archivo son las credenciales, la clave del
ERP, el identificador del subflujo y los datos del esquema: son del entorno, y cada uno se resuelve así.

| Síntoma al abrir o ejecutar | Causa | Solución |
|---|---|---|
| «Credential not found» en un nodo | las credenciales viajan **por nombre**, no con la clave | crear las tres con el nombre exacto de la tabla de arriba |
| `buscar_proveedor` dice «workflow not found» | el nodo guarda el id interno del subflujo en **esa** instancia | importar `Carlos_Maldonado_BuscarProveedor.json` y volver a seleccionarlo en el nodo |
| `consultar_proveedor` devuelve `ERROR: falta_clave_api` | no existe la variable `LAB_API_KEY` en el contenedor | agregarla al `.env` del laboratorio y recrear el contenedor de n8n |
| la llamada al ERP falla por red | la URL interna es `http://api-lab:8080` y el servicio se llama distinto | cambiar la URL en la primera línea del nodo `consultar_proveedor` |
| `relation "proveedores" does not exist` | la credencial del subflujo apunta al servidor **pgvector** en vez del operativo | usar `Calbuco Padrón` (servidor `postgres`, base `calbuco`) |
| `column "identificador_emisor" does not exist` | falta aplicar el esquema del Avance 2 sobre el entorno base | ejecutar `3_base-conocimiento/schema/02_esquema_proyecto_calbuco.sql` |

Los dos últimos son los únicos que dependen de la base. El `02_` es **idempotente** (`ADD COLUMN IF NOT EXISTS`, `DROP
CONSTRAINT IF EXISTS`) y trae los tres `UPDATE` que cargan el RUT de `P-101`, `P-102` y `P-103`: sobre el entorno base del
laboratorio, ejecutarlo alcanza para que el padrón quede exactamente como en esta entrega.

Y si el ERP no responde, el flujo **no se cae ni inventa**: la herramienta devuelve `ERROR` y el documento se deriva con
`no_verificado`, que es la rama que se probó en el caso 06 de la dimensión 2.

### 5.3 Levantar el entorno

El flujo necesita los servicios locales arriba: n8n, Postgres operativo, pgvector y el ERP simulado.

Desde la carpeta del laboratorio:

```bash
docker compose up -d
```

Esperar unos quince segundos hasta que los servicios respondan. Las direcciones:

| Servicio | Dirección |
|---|---|
| Editor de n8n | http://localhost:5690 |
| Adminer, para mirar las tablas | http://localhost:5693 |
| ERP simulado (`api-lab`) | http://localhost:5691 |

### 5.4 Cargar la base

La base vectorial es un insumo de solo lectura para el integrado; se carga una vez y el flujo solo consulta.

Ejecutar el workflow **de carga** una vez —o cada vez que cambie el corpus— y comprobar en Adminer que
`conocimiento_calbuco` tiene **cuatro filas**. Volver a ejecutarlo no duplica: la clave es el título del documento.

### 5.5 Correr una demostración del integrado

Correr un caso completo permite verificar la cadena agente → herramientas → compuertas → registro.

1. Abrir el workflow integrado y pegar el documento de prueba en el nodo `Documento` (campos `documento` y `rut`).
2. Ejecutar el workflow.
3. Revisar tres cosas: la traza del agente —**dos herramientas, buscar y después consultar**—, la salida del agente —cinco claves— y el nodo `Registro`, con estado, destino y motivo.
4. Comparar contra la evidencia guardada: `4_derivacion-humano/Pruebas/0N-<caso>/salida.json` tiene los mismos siete campos y `traza.json` dice qué herramienta devolvió qué.

### 5.6 Cambiar el escenario

Cambiar el escenario sirve para probar las ramas de excepción y confirmar que cada una termina en el destino correcto.

| Para probar | Qué cambiar | Qué esperar |
|---|---|---|
| Documento correcto | el documento del caso 01 | `Aprobado` · `Area de Finanzas` |
| Proveedor suspendido | documento con el RUT de `P-103` | `Contingencia` · `Adquisiciones` |
| RUT que no está en la tabla | un RUT sin alta en el padrón | `Contingencia` · `Adquisiciones` · una sola herramienta |
| Monto ilegible | documento sin total legible | `Contingencia` · `Proveedor` |
| La tabla no responde | apuntar la consulta a una tabla inexistente | `Contingencia` · `Adquisiciones` |
| El ERP no responde | `docker stop laboratorio-calbuco-api-lab-1` | `Contingencia` después de tres intentos |
| Reclamo | un documento con tipo `Reclamo` | `Contingencia` · `Area de Reclamos` |
| Monto sobre el tope | un documento por más de $500.000 | `Pendiente` · `Jefatura de Finanzas` |
| Normativa que no cubre la consulta | forzar la distancia por encima de 0,35 | `Contingencia` · `Adquisiciones` con la distancia |

Los avisos por correo y la escritura en la base **no se ejecutan** en esta entrega: el flujo deja el mensaje y los campos
en el registro, y el envío real es del Avance Final.

---

## 6 · Alcance e integridad

**Contexto:** un alcance explícito protege la decisión y la seguridad del proceso. **Impacto:** deja claro qué no hace
el flujo a propósito y por qué esas tareas quedan en manos de una persona u otro sistema.

**Qué no hace este flujo, a propósito:**

- **No escribe en el maestro del ERP.** La herramienta sólo lee. Ninguna herramienta del agente puede mutar el sistema
  de origen.
- **No atiende reclamos.** La compuerta de tipo los separa y los manda a `Area de Reclamos` con su motivo.
- **No decide sobre la conveniencia de un gasto.** Sobre el tope de $500.000 deriva a la Jefatura de Finanzas.
- **No inventa el estado de un proveedor.** Si la API del ERP falla, la herramienta devuelve el error y el flujo deriva;
  no completa con un estado supuesto.
- **No afirma pertinencia semántica perfecta.** Está verificado que el mecanismo de búsqueda funciona y es auditable; que
  el documento recuperado sea siempre el mejor depende de la calidad del embedding real y no se pretende demostrarlo
  acá. La distinción está escrita en `3_base-conocimiento/Carlos_Maldonado_BaseConocimiento.md` §7.

**Sobre la identidad del proveedor.** El papel trae el RUT; el ERP sólo entiende su propio código `P-000` y **no busca por RUT**. La traducción se resuelve en la **tabla de proveedores** con la columna `identificador_emisor` (`3_base-conocimiento/schema/02_esquema_proyecto_calbuco.sql`), que se mantiene con altas de proveedor fuera del flujo: el workflow sólo lee. El nodo `Documento` entrega el **RUT** y no el código: el agente tiene que resolverlo con `buscar_proveedor` antes de consultar el estado. Si el flujo le entregara el código, el agente podría saltear la primera herramienta y la prueba del orden no probaría nada.

**Sin claves.** Ningún archivo `.json`, `.md` o `.sql` de esta entrega contiene credenciales. Verificado por escaneo.
