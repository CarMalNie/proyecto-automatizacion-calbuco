# Avance 2: Base de conocimiento propia del agente

La normativa de Calbuco vive **en una base consultable, no dentro del prompt**. Cuando la Jefatura cambia una regla, se actualiza el documento y se sube de versión; el flujo no se toca. Y como cada respuesta se apoya en un documento con código, la norma que la sostiene se puede citar.

Este documento cubre qué contiene la base, cómo se cargó, cómo se mide su confianza y qué no hace.

---

## 1 · Qué contiene la base

Cuatro documentos de la normativa propia, un tema cada uno, versionados en el propio título:

| Código | Documento | Qué resuelve | Origen del contenido |
|---|---|---|---|
| `POL-01` | Política de umbral | qué pasa con un documento según su monto frente a **$500.000** | política interna de adquisiciones |
| `POL-02` | Criterios de aprobación | qué convierte un documento en Aprobado, Pendiente o Contingencia, y qué tipos entran | política interna de adquisiciones |
| `POL-03` | Estados de proveedor | qué significa vigente, suspendido y no registrado | maestro de proveedores del ERP |
| `POL-04` | Catálogo de proveedores | qué proveedores están registrados en esta versión | maestro de proveedores del ERP |

**La convención del título es `[POL-NN | Nombre corto | vN]`.** El código hace el documento citable —el agente puede responder «según `POL-01`, el umbral es…»— y la versión permite reemplazar un documento sin pisar el anterior.

**El alcance de la base es declarado.** Este proceso **clasifica estados de documento** según monto, tipo y estado del proveedor. No ejecuta ni autoriza pagos: lo que determina es el estado del documento y, si corresponde, su derivación a una persona.

### 1.1 Política de umbral — `POL-01`

**Título en la base:** `[POL-01 | Política de umbral | v1]`

> Todo documento recibido se compara con un umbral de $500.000. Si el monto total es menor o igual a $500.000, el documento queda Aprobado y se registra sin intervención humana. Si el monto total es mayor a $500.000, el documento queda Pendiente y se deriva a la Jefatura de Finanzas, que lo revisa y decide si corresponde aprobarlo. El borde exacto de $500.000 se considera Aprobado: el umbral es inclusivo hacia abajo. El umbral no depende del tipo de documento ni del proveedor.

### 1.2 Criterios de aprobación — `POL-02`

**Título en la base:** `[POL-02 | Criterios de aprobación | v1]`

> Solo las facturas y las órdenes de compra entran a la ruta de estado. Un reclamo no se procesa: se informa que corresponde al área de reclamos y queda fuera del alcance de esta ruta, sin enviar correo ni atenderlo. Un documento se clasifica en uno de tres estados. Aprobado: monto legible, mayor o igual que cero, menor o igual a $500.000, y proveedor registrado y vigente; se registra sin enviar correo. Pendiente: monto legible y mayor a $500.000, con proveedor vigente; se envía correo a la Jefatura de Finanzas, que lo revisa y responde. Contingencia: monto ilegible, vacío, igual a cero o negativo; o proveedor no registrado, o proveedor suspendido. Una sola condición de contingencia alcanza para descartar la aprobación automática.

### 1.3 Estados de proveedor — `POL-03`

**Título en la base:** `[POL-03 | Estados de proveedor | v1]`

> El estado de un proveedor se consulta en el maestro del ERP de Calbuco por su código. Vigente: puede recibir documentos y ser procesado por la ruta de estado. Suspendido: existe en el maestro, pero no debe ser procesado por la ruta de estado; todo documento suyo queda en Contingencia hasta que adquisiciones resuelva la suspensión. No registrado: el RUT del emisor no aparece en el maestro ni en el registro propio, el flujo no puede identificar al emisor y el documento queda en Contingencia. La suspensión no se revierte automáticamente: la resuelve una persona.

### 1.4 Catálogo de proveedores — `POL-04`

**Título en la base:** `[POL-04 | Catálogo de proveedores | v1]`

> El maestro de proveedores del ERP de Calbuco tiene tres registros en esta versión: P-101 Ferretería Andes, vigente; P-102 Transportes del Sur, vigente; P-103 Insumos Norte, suspendido. Cualquier otro emisor cuyo RUT no aparezca en el maestro ni en el registro propio se trata como proveedor no registrado y su documento queda en Contingencia. El código del proveedor no aparece en el correo ni en el documento: se obtiene buscando el RUT del emisor. El maestro solo resuelve por código, no por nombre ni por RUT.

### 1.5 Reglas del corpus

| Regla | Por qué |
|---|---|
| Cuatro documentos cortos, un tema cada uno | si se mezclan, la recuperación por similitud deja de discriminar y el umbral no se puede medir con sentido |
| Ninguno repite el umbral del otro | la política dice el número; los criterios dicen las combinaciones y qué tipo entra; los estados dicen qué significa cada dato |
| Los textos se cargan con 768 dimensiones | si una llamada omite el parámetro, el modelo devuelve 3072 y la carga falla por dimensión: una falla visible, no silenciosa |
| El vocabulario no inventa alcance | este proceso clasifica estados, no pagos: una regla que el negocio no decidió no se escribe como si lo estuviera |

## 2 · Dónde viven los vectores

| Elemento | Valor |
|---|---|
| Motor | PostgreSQL 17 con la extensión vectorial instalada |
| Base | `calbuco` |
| Tabla | `conocimiento_calbuco` |
| Columna vectorial | `embedding vector(768)` |
| Restricciones | título único · texto no vacío · origen no vacío |
| Índice vectorial | **no hay**, a propósito |

**Por qué 768 dimensiones.** Es la dimensión que deja abierta la puerta a un modelo local sin tocar el esquema, y con cuatro documentos la tabla pesa cuatro veces menos que con 3072.

**Por qué sin índice.** Con cuatro filas, recorrer la tabla es más rápido y más exacto que cualquier índice aproximado. Se agrega cuando la base crezca, y eso se declara.

**Por qué no hay fragmentación.** Cada documento tiene un tema y 400 a 750 caracteres. Partirlos produciría fragmentos sin referente («el umbral es $500.000», sin decir de qué). Un documento, un vector: un documento largo se parte **antes** de cargar, no dentro del flujo.

## 3 · Cómo se generaron los vectores

| Elemento | Valor |
|---|---|
| Modelo | `gemini-embedding-001`, **API real de Google con clave propia de la cuenta**, no el simulador del laboratorio |
| Endpoint | `POST https://generativelanguage.googleapis.com/v1beta/models/gemini-embedding-001:embedContent` |
| Parámetro clave | `outputDimensionality: 768` **en las dos llamadas**: la carga y la pregunta |
| Resultado | 4 vectores de 768 números |

El modelo produce **3072** números por defecto; `outputDimensionality` pide la versión corta. Si una de las dos llamadas omite el parámetro, trae 3072 y el alta o la consulta fallan **por dimensión**: una falla visible, no silenciosa.

### 3.1 El workflow de carga, nodo por nodo

```
[Disparador manual] → [Documentos] → [Embeddings] → [Armar INSERT] → [Postgres]
                        Code           HTTP            Code           conocimiento_calbuco
```

| Nodo | Qué hace |
|---|---|
| `Documentos` | declara los cuatro documentos normativos: título, origen y texto |
| `Embeddings` | los convierte en vectores de 768 dimensiones |
| `Armar INSERT` | recupera los datos del documento, valida la dimensión y arma la sentencia |
| `Execute a SQL query` | ejecuta el `INSERT` contra la tabla |

El corpus vive **dentro del nodo `Documentos`**, no en archivos sueltos: así el workflow exportado es autosuficiente y funciona en otra máquina sin dependencias externas.

### 3.2 Las decisiones de la carga y su porqué

| Decisión | Por qué | Alternativa descartada |
|---|---|---|
| El corpus va dentro de un nodo | el archivo exportado tiene que ejecutarse solo | leer un archivo del host: la ruta no existiría fuera del laboratorio |
| Un nodo intermedio recupera los datos antes del `INSERT` | el nodo de HTTP reemplaza el item con el cuerpo de la respuesta: después de él solo queda el vector | consulta inline: imposible sin los datos del documento |
| El `INSERT` se arma con escape propio | los parámetros del nodo de Postgres se separan por comas después de resolver las expresiones, y estos textos tienen comas | parámetros posicionales: correcto de concepto, inadecuado en este nodo |
| Se valida la dimensión antes del `INSERT` | la falla debe nombrar el documento culpable, no aparecer como error de la base | dejar que la base rechace: el mensaje queda lejos de la causa |
| `ON CONFLICT (titulo) DO NOTHING` | la carga es idempotente: re-ejecutarla no duplica filas | `INSERT` simple: duplicaría o fallaría al repetir |
| Disparador manual, sin entrada por correo | se prueban documentos fijos; la entrada real es del **Avance Final** | conectar el correo: agrega credenciales y solo permite probar un caso real |

**El principio que las ordena: normalizar en la frontera.** Cada dato se adapta justo donde cambia de dueño. El escape SQL se resuelve en la carga, porque el dueño del problema es la base; el centinela `"NULL"` se resuelve después del agente, porque el dueño es la lógica del flujo. Mezclarlos es el error: el apóstrofo no se arregla en el nodo de decisión y el centinela no se arregla en el `INSERT`.

## 4 · Cómo se midió el umbral

No se copió un valor de ejemplo: **se midió sobre este corpus**, cambiando una sola cosa por corrida.

| # | Pregunta | Distancia | Documento | Lado |
|---|---|---|---|---|
| 1 | ¿A partir de qué monto un documento queda pendiente de aprobación? | 0,158 · 0,164 | `POL-01` | responde |
| 2 | ¿Qué pasa si el documento viene de un proveedor suspendido? | 0,258 | `POL-03` | responde |
| 3 | ¿Quién revisa un documento de $800.000 antes de aprobarlo? | 0,290 | `POL-01` | responde |
| 4 | ¿Cuál es el plazo de entrega de un pedido a la Región de Los Lagos? | 0,430 | `POL-04` | no responde |
| 5 | ¿Cuánto demora el reembolso de una devolución? | 0,456 | `POL-01` | no responde |

| Dato | Valor |
|---|---|
| Banda del corpus | `0,290 → 0,430` (ancho 0,14) |
| Punto medio | 0,36 |
| Umbral elegido | **0,35** |
| Margen hacia abajo | 0,06 sobre la distancia más alta que responde |
| Margen hacia arriba | 0,08 bajo la distancia más baja que no responde |
| Repetibilidad | ±0,006 entre corridas de la misma pregunta |

El umbral queda por debajo del punto medio a propósito: **el error se resuelve hacia derivar**. Molestar a una persona cuesta menos que responder con la política equivocada.

## 5 · Cómo se consulta

```sql
SELECT titulo, texto, embedding <=> '[...vector de la pregunta...]'::vector AS distancia
FROM conocimiento_calbuco
ORDER BY distancia
LIMIT 1;
```

`<=>` es **distancia de coseno**: `0` idéntico, `1` sin relación. Cuanto más chico, más parecido. La distancia sale como **columna**, y eso es lo que permite que el flujo decida con ella: `si distancia > 0,35`, deriva.

El vector de la pregunta se genera con **el mismo modelo y la misma dimensión** que los documentos. Mezclar modelos entre carga y consulta es el error clásico: la tabla se llena bien y la búsqueda nunca encuentra nada, porque vectores de modelos distintos no son comparables aunque tengan la misma cantidad de números.

### 5.1 Las dos ramas, con números

| Ejecución | Distancia | Qué hizo el flujo | Evidencia |
|---|---|---|---|
| `291` | **0,1634** | respondió citando `POL-01` | `Pruebas/consulta-responde/` |
| `292` | **0,4295** | derivó: Contingencia, destino Adquisiciones, motivo con la distancia | `Pruebas/consulta-deriva/` |

Las dos corridas usan la misma base, la misma búsqueda y el mismo umbral. Lo único que cambia es la pregunta, y con eso cambia la distancia: eso es lo que el umbral mide.

### 5.2 De dónde sale la pregunta

| Dónde | Cómo se arma la pregunta | Para qué |
|---|---|---|
| Workflow de consulta aislado | un texto fijo en un campo, que se cambia a mano entre corridas | medir el umbral: se varía una sola cosa por vez |
| Flujo integrado | se arma con los datos ya extraídos: tipo de documento, monto y estado del proveedor | que la consulta no dependa de que alguien la escriba |

La segunda forma es la que funciona en producción: un documento entra sin que nadie redacte una pregunta. La primera se conserva porque fue la que produjo las cinco mediciones del umbral.

El resultado de la búsqueda —título, texto y distancia— es lo que recibe el paso siguiente del workflow de consulta: el agente que redacta la respuesta citando el código. La captura `Pruebas/consulta-responde/documento-en-el-prompt.png` muestra esa entrada: el texto de `POL-01` y su distancia, ya dentro del agente.

**Dónde entra el documento al prompt y dónde no**, para que no se lea como una pieza faltante: en
`Carlos_Maldonado_AgenteConocimiento.json` el texto recuperado **entra al prompt del agente** y el agente responde
citándolo —corridas `291` y `292`—. En el **flujo integrado** el mismo resultado **no** entra a un prompt: su distancia
es la que decide la compuerta `¿La normativa es cercana?`. No es una omisión: un documento que no se puede aprobar no
necesita una redacción que lo explique, y si la distancia no alcanza, el destino correcto es una persona, no una
respuesta generada.

### 5.3 Por qué hay dos workflows y además un flujo integrado

Las tres piezas no se repiten: cada una prueba algo que las otras no pueden probar.

| Pieza | Qué demuestra | Cuándo se ejecuta |
|---|---|---|
| Workflow de **carga** | que los cuatro documentos se convierten en vectores reales y quedan guardados | cuando cambia la normativa |
| Workflow de **consulta** | que la pregunta se convierte en vector, que la búsqueda devuelve la distancia y que el umbral separa | cuando se quiere **medir** el umbral |
| Flujo **integrado** | que la base se usa dentro del proceso: la distancia decide si un documento se aprueba | en cada documento que llega |

La consulta aislada es la que produjo las cinco mediciones de §4; el integrado usa el umbral ya elegido. Y el integrado no puede medir: en él la pregunta cambia con cada documento, así que no hay una sola variable que mover.

Lo mismo ocurre en la dimensión 2, donde la búsqueda del proveedor se probó sola antes de conectarla al agente: **se prueba la pieza y después el conjunto**.

### 5.4 Por qué la base no es una herramienta del agente

Un agente puede llevar la base como herramienta: el modelo decide cuándo consultarla y qué preguntar. Es lo habitual en un **flujo de consulta**, donde una persona pregunta y espera una respuesta. Ahí tiene sentido y aquí no, porque este no es un flujo de consulta.

| | Flujo de consulta | Este flujo |
|---|---|---|
| Quién pregunta | una persona, cuando quiere | nadie: el documento entra solo |
| Qué decide el agente | cuándo buscar y qué contestar | nada sobre la normativa |
| Qué necesita el flujo | el texto que responde | **la distancia**, para decidir si la normativa alcanza |
| Si el agente no busca | responde que no sabe | el documento se aprobaría sin saber si hay norma que lo cubra |

Y cuatro razones concretas por las que acá no es una herramienta:

| Razón | Qué pasaría |
|---|---|
| La derivación depende de un número | el umbral compara `distancia > 0,35`; dentro de una herramienta el agente recibe texto y la distancia no llega como campo |
| Si el agente decide no buscar, el flujo no se entera | un documento podría aprobarse sin que nadie sepa si la normativa lo cubría |
| La pregunta la escribiría el modelo | hoy se arma con tipo, monto y estado; escrita por el modelo cambiaría en cada corrida, y con ella la distancia |
| La medición perdería pie | las cinco distancias de §4 salieron de preguntas fijas y repetibles (±0,006) |

Tampoco ahorra nodos: la versión con herramienta necesita el agente, el modelo, el nodo de almacén vectorial, el modelo de embedding y la herramienta. Son cinco piezas contra las cuatro de acá, con la diferencia de que estas cuatro son deterministas.

**Dónde sí sería una herramienta.** En el **Avance Final**, para un asistente que responda preguntas abiertas sobre la normativa: ahí el modelo puede decidir cuándo buscar, porque ninguna aprobación depende de esa decisión.

La regla de fondo es la misma que ordena el flujo entero: **lo que la decisión necesita, lo calcula el flujo; el agente sólo extrae y consulta.**

## 6 · Verificación

| Qué se verificó | Resultado |
|---|---|
| La tabla existe con la dimensión correcta | `embedding vector(768)` |
| Las restricciones están activas | tres, con nombre |
| Los documentos están cargados | **4 filas** |
| La dimensión de cada vector | **768** en las cuatro |
| Los acentos sobrevivieron el viaje | sí, en títulos y textos |
| La extensión responde en la base correcta | extensión vectorial activa en `calbuco` |
| Recargar el corpus | no duplica filas |

La evidencia de cada corrida está en `Pruebas/`: `carga/` y `carga-repetida/` con la tabla antes y después, y `consulta-responde/` y `consulta-deriva/` con la distancia y la rama. Cada carpeta lleva su captura y los datos de la ejecución.

## 7 · Qué está verificado y qué no

Son dos cosas distintas y conviene leerlas antes de juzgar cualquier respuesta del agente.

**Verificado: el mecanismo.** La consulta corre de punta a punta. La pregunta se convierte en un vector de 768 números contra el endpoint real, la búsqueda compara ese vector contra las cuatro filas y devuelve el documento más cercano **con su distancia**, y esa distancia decide la rama: con `0,4295` el flujo derivó (ejecución `292`) y con `0,1634` respondió citando `POL-01` (ejecución `291`). Todo eso está medido, no supuesto.

**No verificado, y no se pretende: la pertinencia semántica.** Que el documento que trae la búsqueda sea *el* documento correcto depende de la calidad del modelo de embedding, y ningún umbral propio puede garantizarlo. Lo que este trabajo puede afirmar es que **el mecanismo que conecta la pregunta con la normativa funciona y es auditable**; no que el recuperador elija siempre el mejor pasaje.

**Por qué conviene decirlo en voz alta.** Un lector que escuche «búsqueda semántica» espera pertinencia perfecta y va a encontrar un caso donde no la hay. Un lector que escuche «mecanismo verificado, pertinencia no exigida» puede comprobar lo primero y no pedir lo segundo. La diferencia entre las dos frases es la diferencia entre una promesa y una medición: la medición se sostiene con las ejecuciones `213`, `215`, `291` y `292`; la promesa no se sostiene con nada.

Lo que sí se midió sobre la pertinencia, y con qué límite: las tres preguntas que el corpus cubre quedaron entre 0,158 y 0,290, y las dos que no cubre en 0,430 y 0,456. Es una separación real sobre **estas cinco preguntas**, no una garantía sobre preguntas futuras; por eso el umbral deriva hacia la persona en vez de responder de más.

## 8 · Qué no hace esta base

Delimitar lo que no hace evita dos errores: pedirle a la base algo que no puede dar y suponer que alguien más lo está haciendo.

| No hace | Por qué | Dónde se resuelve |
|---|---|---|
| No decide si un documento se aprueba | devuelve la política más cercana y **su distancia**; decidir es del flujo y, cuando la distancia no alcanza, de una persona | compuertas del flujo integrado |
| No se actualiza sola | dar de alta o corregir una política es una carga manual y deliberada; el flujo sólo lee | carga de conocimiento, a demanda |
| No guarda documentos de proveedores ni estados | ese dato vive en la base operativa y en el ERP, no en el corpus | tabla de proveedores y API del ERP |
| No recibe documentos por correo ni los descarga de Drive | la entrada real del documento es del **Avance Final** | Avance Final |
| No envía avisos | cuando la distancia supera el umbral, la base aporta el motivo; el aviso lo produce el flujo | compuertas del flujo integrado |
