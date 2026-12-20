# Diseño técnico y viabilidad del proyecto

**Caso B «Seguimiento de aprobaciones pendientes» — Distribuidora Calbuco SpA**

| Identificación | Datos del proyecto |
| --- | --- |
| Participantes | Carlos Maldonado Nievas |
| Equipo o sección | Proyecto integrador — Distribuidora Calbuco SpA |
| Fecha y versión | 20 de diciembre de 2026, versión 1.0 |

## Índice

- [Introducción](#introducción)
  - [Contexto y propósito](#contexto-y-propósito)
  - [Objetivo general](#objetivo-general)
  - [Objetivos específicos](#objetivos-específicos)
  - [Alcance y límites](#alcance-y-límites)
  - [Antecedentes del diseño](#antecedentes-del-diseño)
- [1. Descripción del problema y del proceso](#1-descripción-del-problema-y-del-proceso)
  - [1.1 Proceso actual (AS-IS)](#11-proceso-actual-as-is)
  - [1.2 Cuellos de botella y evidencia](#12-cuellos-de-botella-y-evidencia)
  - [1.3 Diagrama del proceso actual](#13-diagrama-del-proceso-actual)
  - [1.4 Proceso propuesto (TO-BE)](#14-proceso-propuesto-to-be)
  - [1.5 Responsabilidades y decisiones](#15-responsabilidades-y-decisiones)
  - [1.6 Diagrama del proceso propuesto](#16-diagrama-del-proceso-propuesto)
  - [1.7 Cambios desde el módulo 1](#17-cambios-desde-el-módulo-1)
- [2. Requerimientos funcionales](#2-requerimientos-funcionales)
  - [2.1 Funciones que debe cumplir el sistema](#21-funciones-que-debe-cumplir-el-sistema)
  - [2.2 Reglas de negocio y límites](#22-reglas-de-negocio-y-límites)
  - [2.3 Prioridad y alcance de la versión](#23-prioridad-y-alcance-de-la-versión)
- [3. Arquitectura y servicios integrados](#3-arquitectura-y-servicios-integrados)
  - [3.1 Disparador, entrada y salida](#31-disparador-entrada-y-salida)
  - [3.2 Diagrama de arquitectura](#32-diagrama-de-arquitectura)
  - [3.3 Recorrido y puntos de decisión](#33-recorrido-y-puntos-de-decisión)
  - [3.4 Subflujos y cambios de diseño](#34-subflujos-y-cambios-de-diseño)
  - [3.5 Servicios y manejo de fallos](#35-servicios-y-manejo-de-fallos)
  - [3.6 Excepciones y recuperación](#36-excepciones-y-recuperación)
  - [3.7 Límites y dependencias](#37-límites-y-dependencias)
- [4. Modelo de datos relacional](#4-modelo-de-datos-relacional)
  - [4.1 Diagrama de entidades y relaciones](#41-diagrama-de-entidades-y-relaciones)
  - [4.2 Propósito de las tablas](#42-propósito-de-las-tablas)
  - [4.3 Relaciones y reglas de integridad](#43-relaciones-y-reglas-de-integridad)
- [5. Seguridad y manejo de credenciales](#5-seguridad-y-manejo-de-credenciales)
  - [5.1 Inventario de accesos](#51-inventario-de-accesos)
  - [5.2 Datos sensibles y ambiente de prueba](#52-datos-sensibles-y-ambiente-de-prueba)
  - [5.3 Vencimiento, filtración y recuperación](#53-vencimiento-filtración-y-recuperación)
- [6. ROI e indicadores de éxito](#6-roi-e-indicadores-de-éxito)
  - [6.1 Revisión de los supuestos](#61-revisión-de-los-supuestos)
  - [6.2 Cálculo del retorno de la inversión](#62-cálculo-del-retorno-de-la-inversión)
  - [6.3 Interpretación](#63-interpretación)
  - [6.4 Indicadores y seguimiento](#64-indicadores-y-seguimiento)
  - [6.5 Escenario conservador](#65-escenario-conservador)
- [7. Criterios de aceptación](#7-criterios-de-aceptación)
  - [7.1 Condiciones para aceptar la solución](#71-condiciones-para-aceptar-la-solución)
  - [7.2 Verificación y decisión](#72-verificación-y-decisión)
- [Cambios a partir de la retroalimentación](#cambios-a-partir-de-la-retroalimentación)
  - [Decisiones y evidencia del cambio](#decisiones-y-evidencia-del-cambio)
  - [Efecto sobre la atención al lector](#efecto-sobre-la-atención-al-lector)
- [Conclusión](#conclusión)
  - [Respuesta al problema](#respuesta-al-problema)
  - [Viabilidad y límites](#viabilidad-y-límites)
  - [Evidencia y decisiones pendientes](#evidencia-y-decisiones-pendientes)
  - [Próximos pasos](#próximos-pasos)
- [Bibliografía](#bibliografía)
  - [Material del curso](#material-del-curso)
  - [Documentación técnica](#documentación-técnica)
  - [Fuentes propias y evidencias](#fuentes-propias-y-evidencias)
- Índice de figuras
  - [Figura 1. Proceso actual (AS-IS)](#figura-1)
  - [Figura 2. Proceso propuesto (TO-BE)](#figura-2)
  - [Figura 3. Arquitectura lógica](#figura-3)
  - [Figura 4. Modelo E-R](#figura-4)

## Introducción

### Contexto y propósito

Distribuidora Calbuco SpA es un mayorista de insumos industriales con 14 sucursales que trabaja en pesos
chilenos. Recibe alrededor de **280 documentos por día hábil** —facturas y órdenes de compra de proveedores— y hoy
los registra a mano en una planilla de control. Los documentos por sobre **$500.000** quedan en estado
«Pendiente» y requieren la decisión de la Jefatura de Finanzas; la analista de Adquisiciones los avisa por correo,
espera la respuesta, busca el registro y anota la decisión.

Este documento describe la solución construida para automatizar ese seguimiento (**Caso B «Seguimiento de
aprobaciones pendientes»**) y el caso general de recepción y registro de documentos, su arquitectura, su modelo de
datos, sus criterios de aceptación y su retorno de inversión.

### Objetivo general

Reducir de **10 a 2 minutos** el trabajo activo por cada documento pendiente y hacer medible la antigüedad del
pendiente, sin que el flujo apruebe pagos ni reemplace la decisión de la Jefatura de Finanzas.

### Objetivos específicos

- Validar que cada correo traiga un documento legible y que el documento tenga los datos necesarios: tipo de
  documento, RUT/ID del proveedor, monto total y fecha.
- Extraer esos cuatro datos con un agente de IA y consultar el maestro de proveedores en la API del ERP.
- Aplicar la regla del umbral de **$500.000** de forma automática —el borde se aprueba— y registrar el estado.
- Capturar la respuesta de la Jefatura de Finanzas con identidad verificable (correo de la nómina, nombre y/o
  código `JEF-###`) y coherencia con la normativa.
- Registrar cada paso en una bitácora y derivar al Analista de Adquisiciones los casos excepcionales con un
  ticket.

### Alcance y límites

**Incluye:** desde que el proveedor envía el correo con el documento hasta que el estado queda registrado en la
Base de Datos y se notifica al proveedor; la recepción y el registro de documentos por debajo del umbral; el aviso
a la Jefatura de Finanzas y la captura de su respuesta para los documentos por sobre el umbral; la derivación al
Analista de Adquisiciones con ticket cuando el caso lo requiere; y el historial y la bitácora de cada paso.

**Queda fuera:** el pago del documento y la orden de pago; la modificación del documento original; la carga
inicial del documento en el sistema de origen; la gestión del maestro de proveedores; y el tratamiento de los
reclamos, que se derivan al Área de Reclamos sin registrarse como documento comercial.

### Antecedentes del diseño

El diseño parte del proceso actual relevado en el **Avance 1** (análisis AS-IS/TO-BE, matriz de priorización y
ROI) y de la integración construida en el **Avance 2** (agente con herramientas y base de conocimiento propia).
El **Avance Final** incorpora la recepción real por correo con adjunto en Drive, la persistencia en PostgreSQL,
el segundo agente para interpretar la respuesta de la Jefatura de Finanzas, los subflujos de notificación y
ticket, la bitácora y la ruta de error con su Error Workflow.

**Evidencia.** Las ocho pruebas del registro (cinco funcionales y tres de error), las cuarenta pruebas de
calibración de la búsqueda de normativa y el esquema relacional validado sobre una base temporal.

## 1. Descripción del problema y del proceso

### 1.1 Proceso actual (AS-IS)

Hoy la analista de Adquisiciones descarga el documento del correo, identifica su tipo, transcribe a mano el tipo de
documento, el RUT/ID del proveedor, el monto y la fecha en la planilla de control, y consulta manualmente la API
del ERP cuando quiere verificar la relación documento-proveedor. Si el monto supera los $500.000, registra el estado
«Pendiente», avisa por correo a la Jefatura de Finanzas y espera la respuesta; cuando llega, busca el registro en la
planilla, verifica que la decisión sea registrada y verificable y anota la decisión, el responsable y la fecha.
Hasta $500.000 registra «Aprobado» y avisa al proveedor. Si faltan datos o el documento es ilegible, pide el
reenvío al proveedor.

**Inicio y fin.** El proceso comienza al recibir el correo con el documento del proveedor y termina cuando la
decisión queda registrada en la planilla y el proveedor recibe su respuesta.

| Paso y responsable | Entrada y acción | Resultado o excepción |
| --- | --- | --- |
| 1. Proveedor solicitante | Envía el documento por correo con su adjunto | La casilla del Analista de Adquisiciones recibe la consulta |
| 2. Analista de Adquisiciones | Lee el correo, descarga el adjunto, identifica el tipo de documento y registra Tipo de Documento, RUT/ID, Monto y Fecha en la Planilla | Documento registrado en la planilla; si falta un dato o es ilegible, pide reenvío al proveedor |
| 3. Analista de Adquisiciones | Consulta manualmente la API del ERP para verificar que exista la relación documento-proveedor y que el proveedor esté vigente | Si no existe o no está vigente, queda en contingencia; el proceso no define una rama automática |
| 4. Analista de Adquisiciones | Aplica el umbral de $500.000: por sobre el umbral registra «Pendiente» con fecha de aviso y avisa a la Jefatura de Finanzas; hasta el umbral registra «Aprobado» y avisa al proveedor | El documento pendiente espera la respuesta de la Jefatura |
| 5. Jefatura de Finanzas | Lee y revisa los antecedentes del correo, decide si se aprueba y responde por correo | La respuesta llega a la casilla del Analista de Adquisiciones |
| 6. Analista de Adquisiciones | Busca el registro en la planilla y verifica si la decisión es registrada y verificable: si no lo es, reenvía el aviso; si lo es, registra la decisión, el responsable y la fecha de respuesta y avisa al proveedor | El documento queda cerrado en la planilla |

### 1.2 Cuellos de botella y evidencia

El registro manual consume **5 minutos por documento**; de los **280 documentos diarios**, se alcanzan a procesar
**192** y **88 se acumulan**, lo que explica un **retraso de 48 horas**. Además, **9 de cada 100 registros**
requieren corrección —15 minutos más cada uno—, la espera de **2 días hábiles** de la Jefatura de Finanzas se
confunde con trabajo activo, y nadie mide cuánto tiempo lleva esperando un «Pendiente»: son **220 documentos al
mes** sin recordatorio y **10 minutos activos** por cada pendiente.

| Paso afectado | Causa posible | Medición y fuente |
| --- | --- | --- |
| Registro manual en la Planilla | Cada documento exige lectura y transcripción manual | 280 documentos/día hábil; 5 min por documento; 192 procesados y 88 acumulados; retraso de 48 h (observación del proceso) |
| Corrección de registros | Errores de transcripción manual | 9 de cada 100 registros requieren corrección; 15 min por corrección |
| Espera de la Jefatura de Finanzas | La respuesta demora dos días hábiles y se confunde con trabajo activo | 2 días hábiles; 10 min activos por pendiente; 220 pendientes al mes |
| Seguimiento sin recordatorio | La planilla no registra la antigüedad del pendiente ni avisa | 220 documentos al mes; sin campo de antigüedad |
| Verificación de vigencia | La consulta al ERP es manual y no siempre se hace | Observación del proceso; el proveedor puede no estar vigente |

### 1.3 Diagrama del proceso actual

El diagrama muestra los tres carriles —Jefatura de Finanzas, Analista de Adquisiciones y Proveedor solicitante—,
las tareas de recepción, registro, consulta manual al ERP y aviso, las compuertas del umbral y de la decisión, y
las notas de cuello de botella, error, retrabajo y trabajo manual.

<a id="figura-1"></a>

[![Figura 1 — Diagrama AS-IS del proceso](diagramas/Figura_1_AS-IS_Calbuco.png)](diagramas/Figura_1_AS-IS_Calbuco.png)

*Figura 1. Proceso actual (AS-IS): recepción, registro, consulta manual al ERP, umbral de $500.000 y decisión de la Jefatura de Finanzas.*

### 1.4 Proceso propuesto (TO-BE)

El flujo propuesto recibe el correo en la casilla del Analista de Adquisiciones y, si el asunto contiene
`[Aviso Finanzas]`, deriva la respuesta de la Jefatura al subflujo **Respuesta Finanzas**. En los demás casos
descarga el adjunto a Google Drive y lo almacena; el **Agente Extractor (IA)** lee el documento y obtiene los
cuatro datos. Si el documento es un **reclamo**, se deriva al Área de Reclamos; si no, se registra en la Base de
Datos con su folio `DOC-xxxx` y se controla que se haya registrado correctamente (si no, el Analista completa el
registro).

Con el documento registrado se evalúan las compuertas: faltan datos o es ilegible → «Contingencia» y solicitud de
reenvío al proveedor; existe y está vigente la relación documento-proveedor en la API del ERP → se registra el
proveedor relacionado; monto **mayor a $500.000** → «Pendiente» con fecha de aviso y correo a la Jefatura de
Finanzas; **hasta $500.000** → «Aprobado» y acuse al proveedor.

La Jefatura de Finanzas lee y revisa los antecedentes, decide y responde por correo. El subflujo **Respuesta
Finanzas** verifica al remitente contra la nómina (`responsables`), el **Agente Finanzas (IA)** interpreta el
cuerpo con la normativa de la base de conocimiento y devuelve estado, motivo y política citada. Si la respuesta no
es verificable o es ambigua, se reenvía el aviso con `[REINTENTO n]` hasta dos veces; al tercer intento inválido
el documento pasa a «Contingencia» con destino Adquisiciones y ticket al Analista. Si la respuesta es válida, se
registra la decisión, el responsable y la fecha, y se avisa al proveedor.

### 1.5 Responsabilidades y decisiones

- **Proveedor solicitante:** envía el documento por correo; recibe el acuse o la solicitud de reenvío.
- **Analista de Adquisiciones:** completa el registro cuando la escritura falla, revisa las contingencias y
  verifica la respuesta cuando no es verificable; recibe los tickets.
- **Jefatura de Finanzas:** decide aprobar o rechazar los documentos por sobre $500.000; su identidad se verifica
  en la nómina y en el cuerpo de la respuesta.
- **Flujo automatizado (n8n):** recibe, extrae, valida, registra, consulta el ERP, notifica, registra la bitácora
  y deriva las excepciones.

| Situación | Acción propuesta | Quién continúa |
| --- | --- | --- |
| El correo no es un reclamo y trae adjunto | Se almacena el documento, el Agente Extractor obtiene los cuatro datos y se registra en la Base de Datos con folio | El flujo principal evalúa las compuertas |
| El documento es un reclamo | Se deriva al Área de Reclamos sin registrarlo como documento comercial | El Área de Reclamos atiende el caso |
| Faltan datos o el documento es ilegible | Se registra «Contingencia» y se envía la solicitud de reenvío al proveedor | El proveedor reenvía el documento |
| El proveedor no existe o está suspendido | Se registra «Contingencia» en la Base de Datos y se deriva al Analista con un ticket | El Analista de Adquisiciones revisa el caso |
| El monto supera los $500.000 | Se registra «Pendiente» con fecha de aviso y se avisa a la Jefatura de Finanzas | La Jefatura de Finanzas decide y responde |
| La respuesta de la Jefatura es válida y verificable | El Agente Finanzas interpreta la decisión y se registra estado, responsable y fecha | El flujo avisa al proveedor y cierra el caso |
| La respuesta no es verificable o es ambigua | Hasta dos reenvíos `[REINTENTO n]`; al tercer intento inválido, «Contingencia» + Adquisiciones + ticket | El Analista de Adquisiciones revisa el caso |
| Falla Gemini (429/5xx) | Reintento 3×1000 ms; si se agota, «Contingencia» + ticket `modelo_no_disponible` | El Analista de Adquisiciones revisa el caso |

### 1.6 Diagrama del proceso propuesto

El diagrama TO-BE muestra los cinco carriles —Analista de Adquisiciones, Jefatura de Finanzas, Agentes de IA,
Orquestador (n8n) y Proveedor solicitante—, el recorrido con las compuertas del umbral, la consulta a la API ERP,
la respuesta interpretada por el Agente Finanzas y las rutas de error de borde con sus reintentos y relojes de
espera.

<a id="figura-2"></a>

[![Figura 2 — Diagrama TO-BE del proceso](diagramas/Figura_2_TO-BE_Calbuco.png)](diagramas/Figura_2_TO-BE_Calbuco.png)

*Figura 2. Proceso propuesto (TO-BE): dos agentes de IA, consulta al ERP, umbral de $500.000, respuesta verificada de la Jefatura de Finanzas y ruta de error.*

### 1.7 Cambios desde el módulo 1

| Supuesto inicial | Hallazgo del módulo 2 | Ajuste y evidencia |
| --- | --- | --- |
| El umbral se compara con «mayor a $500.000» sin caso de borde | El borde debe aprobarse: $500.000 exactos se aprueban y $500.001 quedan pendientes | Caso límite probado: $500.000 → Aprobado; $500.001 → Pendiente |
| Todo correo de proveedor trae un adjunto | Hay correos sin adjunto o con documento vacío | Ramas «Sin documento» y «Documento vacío» → Contingencia + ticket |
| Basta que la respuesta venga del buzón de la Jefatura | La identidad debe verificarse: correo de la nómina y nombre o código `JEF-###` en el cuerpo o la firma | Guarda determinista contra `responsables` + verificación del Agente Finanzas |
| El agente interpreta cualquier texto | La cita del aviso o la línea de nómina pueden confundir la identidad | El prompt restringe la búsqueda al texto nuevo del cuerpo; una respuesta sin firma devuelve Pendiente y POL-05 |
| Los errores del modelo son raros | Gemini 3.1 Flash Lite en la capa gratuita devuelve 429 y 503 | Reintento 3×1000 ms y ruta `Servicio IA no disponible` con ticket `modelo_no_disponible` |

## 2. Requerimientos funcionales

### 2.1 Funciones que debe cumplir el sistema

| Código | Requerimiento comprobable | Cómo observarlo |
| --- | --- | --- |
| RF-01 | El sistema debe recibir el correo y validar que traiga un adjunto legible; si no lo trae, deja el documento en «Contingencia» y crea un ticket al Analista | El correo sin adjunto queda en Contingencia con un ticket `sin_documento` (prueba N° 5) |
| RF-02 | El sistema debe extraer tipo de documento, RUT/ID, monto total y fecha, y agruparlos antes de registrar | Comparar los cuatro datos extraídos con el documento recibido (prueba N° 1) |
| RF-03 | El sistema debe generar un folio `DOC-xxxx` único y no registrar dos veces el mismo correo (`mensaje_id`) | La reentrega del mismo correo no crea una fila nueva y deja el log de validación de duplicado (prueba N° 4) |
| RF-04 | El sistema debe derivar los reclamos al Área de Reclamos antes de registrarlos como documento comercial | El correo clasificado como reclamo termina en «Derivar al Área de Reclamos» → «Fin Proceso: Reclamo derivado» |
| RF-05 | El sistema debe aplicar el umbral: hasta $500.000 aprueba y avisa al proveedor; por sobre $500.000 registra Pendiente y avisa a la Jefatura; si falta un dato o el monto es ilegible, pide reenvío al proveedor | Pruebas N° 1, 2, 6 y 7: $184.500 y $500.000 → Aprobado; $500.001 y $755.700 → Pendiente; falta de dato → solicitud de reenvío |
| RF-06 | El sistema debe consultar la relación documento-proveedor en la API ERP y derivar al Analista si no existe o no está vigente; los 429/5xx se reintentan 3×1000 ms y los 400/401/404 no se reintentan | El proveedor no encontrado o suspendido queda en Contingencia con ticket; los errores de la API se registran |
| RF-07 | El sistema debe verificar la identidad del responsable contra `responsables` (correo, rol y vigencia) y en el cuerpo o la firma (nombre y/o `JEF-###`), interpretar la respuesta con la normativa y, si es inválida, reintentar hasta dos veces y luego derivar con ticket | Prueba N° 3: respuesta sin firma → Pendiente POL-05; respuesta ambigua → Pendiente POL-06; respuesta válida → Aprobado POL-06; tres inválidas → Contingencia + Adquisiciones + ticket |
| RF-08 | El sistema debe registrar cada paso y cada fallo en `registro_logs` y clasificar el error en transitoria, datos o negocio mediante el Error Workflow | Prueba N° 6 (`Fuera de estado` → `error_flujo`, negocio) y N° 8 (Gemini → ticket `modelo_no_disponible` + log `error_modelo`) |
| RF-09 | El sistema debe notificar al proveedor (acuse, aprobado, rechazado, solicitud de reenvío) y a la Jefatura (aviso) con las plantillas de correo | Los correos enviados con `[Documento Aprobado]`, `[Documento Rechazado]`, `[Solicitud Reenvio]` y `[Aviso Finanzas]` en las pruebas |

### 2.2 Reglas de negocio y límites

**Fuente válida.** La Base de Datos y la API del ERP determinan la existencia y la vigencia del proveedor; el
Agente Finanzas solo interpreta el texto de la respuesta y cita la normativa (`POL-05`, `POL-06`, `POL-07`). El
Agente Extractor solo lee el documento; la decisión no depende de la respuesta de la IA.

**Autorización.** La Jefatura de Finanzas decide sobre los documentos por sobre $500.000. El flujo no aprueba
pagos ni autoriza gasto. El borde se aprueba: un monto igual a $500.000 queda «Aprobado» y $500.001 queda
«Pendiente».

**Duplicados.** Un correo ya recibido (mismo `mensaje_id`) es un no-op: no crea una fila nueva y deja el log de
validación de duplicado. El folio `DOC-xxxx` sale de una secuencia y es único. Los estados internos
(`Aprobado`, `Pendiente`, `Contingencia`) no se escriben en el correo al proveedor: el correo usa su propia
paleta («recibido y Aprobado», «recibido, en revisión», «recibido y Rechazado»).

### 2.3 Prioridad y alcance de la versión

La primera versión debe: impedir el registro de un correo sin documento legible; extraer y registrar los cuatro
datos con su folio; verificar el proveedor en el ERP; aplicar el umbral y registrar el estado; avisar al proveedor
y a la Jefatura; capturar la respuesta de la Jefatura con identidad verificable y coherencia normativa; derivar
al Analista con ticket cuando corresponda; y dejar la bitácora de cada paso. Fuera de esta versión quedan el pago,
la carga inicial del documento y la gestión del maestro de proveedores.

## 3. Arquitectura y servicios integrados

### 3.1 Disparador, entrada y salida

**Disparador.** El flujo se inicia con el **Gmail Trigger** sobre la casilla del Analista de Adquisiciones
(consulta `-from:MAIL_ANALISTA in:anywhere -in:trash`, solo no leídos). El IF `¿Es respuesta de Finanzas?` revisa
si el asunto contiene `[Aviso Finanzas]`: si es verdadero, ejecuta el subflujo **Respuesta Finanzas**; si es
falso, sigue a `¿El correo trae adjunto?`.

**Entrada.** Correo con un adjunto (PDF) que se descarga y se almacena en Google Drive; el nodo de entrada toma
el texto del documento, el remitente y el `mensaje_id`; el folio `DOC-xxxx` se genera con la secuencia de la base.
Los cuatro datos del documento (tipo de documento, RUT/ID, monto total y fecha) los extrae el **Agente
Extractor**.

**Salida.** Correos al proveedor y a la Jefatura con las plantillas del subflujo **Notificar**; consonancia en la
Base de Datos (`documentos`, `registro_logs`, `tickets`, `respuestas_finanzas`) y el estado final del documento.

### 3.2 Diagrama de arquitectura

El diagrama de arquitectura lógica muestra los actores, los canales y servicios, el flujo principal, los dos
agentes de IA, los subflujos reutilizables, la base de conocimiento, la Base de Datos y el carril de errores.

<a id="figura-3"></a>

[![Figura 3 — Arquitectura lógica](diagramas/Figura_3_Arquitectura_Logica_Calbuco.png)](diagramas/Figura_3_Arquitectura_Logica_Calbuco.png)

*Figura 3. Arquitectura lógica: flujo principal, subflujos reutilizables, agentes de IA, datos y ruta de error.*

### 3.3 Recorrido y puntos de decisión

| Pregunta | Si se cumple | Si no se cumple |
| --- | --- | --- |
| ¿La entrada es un correo con un adjunto legible? | Se almacena el documento y se extraen los cuatro datos | «Contingencia» + ticket al Analista (sin documento o vacío) |
| ¿El documento es un reclamo? | Se deriva al Área de Reclamos y termina el proceso | Se registra en la Base de Datos con su folio `DOC-xxxx` |
| ¿Faltan datos o es ilegible? | «Contingencia» y solicitud de reenvío al proveedor | Continúa a la consulta de la API ERP |
| ¿Existe y está vigente la relación documento-proveedor? | Se registra el proveedor relacionado y se aplica el umbral | «Contingencia» + derivar al Analista (ticket) |
| ¿El monto supera $500.000? | «Pendiente» + aviso a la Jefatura de Finanzas | «Aprobado» + acuse al proveedor |
| ¿La respuesta de la Jefatura es válida y verificable? | Se registra la respuesta y el plazo + acuse al proveedor | Hasta dos reenvíos `[REINTENTO n]`; al tercer intento inválido, «Contingencia» + Adquisiciones + ticket |

### 3.4 Subflujos y cambios de diseño

Los subflujos se invocan desde el flujo principal o desde el subflujo de respuesta y no se repiten:

- **Notificar:** plantillas de correo al proveedor (`acuse_aprobado`, `acuse_rechazado`, `solicitud_reenvio`) y a
  la Jefatura (`aviso_finanzas`).
- **Guardar documento:** upsert en `documentos`, vínculo de los logs y registro del estado decidido.
- **Crear ticket** y **Enviar ticket:** inserta el ticket en `tickets`, lo envía al Analista de Adquisiciones y
  marca el `message_id`.
- **Registrar log:** bitácora reutilizable (`solicitud_id`, `evento`, `detalle`, `ejecucion_id`) que se llama tras
  cada paso trazado.
- **Buscar normativa:** búsqueda vectorial sobre `conocimiento_calbuco`; la usa el Agente Finanzas como
  herramienta (umbral 0,38).
- **Respuesta Finanzas:** guarda determinista del remitente, interpretación con el Agente Finanzas, registro de la
  respuesta, reenvíos y derivación.
- **Calbuco - Error Workflow:** `Error Trigger` → `Clasificar error` → `Registrar log` (`error_flujo`).

El cargador **Calbuco - Carga de base de conocimiento** es un proceso aparte, inactivo en la operación.

### 3.5 Servicios y manejo de fallos

Los servicios del flujo, los datos que intercambian, su acceso y la función que depende de cada uno:

| Servicio | Datos que intercambia | Acceso | Función que depende de él |
| --- | --- | --- | --- |
| Gmail | Correos de entrada y salida (asunto, cuerpo, adjunto) | OAuth 2.0 (Gmail OAuth2 API, Analista) | Recepción y envío (Notificar, Enviar ticket) |
| Google Drive | Subida y descarga del PDF | OAuth 2.0 (Google Drive OAuth2 API, Analista) | Almacenamiento del documento y adjunto del aviso |
| API ERP Calbuco | RUT/ID → existe, vigente o suspendido | X-API-Key (`LAB_API_KEY`) | Consulta documento-proveedor (`consultar_proveedor`) |
| Google Gemini 3.1 Flash Lite | Texto del documento o cuerpo y salida JSON | API key (Google Gemini(PaLM) Api account) | Agente Extractor, Agente Finanzas y embeddings |
| PostgreSQL `calbuco` | Casos, bitácora, tickets, respuestas y responsables | Usuario n8n (Calbuco Padrón) | Persistencia y consultas de control |
| pgvector `conocimiento_calbuco` | Políticas vectorizadas (768 dimensiones) | Usuario n8n (Postgres Vectorial) | Búsqueda de normativa (`Buscar normativa`) |

**Manejo de fallos.** Los dos agentes tienen `Retry On Fail` de 3 intentos × 1000 ms y salida de error
(`Continue using error output`). Si Gemini falla (429/503), el flujo guarda el documento en «Contingencia» con
motivo `modelo_no_disponible`, crea el ticket y registra `error_modelo`; en Respuesta Finanzas el mismo patrón
deja la Contingencia y el ticket. Si la respuesta llega sobre un documento que no está Pendiente, `Fuera de
estado` (Stop and Error con `[DOC-xxxx]`) corta la ejecución y el Error Workflow clasifica la falla como negocio
y la registra en `registro_logs` (`error_flujo`). Los errores de la API ERP reintentan 429/5xx y no reintentan
400/401/404; si se agotan, derivan al Analista con ticket. El duplicado (`mensaje_id`) es un no-op con log.

### 3.6 Excepciones y recuperación

| Caso | Respuesta del flujo | Evidencia esperada |
| --- | --- | --- |
| Falla transitoria de Gemini (429/503) | Reintento 3×1000 ms; si se agota, «Contingencia» + ticket `modelo_no_disponible` + log `error_modelo` | Registro `error_modelo` y ticket al Analista (prueba N° 8) |
| Faltan datos o el documento es ilegible | «Contingencia» y solicitud de reenvío al proveedor | Correo `[Solicitud Reenvio]` y fila en `documentos` |
| Proveedor no existe o está suspendido, o falla la API ERP | «Contingencia» + derivar al Analista con ticket | Ticket y registro del `motivo_codigo` (prueba N° 6 de datos) |
| Respuesta de la Jefatura inválida o ambigua | Hasta dos reenvíos `[REINTENTO n]`; al tercer intento inválido, «Contingencia» + Adquisiciones + ticket `respuesta_invalida` | Prueba N° 3 (DOC-0011 y DOC-0012) |
| Respuesta sobre un documento que no está Pendiente | `Stop and Error` `[DOC-xxxx] estado …` → Error Workflow → `error_flujo` (negocio) | Prueba N° 6 (DOC-0011) |
| Reentrega del mismo correo | No-op: no crea fila nueva; log de validación de duplicado | Prueba N° 4 (DOC-0004) |
| Documento sin adjunto o vacío | «Contingencia» + ticket al Analista | Prueba N° 5 (DOC-0006, ticket 001) |
| Correo clasificado como reclamo | Deriva al Área de Reclamos; no se registra como documento comercial | «Fin Proceso: Reclamo derivado» |

### 3.7 Límites y dependencias

- **Modelo de IA en capa gratuita:** Gemini 3.1 Flash Lite tiene cuota y límite de tasa (429 por cuota agotada,
  503 por saturación), 4xx no reintentables, sin SLA y latencia variable. Se mitiga con el reintento 3×1000 ms y
  la ruta `Servicio IA no disponible` → ticket `modelo_no_disponible` + log `error_modelo`. El flujo depende del
  nombre del modelo y del proveedor; cambiarlo o agotar su cuota afecta a los dos agentes.
- **Calibración de la búsqueda de normativa:** umbral **0,38** con cuarenta pruebas; el margen entre dominio y
  fuera de dominio es angosto (0,0106) y persisten falsos positivos de contenido. La banda de revisión es
  0,35–0,43.
- **Límites funcionales declarados:** el acuse al proveedor en Contingencia por respuesta inválida o remitente no
  autorizado hoy se resuelve con ticket (sin correo al proveedor); una persona por correo en `responsables`; un
  adjunto por correo (`attachment_0`); el padrón del ERP se sincroniza de forma paginada; el proveedor se identifica
  por RUT y `proveedores` no tiene columna de correo.
- **Mejoras abiertas:** respuesta de Finanzas con `[Aviso Finanzas]` en el asunto pero sin folio ni hilo
  coincidente (hoy termina en `Fuera de estado` en vez de un log controlado); índice vectorial HNSW; panel de
  métricas; pruebas de regresión automatizadas.

## 4. Modelo de datos relacional

### 4.1 Diagrama de entidades y relaciones

El modelo separa los maestros (`proveedores`, `responsables`), el caso (`documentos`) y su seguimiento
(`registro_logs`, `tickets`, `respuestas_finanzas`). Las claves primarias identifican las filas, las foráneas
indican a qué registro pertenecen y las cardinalidades se leen en el diagrama.

<a id="figura-4"></a>

[![Figura 4 — Modelo E-R de la base calbuco](diagramas/Figura_4_Modelo_ER_Calbuco.png)](diagramas/Figura_4_Modelo_ER_Calbuco.png)

*Figura 4. Modelo E-R: tablas, campos, claves y cardinalidades de la base `calbuco`.*

### 4.2 Propósito de las tablas

| Tabla | Qué guarda una fila | Campos principales y motivo |
| --- | --- | --- |
| proveedores | Un proveedor del maestro (vigente o suspendido) | `codigo` (PK), `nombre`, `estado` (vigente/suspendido), `identificador_emisor` (RUT, único) |
| documentos | Un documento recibido y su estado en el flujo | `id` (PK), `documento` (único), `proveedor` (FK), `monto_total`, `estado`, `solicitud_id` (folio único), `tipo_documento`, `identificador_emisor`, `fecha_documento`, `remitente`, `destino_derivacion`, `motivo_derivacion`, `politica_citada`, `mensaje_id` (único), `hilo_id`, `reintentos_respuesta`, tiempos de aviso y de respuesta |
| responsables | Una persona facultada de la nómina de la Jefatura de Finanzas | `id` (PK), `correo` (único), `nombre`, `identificador` (`JEF-###`, único), `rol`, `vigente`, `desde`, `hasta` |
| respuestas_finanzas | Una respuesta recibida de la Jefatura (historial) | `id` (PK), `documento_id` (FK), `responsable_id` (FK), `remitente`, `mensaje_id` (único), `texto`, `autorizado`, `estado_resultante`, `motivo_codigo`, `politica_citada` |
| tickets | Una derivación al Analista (motivo y estado) | `id` (PK), `documento_id` (FK), `solicitud_id`, `motivo_codigo`, `motivo_texto`, `destinatario`, `estado`, `message_id` |
| registro_logs | Un hecho del recorrido (bitácora) | `id` (PK), `documento_id` (FK), `solicitud_id`, `evento`, `detalle`, `ejecucion_id`, `creado_en` |

### 4.3 Relaciones y reglas de integridad

- `documentos.proveedor` referencia a `proveedores.codigo` (puede ser nulo). `registro_logs`, `tickets` y
  `respuestas_finanzas` referencian a `documentos.id` con `ON DELETE SET NULL`. `respuestas_finanzas.responsable_id`
  referencia a `responsables.id`.
- Restricciones `CHECK`: `documentos.estado` ∈ {Aprobado, Pendiente, Contingencia}; `destino_derivacion` ∈ {Area de
  Finanzas, Jefatura de Finanzas, Adquisiciones, Area de Reclamos, Proveedor}; `proveedores.estado` ∈ {vigente,
  suspendido}; el RUT con formato `^[0-9]{7,8}-[0-9K]$`; en `responsables`, rol ∈ {Jefatura de Finanzas, Analista de
  Adquisiciones}, identificador `^[A-Z]{2,4}-[0-9]{2,4}$` y correo en minúsculas con `@`; `reintentos_respuesta`
  entre 0 y 2; `monto_total` ≥ 0.
- Unicidad: `documentos.documento`, `documentos.solicitud_id` (índice único parcial), `documentos.mensaje_id`
  (parcial), `responsables.correo`, `responsables.identificador`, `respuestas_finanzas.mensaje_id` (parcial) y
  `tickets (documento_id, motivo_codigo)` (parcial). La secuencia `documentos_folio_seq` genera el folio
  `DOC-xxxx`.
- **Comprobación.** La base rechaza un segundo ticket del mismo motivo para el mismo documento y una respuesta con
  el `mensaje_id` repetido; la fila de `documentos` conserva el motivo y el destino para reconstruir el caso.

## 5. Seguridad y manejo de credenciales

### 5.1 Inventario de accesos

El flujo requiere leer el correo, almacenar el documento, consultar el ERP, guardar el historial y enviar
mensajes. Cada conexión se crea en n8n por nombre y recibe solo los permisos que necesita.

| Credencial | Protección y permisos | Responsable y efecto del fallo |
| --- | --- | --- |
| Gmail OAuth2 API (Analista) | OAuth 2.0 sobre el buzón del Analista; la clave no está en el repositorio | Administración del flujo. Sin ella no entra ni sale correo y el flujo se detiene |
| Google Drive OAuth2 API (Analista) | OAuth 2.0 sobre la carpeta de documentos | Administración del flujo. No se almacena ni descarga el PDF; queda la contingencia |
| Google Gemini(PaLM) Api account | API key de la capa gratuita guardada como credencial en n8n | Administración del servicio. Se activa `Servicio IA no disponible` (contingencia + ticket) |
| Calbuco Padrón (PostgreSQL `calbuco`) | Usuario de base de datos con permisos sobre las tablas del flujo | Administración de datos. Sin persistencia no hay registro; contingencia |
| Postgres Vectorial (pgvector `calbuco`) | Usuario de base de datos sobre `conocimiento_calbuco` | Administración de datos. `Buscar normativa` no responde y el agente queda sin política |
| LAB_API_KEY (API ERP) | Variable de entorno del contenedor; viaja en `X-API-Key` | Administración del laboratorio. La consulta al ERP falla y deriva al Analista |

### 5.2 Datos sensibles y ambiente de prueba

**Dato y finalidad.** El correo del remitente se usa para el acuse; el RUT/ID (`identificador_emisor`) para
verificar al proveedor en el ERP; el monto total para el umbral. En el ambiente de prueba se usan buzones de
prueba y un maestro ficticio (P-101, P-102 y P-103); el modelo recibe el texto del documento y el cuerpo de la
respuesta, sin credenciales ni datos de contacto innecesarios.

**Acceso y conservación.** Solo el flujo y la administración de datos acceden al ambiente de laboratorio; la
bitácora no guarda secretos. Los archivos de prueba y el esquema se conservan en el repositorio; los correos se
configuran por variables de entorno (`MAIL_ANALISTA`, `MAIL_FINANZAS`) y la clave del ERP por `LAB_API_KEY`.

### 5.3 Vencimiento, filtración y recuperación

- Las credenciales se administran por nombre en n8n y las variables en un archivo `.env` no versionado; el
  `.env.ejemplo` solo lleva marcadores. Antes de publicar se hace un escaneo de secretos del repositorio.
- Ante una filtración se revoca o rota la credencial afectada (token OAuth, API key o clave de base de datos),
  se revisa `registro_logs` y se repite una prueba con un caso ficticio.
- Si una credencial vence, se renueva y se valida la conexión con un caso de prueba antes de reanudar la
  operación.

## 6. ROI e indicadores de éxito

### 6.1 Revisión de los supuestos

El cálculo del **Avance 1** para el Caso B considera **220 pendientes al mes**, **10 minutos** de trabajo actual por
caso, **2 minutos** futuros (incluye la revisión humana y el trabajo residual: 44 de 220, un 20 %, seguirán
necesitando un analista), un costo de hora de **$8.000**, un 100 % de horas aprovechables, un costo de operación
de **$55.000 al mes**, una inversión inicial de **$1.050.000** y un horizonte de **12 meses**. La espera de dos
días hábiles de la Jefatura de Finanzas no se considera porque no es tiempo que el flujo pueda ahorrar.

| Variable | Módulo 1 | Revisión | Fuente o justificación |
| --- | --- | --- | --- |
| Casos al mes | 220 | 220 | Documentos pendientes al mes (observación del proceso) |
| Minutos actuales por caso | 10 | 10 | Búsqueda y anotación manual del registro (10 min por pendiente) |
| Minutos futuros promedio por caso | — | 2 | Incluye revisión humana y trabajo residual (44 de 220 seguirán con analista) |
| Costo por hora (CLP) | 8.000 | 8.000 | Supuesto del equipo |
| Proporción de horas aprovechables | 100 % | 100 % | Supuesto del proyecto |
| Costo mensual de operación (CLP) | — | 55.000 | Servicios, API, hosting y mantenimiento |
| Inversión inicial (CLP) | 1.050.000 | 1.050.000 | Diseño, desarrollo, pruebas y puesta en marcha |
| Horizonte (meses) | 12 | 12 | Meses de comparación |

### 6.2 Cálculo del retorno de la inversión

| Concepto | Cálculo revisado |
| --- | --- |
| Horas actuales al mes | 220 × 10 ÷ 60 = 36,7 h |
| Horas futuras al mes | 220 × 2 ÷ 60 = 7,3 h |
| Horas liberadas al mes | 36,7 − 7,3 = 29,3 h |
| Beneficio mensual bruto | 29,3 h × $8.000 = $234.667 |
| Beneficio mensual neto | $234.667 − $55.000 = **$179.667** |
| Beneficio neto acumulado (12 meses) | $179.667 × 12 − $1.050.000 = $1.106.000 |
| ROI a 12 meses | $1.106.000 ÷ $1.050.000 × 100 = **105 %** |
| Plazo de recuperación | $1.050.000 ÷ $179.667 = **5,8 meses** |

### 6.3 Interpretación

Con un 20 % de derivaciones, el ahorro neto es de **$179.667 al mes**, la inversión se recupera en **5,8 meses**
y el retorno a doce meses es de **105 %**. El beneficio supone que las horas liberadas se aprovechan en otras
tareas; no implica reducir sueldos ni personal. Si la proporción de pendientes que siguen necesitando un analista
supera el 20 %, el plazo de recuperación se extiende.

### 6.4 Indicadores y seguimiento

| Ficha del indicador | Indicador principal | Segundo indicador |
| --- | --- | --- |
| Nombre | Tasa de derivación al Analista | Tiempo activo por pendiente |
| Qué permite evaluar | Carga que aún recibe el equipo | Cuánto cuesta el seguimiento manual |
| Cálculo y unidad | Casos con ticket ÷ casos válidos del mes × 100 | Minutos activos por pendiente ÷ casos pendientes |
| Línea base | 100 % manual; 20 % supuesto de derivación | 10 minutos por pendiente |
| Meta y período | Hasta 20 % mensual | 2 minutos promedio en el primer mes |
| Fuente y frecuencia | `registro_logs` y `tickets`; revisión mensual | `documentos` (tiempos de aviso y respuesta); revisión semanal |
| Responsable | Jefatura de Finanzas con el Analista de Adquisiciones | Analista de Adquisiciones |
| Acción si no se cumple | Revisar los motivos de derivación y la calidad del maestro | Revisar el flujo y la carga del Analista |

### 6.5 Escenario conservador

Si el trabajo futuro sube a **3 minutos por caso**, las horas liberadas bajan a 25,7 h, el beneficio neto mensual
a **$150.333**, el plazo de recuperación a **7,0 meses** y el ROI a doce meses a **72 %**. **Respaldo del
cálculo:** las hojas «ROI», «Matriz Priorización» y «Decisión y Riesgos» de la matriz del Avance 1, con los
supuestos y el escenario conservador.

## 7. Criterios de aceptación

### 7.1 Condiciones para aceptar la solución

| Criterio y requisito | Qué se prueba | Condición de aceptación | Evidencia prevista |
| --- | --- | --- | --- |
| CA-01, RF-02 y RF-05 | Factura bajo el umbral ($184.500), proveedor vigente y datos completos | Estado Aprobado, destino Area de Finanzas, acuse al proveedor | Prueba N° 1 (DOC-0002, DOC-0003 y DOC-0005) |
| CA-02, RF-05 y RF-07 | Factura sobre el umbral ($755.700) con respuesta válida y firmada de la Jefatura | Pendiente → Aprobado, POL-06, acuse al proveedor | Prueba N° 2 (DOC-0009) |
| CA-03, RF-07 | Respuesta de la Jefatura sin firma y respuesta ambigua, y tercer intento inválido | Reintentos `[REINTENTO n]`; al tercero, Contingencia + Adquisiciones + ticket | Prueba N° 3 (DOC-0011 y DOC-0012) |
| CA-04, RF-03 | Reentrega del mismo correo (mismo `mensaje_id`) | Sin fila nueva; log de validación de duplicado | Prueba N° 4 (DOC-0004) |
| CA-05, RF-01 | Correo sin documento adjunto | Contingencia + ticket al Analista | Prueba N° 5 (DOC-0006, ticket 001) |
| CA-06, RF-08 | Respuesta sobre un documento que ya no está Pendiente | `Stop and Error` → Error Workflow → `error_flujo` (negocio) | Prueba N° 6 (DOC-0011) |
| CA-07, RF-05 | Caso límite: $500.000 exactos y $500.001 | $500.000 → Aprobado; $500.001 → Pendiente | Prueba N° 7 (DOC-0015 y DOC-0016) |
| CA-08, RF-06 y RF-08 | Falla transitoria de Gemini (429/5xx) | Reintento 3×1000 ms; al agotarse, Contingencia + ticket `modelo_no_disponible` + log `error_modelo` | Prueba N° 8 (DOC-0013 y DOC-0014) |

### 7.2 Verificación y decisión

**Quién valida.** El Analista de Adquisiciones contrasta cada resultado con la Base de Datos y los correos
recibidos; la Jefatura de Finanzas confirma las decisiones sobre el umbral.

**Registro de la prueba.** El registro de pruebas del Avance Final (hoja de pruebas y `3.pruebas_ejecucion_flujo`)
conserva, por cada una de las ocho pruebas, la descripción, el resultado esperado definido antes de ejecutar, el
resultado obtenido y la coincidencia o el ajuste aplicado.

**Revisión de la sección de instalación.** El README registra en «Verificación de esta sección» el recorrido de
los pasos de instalación contra el repositorio (20-12-2026): el único hallazgo fue `LAB_API_KEY` ausente en el
archivo de ejemplo de entorno, ya agregado; la revisión la hizo el asistente de IA que acompañó la construcción, sin
revisión independiente de un tercero.

**Condición de puesta en marcha.** Se habilita cuando las ocho pruebas (cinco funcionales y tres de error) se
ejecutan y coinciden con lo esperado; una falla impide la puesta en marcha hasta corregirla y repetir la prueba.
El registro se confirma vigente el día de la entrega (20-12-2026) re-ejecutando las ocho pruebas contra la
instancia actual.

## Cambios a partir de la retroalimentación

### Decisiones y evidencia del cambio

| Apartado | Observación recibida | Cambio realizado y evidencia |
| --- | --- | --- |
| 1. Proceso | Faltaba representar la consulta manual al ERP y el tratamiento de los reclamos | La Figura 1 (AS-IS) agrega la consulta manual a la API ERP; la Figura 2 (TO-BE) agrega `¿Es reclamo?` → Derivar al Área de Reclamos |
| 2. Requerimientos | «Responder rápido» no era comprobable | RF-05 y RF-07 fijan umbral, reintentos y estados observables; se prueban en las pruebas N° 1 a 8 |
| 3. Arquitectura | Faltaba separar los errores y los reintentos, y mostrar los bloques de los dos agentes | La Figura 3 muestra el error de borde, 429/5xx con reintento 3×1000, 400/401/404 sin reintento, y los agentes Extractor y Finanzas |
| 4. Datos | La planilla de registro pasó a Base de Datos | Esquema relacional de seis tablas (`schema.sql`) y modelo E-R en la Figura 4 |
| 5. ROI | Los supuestos debían reflejar el trabajo humano residual | Cálculo revisado con 2 minutos futuros y 20 % de derivación (tablas 11 y 12) |
| 6. Seguridad | Faltaba declarar el acceso de las credenciales | Inventario de accesos (tabla 10) y `.env.ejemplo` con marcadores |

### Efecto sobre la atención al lector

Con el diseño inicial, el registro manual y la consulta de vigencia dejaban el trabajo en manos de la analista y
el pendiente se perdía en la planilla. Con los cambios, el documento se registra una sola vez con su folio, el
proveedor se verifica contra el maestro, la decisión queda asociada a un responsable y a una fecha, y el Analista
recibe un ticket solo cuando el caso lo requiere. La prueba del caso límite y la prueba de la respuesta inválida
verifican que el borde se aprueba y que un tercer intento inválido deriva al Analista.

## Conclusión

### Respuesta al problema

El seguimiento manual de las aprobaciones pendientes costaba 10 minutos activos por documento y no medía la
antigüedad del pendiente. La solución recibe el correo, extrae los cuatro datos con un agente, verifica el
proveedor en el ERP, aplica el umbral de $500.000, registra el estado y la bitácora, y captura la respuesta de la
Jefatura de Finanzas con identidad verificable y apoyo en la normativa.

### Viabilidad y límites

Con 220 pendientes al mes y un 20 % de derivaciones, el ahorro neto es de **$179.667 al mes**, la inversión de
**$1.050.000** se recupera en **5,8 meses** y el ROI a doce meses es de **105 %**. La solución depende de la capa
gratuita de Gemini (429/503, sin SLA), mitigada con reintentos y la ruta de contingencia, y de la calibración de
la búsqueda de normativa (umbral 0,38, margen angosto). El flujo no paga ni autoriza pagos: la decisión sigue
siendo de la Jefatura de Finanzas.

### Evidencia y decisiones pendientes

Las ocho pruebas del registro (cinco funcionales y tres de error) se ejecutaron y coincidieron con lo esperado; las
cuarenta pruebas de calibración de la búsqueda de normativa respaldan el umbral. Quedan pendientes el video de
demostración (enlace en Drive), la confirmación de vigencia del registro el 20-12-2026, el escaneo final de
secretos, la URL pública y la publicación de la carpeta del Avance Final en el repositorio.

### Próximos pasos

Antes de la demostración se re-ejecutan las ocho pruebas contra la instancia actual y se completan la presentación
y el video. Después se escanea el repositorio en busca de secretos, se verifica la URL pública y se publica la
carpeta del Avance Final.

## Bibliografía

### Material del curso

- Material del curso (Skillnest). Refinamiento AS-IS/TO-BE y requerimientos funcionales.
- Material del curso (Skillnest). Arquitectura, modelo de datos y servicios.
- Material del curso (Skillnest). Seguridad, ROI, indicadores y criterios de aceptación.
- Material del curso (Skillnest). Pruebas funcionales y casos de error; registro de pruebas.
- Libro de Apuntes de Ayudantía (Michael Catalán).
  https://sagitari01.github.io/cuaderno-de-apuntes/Guias.dc.html#/c/construccion-agentes-ia-automatizacion

### Documentación técnica

- Gentle Shell. *Asistencia de redacción y revisión del documento con modelos open-source de OpenCode Go*.
  https://gentlemanprogramming.com/gentle-shell/
- PostgreSQL Global Development Group. (s. f.). *Constraints*. PostgreSQL Documentation.
  https://www.postgresql.org/docs/current/ddl-constraints.html
- pgvector. (s. f.). *pgvector: Open-source vector similarity search for Postgres*. GitHub.
  https://github.com/pgvector/pgvector
- n8n. (s. f.). *Error handling* y *Retry On Fail*. n8n Documentation. https://docs.n8n.io/
- Google. (s. f.). *Gemini API: documentos y modelos*. Google AI for Developers. https://ai.google.dev/

### Fuentes propias y evidencias

- Maldonado, C. (2026). *Análisis AS-IS y TO-BE — Caso B «Seguimiento de aprobaciones pendientes»*. Avance 1.
- Maldonado, C. (2026). *Matriz de priorización y ROI — Caso B*. Avance 1.
- Maldonado, C. (2026). *Registro de pruebas del Avance Final* (cinco funcionales y tres de error; hoja de registro).
- Maldonado, C. (2026). *Anexo: cuarenta pruebas de calibración de la búsqueda de normativa e iteración del
  prompt del Agente Finanzas*.
- Archivos del repositorio: `schema.sql`, `01_conocimiento_calbuco.sql`, `03_esquema_avance_final.sql` y los
  flujos exportados de n8n.
