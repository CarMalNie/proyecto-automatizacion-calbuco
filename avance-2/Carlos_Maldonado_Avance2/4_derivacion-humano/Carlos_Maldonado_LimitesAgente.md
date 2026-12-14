# Avance 2: Límites de autonomía del agente — qué decide el flujo y qué decide una persona

---

## Por qué este documento existe

La regla que ordena todo el documento: **el agente extrae, el flujo decide y la persona resuelve las excepciones.**

Un agente que responde todo no es más capaz: es más peligroso. La autonomía tiene dos frenos distintos y **no se
reemplazan entre sí**:

- un freno de **confianza de búsqueda** — el agente no sabe si lo que recuperó alcanza para responder;
- un freno de **regla de negocio** — el agente no tiene autoridad para autorizar según su criterio.

El primero es epistémico: depende de cuán cerca está la normativa de la pregunta. El segundo es organizacional:
depende de cuánto dinero y de quién responde. Confundirlos haría que un caso con normativa perfectamente clara se
derive por precaución, o —peor— que un monto alto se apruebe porque el documento estaba bien redactado.

---

## Límite 1 · Confianza de búsqueda (umbral 0,35)

| | |
|---|---|
| **Qué no puede decidir el agente** | Si la normativa que recuperó **alcanza** para responder la consulta. |
| **Quién decide** | El flujo, con el `IF` **`¿La normativa es cercana?`** sobre la distancia vectorial. Si supera **0,35**, pasa a **`Normativa insuficiente`** y deriva a **Adquisiciones**. |
| **Por qué no puede decidirlo el agente** | La distancia se mide antes del modelo y no depende de él. Un modelo al que se le entrega un documento poco pertinente **igual responde**: completa con lo que recuerda, que es exactamente lo que hay que impedir. El umbral es un número medido, no una opinión del modelo. |
| **Qué hace la persona** | Recibe el documento más cercano, la distancia exacta y el motivo. Decide si la normativa falta, está desactualizada o el caso no está cubierto, y **responde o actualiza el corpus**. |

**De dónde sale 0,35.** No es un número elegido al azar: se midió contra el corpus real de cuatro documentos. La banda
de distancias entre preguntas legítimas y documentos pertinentes fue `[0,290 → 0,430]`, ancho 0,14. El umbral quedó en
el centro con márgenes de 0,06 y 0,08 a cada lado. La misma pregunta repetida varía ~0,006 entre corridas, muy por
debajo de la separación que el umbral necesita, así que el corte no se mueve solo.

**Evidencia de que el freno funciona** — dos corridas reales, las dos ramas:

| Corrida | Pregunta | Distancia | Rama | Resultado |
|---|---|---|---|---|
| **#213** | «¿Cuánto demora el reembolso de una devolución?» | **0,4554** | supera → deriva | `Contingencia` / `baja_confianza` / `Adquisiciones` |
| **#215** | «¿A partir de qué monto un documento queda pendiente de aprobación?» | **0,1639** | no supera → responde | responde citando `[POL-01 \| Política de umbral \| v1]` |

Las dos ramas se volvieron a ejecutar con el flujo ya construido: **`291`** (distancia `0,1634`, responde citando `POL-01`) y **`292`** (distancia `0,4295`, deriva con la distancia en el motivo). Las capturas y los datos de esas corridas están en `3_base-conocimiento/Pruebas/`.

El `motivo` de la derivación **cita el valor que la disparó** (0,4554) y el umbral contra el que se comparó (0,35). Si
mañana la distancia fuera 0,36, el motivo diría 0,36.

**Un resultado que hay que leer bien.** En las siete corridas del flujo integrado esta compuerta **no se disparó**: las
distancias fueron `0,3081`, `0,3296` y `0,3439`, las tres por debajo de `0,35`. La pregunta que arma el flujo menciona
tipo, monto y estado del proveedor, que es exactamente lo que cubren las cuatro políticas, así que la recuperación
siempre alcanza. El freno existe y está probado en el flujo aislado de consulta; lo que estas corridas muestran es que
con documentos de este corpus no es la rama habitual. El detalle está en
[`Carlos_Maldonado_RegistroIntegrado.md`](Carlos_Maldonado_RegistroIntegrado.md).

---

## Límite 2 · Regla de negocio (tope de $500.000)

| | |
|---|---|
| **Qué no puede decidir el agente** | Aprobar un documento cuyo monto **supera el tope de aprobación automática**. |
| **Quién decide** | El flujo, con el `IF` **`¿El monto supera $500.000 CLP?`**, operador `>` contra `500000`. Si lo supera, pasa a **`Sobre el Umbral`**, el documento queda en **`Pendiente`** y deriva a la **Jefatura de Finanzas**. Un documento de **hasta $500.000 inclusive** sigue el proceso normal, que es el mismo corte que fija la ficha del caso B. |
| **Por qué no puede decidirlo el agente** | No es una cuestión de precisión: es una **delegación de autoridad**. El tope representa hasta dónde la organización autoriza un gasto sin revisión humana. Un modelo puede leer perfectamente el monto y aun así no tener la facultad de aprobarlo, y ninguna mejora del prompt le da esa facultad. Además, la regla es determinista: el mismo monto debe decidirse igual siempre. |
| **Qué hace la persona** | La Jefatura de Finanzas revisa el documento, el monto y el estado del proveedor, y aprueba o rechaza. El flujo aporta el registro completo; no opina sobre la conveniencia. |

**Por qué el tope vive en un nodo y no en el prompt.** Si el límite estuviera escrito en la instrucción del modelo,
bastaría una alucinación o un intento de inyección dentro del documento para saltarlo. En un nodo `IF` la comparación
es aritmética, siempre igual, y auditable en el panel de ejecución.

**Evidencia de que el freno existe** — nodo `¿El monto supera $500.000 CLP?` del flujo integrado, con las dos ramas
conectadas: `true → Sobre el Umbral` (`Pendiente` / `Jefatura de Finanzas`) y `false → Aprobado → Registro`.
La rama `true` se ejecutó dos veces, con montos distintos y el mismo resultado:

| Ejecución | Monto | Estado | Destino | Motivo |
|---|---|---|---|---|
| **`307`** | `$773.571` | `Pendiente` | Jefatura de Finanzas | «El monto (773571) supera el limite de negocio de $500.000: la decision no es del agente.» |
| **`311`** | `$62.472.620` | `Pendiente` | Jefatura de Finanzas | el mismo motivo, con el monto del documento |

La rama `false` se ejecutó en la corrida **`305`** (`$184.500` → `Aprobado` / Area de Finanzas).

---

## Límite 3 · Estado del proveedor (maestro del ERP)

| | |
|---|---|
| **Qué no puede decidir el agente** | Si un proveedor está **vigente** o **suspendido**. |
| **Quién decide** | La herramienta `consultar_proveedor` contra el maestro del ERP, y el `IF` **`¿El proveedor esta vigente?`** sobre ese dato. Si no está vigente → **`Proveedor no vigente`** → **`Contingencia`** a **`Adquisiciones`**. |
| **Por qué no puede decidirlo el agente** | No lo sabe: no está en el documento ni en la normativa. Es un dato de un sistema externo y hay que ir a buscarlo. Y si la API no responde, la herramienta devuelve el error en lugar de inventar el estado —una respuesta inventada acá aprueba a un proveedor suspendido—. |
| **Qué hace la persona** | Adquisiciones revisa si corresponde levantar la suspensión, o deriva el documento al área que la aplicó. |

**Evidencia de que el freno existe:** ejecución **`309`**. El RUT `76.111.111-1` se resolvió a `P-103` y el ERP
devolvió `suspendido`; el flujo derivó a Adquisiciones **sin consultar la base de normativa**, que es lo correcto: no
hay nada que responder sobre la normativa de un documento que no debería aprobarse.

---

## Un caso aparte: el reclamo no es de este proceso

Los tres límites anteriores son **decisiones que el flujo no toma y una persona sí**. Este caso es distinto: el documento **no pertenece a este proceso**, así que el flujo no decide nada sobre él — lo señala y lo entrega a otra área.

Un **reclamo** no se atiende en este flujo. El `IF` **`¿Es un Reclamo?`** lo separa antes de decidir nada —es el
primer nodo después del normalizador—: pasa a **`Es un reclamo`**, queda en `Contingencia`, destino
**`Area de Reclamos`**, con su motivo. No es una derivación por confianza ni por monto: es un **fuera de alcance**
declarado, y existe para que el agente no intente responder una queja comercial con normativa de facturación.

**Evidencia:** ejecución **`313`**. El reclamo no llamó a ninguna herramienta ni consultó la base de conocimiento;
la ejecución muestra sólo el agente, el normalizador, la compuerta y el registro.

---

## Resumen: quién decide qué

| Situación | Decide | Destino | Estado |
|---|---|---|---|
| La normativa no está cerca de la pregunta (distancia > 0,35) | el flujo (`¿La normativa es cercana?`) | Adquisiciones | `Contingencia` |
| El monto supera $500.000 | el flujo (`¿El monto supera $500.000 CLP?`) | Jefatura de Finanzas | `Pendiente` |
| El proveedor no está vigente en el ERP | el flujo (`¿El proveedor esta vigente?`), sobre el dato de la herramienta | Adquisiciones | `Contingencia` |
| El documento es un reclamo | el flujo (`¿Es un Reclamo?`) | Area de Reclamos | `Contingencia` |
| Cualquiera de los cuatro datos (tipo, RUT, monto o fecha) es ausente o ilegible, o el monto es negativo | el flujo (`¿Faltan datos o no se pudo interpretar?`), sobre el centinela `"NULL"` | Proveedor | `Contingencia` |
| No se reconoció tipo, emisor ni monto | el mismo `Switch`, en su otra salida (`No se pudo interpretar`) | Adquisiciones | `Contingencia` |
| Nada de lo anterior | el flujo | Area de Finanzas | `Aprobado` |

Cada fila de esa tabla tiene su ejecución con evidencia en `Pruebas/`, la carpeta de esta misma dimensión: la tabla
de las siete salidas y su lectura caso por caso están en
[`Carlos_Maldonado_RegistroIntegrado.md`](Carlos_Maldonado_RegistroIntegrado.md).

Dos de esos destinos quedan **fuera del alcance** de este flujo y se nombran sólo para que ningún documento termine sin destino:

| Destino fuera de alcance | Qué hace el flujo | Qué no hace |
|---|---|---|
| `Area de Finanzas` | entrega el documento aprobado con su estado y su motivo | no autoriza ni ejecuta el pago: el circuito de pago no es de este proceso |
| `Area de Reclamos` | señala el reclamo y lo entrega | no atiende la queja: está fuera del caso general y del caso B |

Los otros tres destinos sí vuelven a alguien con responsabilidad en este flujo: `Adquisiciones` y `Jefatura de Finanzas` deciden, y `Proveedor` completa el dato.

El aviso que produce cada derivación es, en este avance, un **mensaje informativo** que queda en el registro de la ejecución: dice qué pasó, con qué dato y quién tiene que actuar. No tiene forma de correo —ni destinatario, ni asunto, ni cuerpo— porque el envío se implementa en el Avance Final, con las direcciones reales que ya existen para cada rol.

**Lo que la persona nunca delega en el agente:** autorizar un gasto sobre el tope, decidir si una normativa
desactualizada se actualiza, levantar una suspensión de proveedor y atender un reclamo.

---

## Lo que este avance no implementa todavía

Los límites están definidos y las compuertas existen; lo que queda para el Avance Final es lo que ocurre **después** de derivar.

| Pieza | Estado hoy | Dónde |
|---|---|---|
| Aviso por correo al área que corresponde | el flujo produce un mensaje informativo en el registro | Avance Final, con las direcciones reales del Analista de Adquisiciones, Jefatura de Finanzas y Proveedor |
| Pregunta al proveedor por el dato faltante | el flujo redacta el mensaje y deja el documento en contingencia | Avance Final |
| Alta o actualización en la base | el registro no escribe: los campos quedan en la ejecución | Avance Final |
| Redactar la respuesta citando la política | la recuperación aporta la **distancia** que decide si la normativa alcanza; el texto recuperado queda disponible | Avance Final: el agente que responde citando el código |
| Lectura de la respuesta de Jefatura de Finanzas | fuera de alcance: el circuito del caso B se cierra a mano | Avance Final, con el **segundo agente de IA** que interpreta el mensaje (aviso, consulta o respuesta de Finanzas) y actualiza el pendiente |
| Entrada del documento por correo o desde Drive | el documento se inyecta como fixture | Avance Final |
| Pago y atención del reclamo | fuera del caso: se entregan a otra área | nunca en este flujo |

## Lo que este documento no afirma

Que el documento que recupera la base de conocimiento sea **semánticamente el correcto**. Eso depende de la calidad
del embedding real y está fuera de lo que este laboratorio puede demostrar. Lo que sí está verificado es el
**mecanismo**: la consulta corre, trae un documento con su distancia, y esa distancia decide la rama. La distinción
está desarrollada en `3_base-conocimiento/Carlos_Maldonado_BaseConocimiento.md`.
