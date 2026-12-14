# Avance 2: Registro de las siete salidas del flujo integrado

---

## Qué registra este documento y para qué le sirve a Calbuco

El flujo integrado tiene **siete salidas posibles** y no una. Cada documento que entra termina en un estado y en un
destino, y la diferencia entre una salida y otra no la decide el modelo: la deciden **compuertas** que el flujo ejecuta
siempre en el mismo orden. Este documento registra las siete, con la ejecución real que produjo cada una.

Sirve para tres cosas concretas:

| Pregunta del área | Qué la responde acá |
|---|---|
| ¿Quién mira un documento que no se puede aprobar solo? | la columna **Destino** de la tabla de las siete salidas |
| ¿Por qué este documento se derivó y aquel no? | el **motivo** registrado en cada caso, escrito por el flujo, no por el modelo |
| ¿Puede el agente aprobar un gasto por su cuenta? | no: el tope de $500.000 y el estado del proveedor lo decide el flujo, no el agente |

Las siete corridas se hicieron sobre el flujo exportado en esta entrega
(`Carlos_Maldonado_AgenteAvance2.json`), no sobre un esquema en papel.

---

## Las siete compuertas, en el orden en que corren

El orden importa: un documento se evalúa contra la primera compuerta que lo frena y no sigue avanzando. Si el orden
cambiara, un mismo documento recibiría un motivo equivocado.

| # | Compuerta | Pregunta que responde | Si la respuesta la frena |
|---|---|---|---|
| ① | Tipo | ¿Es un reclamo? | fuera de alcance: `Contingencia` / Area de Reclamos |
| ② | Datos | ¿Falta un dato o el documento no se pudo interpretar? | `Contingencia` / Proveedor o Adquisiciones |
| ③ | Vigencia | ¿El proveedor está vigente en el maestro del ERP? | `Contingencia` / Adquisiciones |
| ④ | Confianza | ¿La normativa recuperada alcanza para responder? | `Contingencia` / Adquisiciones |
| ⑤ | Tope de negocio | ¿El monto supera $500.000? | `Pendiente` / Jefatura de Finanzas |
| ⑥ | Ninguna | documento completo, proveedor vigente, normativa alcanzada, monto bajo el tope | `Aprobado` / Area de Finanzas |

Las compuertas ① y ② corren **después** de la extracción y antes de consultar cualquier sistema externo; ③ consulta el
ERP; ④ consulta la base de conocimiento. Un documento que cae en ① no llega ni al maestro de proveedores ni a la base
de normativa, y eso se puede ver en la ejecución: la lista de nodos ejecutados no incluye esas consultas.

---

## Las siete salidas

| # | Documento que entra | Compuerta que actúa | Estado | Destino | Ejecución |
|---|---|---|---|---|---|
| 01 | Factura · RUT `79.555.111-6` · `$184.500` · 07-12-2026 | ninguna (⑥) | `Aprobado` | Area de Finanzas | `305` |
| 02 | Factura · RUT `79.555.111-6` · `$773.571` · 09-12-2026 | ⑤ tope de negocio | `Pendiente` | Jefatura de Finanzas | `307` |
| 03 | Factura · RUT `76.111.111-1` · `$233.835` · 05-12-2026 | ③ vigencia del proveedor | `Contingencia` | Adquisiciones | `309` |
| 04 | Factura · RUT `79.555.111-6` · `$62.472.620` · 11-12-2026 | ⑤ tope de negocio | `Pendiente` | Jefatura de Finanzas | `311` |
| 05 | Reclamo · sin RUT ni monto · 06-12-2026 | ① tipo | `Contingencia` | Area de Reclamos | `313` |
| 06 | Factura · RUT `79.555.111-6` · monto ilegible · 07-12-2026 | ② datos | `Contingencia` | Proveedor | `314` |
| 07 | Documento no interpretable · sin tipo, RUT, monto ni fecha | ② datos | `Contingencia` | Adquisiciones | `316` |

**Siete salidas, seis compuertas y cinco destinos.** Los dos casos que caen en la compuerta ② terminan en destinos
distintos a propósito: al que le falta **un dato** se le pide al proveedor; al que **no se pudo interpretar** lo mira
una persona. No es el mismo problema y no puede resolverse igual.

---

## Caso por caso: qué decidió el flujo y qué queda para una persona

### 01 · Aprobado · Area de Finanzas · ejecución `305`

Documento completo, proveedor vigente (`P-101` Ferretería Andes), monto bajo el tope y normativa alcanzada
(`POL-02`, distancia `0,3081`). El flujo llama a las **dos** herramientas —`buscar_proveedor` por RUT y
`consultar_proveedor` por código— y recién después consulta la normativa.

**Motivo registrado:** «Dentro de los limites: monto bajo el tope de $500.000, proveedor vigente y normativa respaldada.»

**Qué queda para una persona:** el pago. El flujo entrega el documento aprobado con su estado y su motivo; no
autoriza ni ejecuta el pago, porque el circuito de pago no es de este proceso.

### 02 · Pendiente · Jefatura de Finanzas · ejecución `307`

Mismo proveedor y documento válido, con **`$773.571`**. La compuerta ⑤ es la que frena: es una regla de negocio, no un
problema de lectura. El documento está bien extraído y el proveedor está vigente; lo que falta es **autoridad**.

**Motivo registrado:** «El monto (773571) supera el limite de negocio de $500.000: la decision no es del agente.»

**Qué queda para una persona:** la Jefatura de Finanzas revisa monto, proveedor y respaldo normativo, y aprueba o
rechaza. El flujo no opina sobre la conveniencia del gasto.

### 03 · Contingencia · Adquisiciones · ejecución `309`

El RUT `76.111.111-1` corresponde a `P-103` **Insumos Norte**, que el maestro del ERP devuelve como **suspendido**.
El flujo se detiene en la compuerta ③: no consulta la base de normativa, porque no hay nada que responder sobre la
normativa de un documento que no debería aprobarse.

**Motivo registrado:** «El proveedor figura como suspendido en el maestro del ERP.»

**Qué queda para una persona:** Adquisiciones decide si corresponde levantar la suspensión o derivar el documento al
área que la aplicó.

### 04 · Pendiente · Jefatura de Finanzas · ejecución `311`

Factura por **`$62.472.620`**. Es el caso que se armó para tensar la compuerta de confianza y el resultado es el
hallazgo principal de este registro: **la compuerta de confianza no se disparó**. La distancia fue `0,3439`, apenas
`0,0061` por debajo del umbral de `0,35`, así que el flujo siguió y frenó donde correspondía: en el tope de negocio. Por
eso la carpeta se llama `04-monto-sobre-el-tope`: nombra la compuerta que actuó, no la que se esperaba.

**Motivo registrado:** «El monto (62472620) supera el limite de negocio de $500.000: la decision no es del agente.»

**Qué queda para una persona:** lo mismo que en el caso 02. El monto es determinante y el documento se deriva a
Jefatura de Finanzas igual que el anterior.

### 05 · Contingencia · Area de Reclamos · ejecución `313`

Un reclamo no tiene RUT ni monto por naturaleza. La compuerta ① lo separa antes de cualquier otra decisión: la
ejecución **no llama a ninguna herramienta** y **no consulta la base de conocimiento**. Si la compuerta de datos
corriera antes, todo reclamo quedaría clasificado como «dato faltante» con el motivo equivocado.

**Motivo registrado:** «Reclamo: no se atiende en este flujo.»

**Qué queda para una persona:** el Area de Reclamos atiende la queja. El flujo no la responde con normativa de
facturación.

### 06 · Contingencia · Proveedor · ejecución `314`

Al documento le falta el **monto**: está tachado y es ilegible. Lo importante es lo que el flujo **no** hace:
no lo reconstruye sumando neto e IVA, aunque esos dos valores estén disponibles y sumen exactamente `$184.500`.
Un monto ilegible es un dato que falta, y un dato que falta no se estima.

**Motivo registrado:** «Falta un dato o es ilegible: no se aprueba con dato faltante.»

**Qué queda para una persona:** el proveedor informa el dato que falta. El flujo redacta el mensaje; el envío del
aviso queda para el Avance Final.

### 07 · Contingencia · Adquisiciones · ejecución `316`

No se reconoció el tipo, ni el RUT, ni el monto, ni la fecha: los cinco campos salen en `NULL`. El flujo no inventa
un estado ni siquiera en este caso: cae en la compuerta ② y lo manda a revisión humana.

**Motivo registrado:** «El documento no se pudo interpretar: no se reconocio el tipo, ni el emisor, ni el monto.
Requiere revision del "Analista de Adquisiciones".»

**Qué queda para una persona:** el Analista de Adquisiciones revisa el documento original y decide si se puede
reingresar o si debe pedirse de nuevo.

---

## Los dos hallazgos que dejó la prueba

### Hallazgo 1 · La compuerta de confianza no se dispara con documentos del corpus

Es lo contrario de lo que se esperaba al armar el caso 04, y se registra como se midió:

| Caso | Documento | Distancia | Umbral | ¿Deriva por confianza? |
|---|---|---|---|---|
| 01 | `$184.500` | `0,3081` | `0,35` | no |
| 02 | `$773.571` | `0,3296` | `0,35` | no |
| 04 | `$62.472.620` | `0,3439` | `0,35` | no, por `0,0061` |

**Por qué pasa esto y por qué no es un defecto.** La pregunta que el flujo arma para buscar normativa menciona el
tipo, el monto y el estado del proveedor, que es exactamente lo que cubren las cuatro políticas de la base. La
distancia se mantiene baja porque el corpus sí responde a esa pregunta, incluso con un monto absurdo.

La consecuencia para la lectura de la evidencia es concreta: **el caso 04 no demuestra que la normativa falte**.
Demuestra lo contrario —que la recuperación alcanzó— y por eso el freno que se aplicó fue el de negocio.

**Dónde está entonces la prueba del freno de confianza.** En la dimensión 3, con las corridas `#213`, `#215`, `291` y
`292` del flujo aislado de consulta: `0,4554` derivó y `0,1639` respondió citando `POL-01`, con capturas en
`3_base-conocimiento/Pruebas/`. Las dos ramas del `IF` existen en el integrado y están conectadas; lo que estas siete
corridas muestran es que, con documentos derivados de las políticas, la rama baja del umbral es la habitual.

### Hallazgo 2 · El motivo y la norma citada decían cosas distintas

El motivo de la derivación escribía `POL-01` a mano mientras el campo `politica_citada` registraba `POL-02`, que era
la norma realmente recuperada. Dos campos del mismo registro afirmaban cosas distintas y el que se lee primero —el
motivo— era el equivocado.

**Corrección aplicada:** el motivo ya **no nombra ningún código de política**. Describe la regla («monto bajo el tope
de $500.000, proveedor vigente y normativa respaldada») y `politica_citada` registra la norma con su código, su
título y su versión. Cada campo dice una sola cosa.

---

## Cómo se lee la evidencia

Cada caso tiene su carpeta en `Pruebas/`, acá al lado de este documento, ordenada `01` a `07`, con los tres
archivos:

| Archivo | Qué es | Para qué sirve |
|---|---|---|
| `salida.png` | el panel de la ejecución en n8n, con el documento que entró y el resultado | prueba visual de que la corrida ocurrió |
| `salida.json` | los siete campos que el flujo entrega | el dato exacto: estado, destino, motivo, monto, norma citada |
| `traza.json` | qué herramientas se llamaron, con qué entrada, qué devolvieron y cuánto tardaron; la distancia y el título recuperado cuando hubo consulta | prueba de que el resultado viene de los sistemas externos y no del modelo |

Los `traza.json` y `salida.json` se extrajeron de los datos de ejecución de n8n, no se transcribieron a mano.

---

## Sobre el archivo entregado

El flujo exportado (`Carlos_Maldonado_AgenteAvance2.json`) es el mismo que produjo estas siete ejecuciones: 23 nodos,
las seis compuertas y los dos agentes. Se comparó contra la versión que corría el caso 07 y **la lógica es idéntica**:
el único cambio posterior fue el texto del documento de prueba que trae cargado el nodo `Documento`, que hoy contiene
la factura del caso 01. Para reproducir cualquier otro caso hay que reemplazar ese texto: es el único lugar donde el
flujo guarda el documento.

---

## Qué no demuestra esta prueba

| No demuestra | Por qué, y dónde se aclara |
|---|---|
| Que el documento recuperado sea **semánticamente el correcto** | depende de la calidad del embedding real; el mecanismo sí está verificado (`3_base-conocimiento/Carlos_Maldonado_BaseConocimiento.md` §7) |
| Que el aviso llegue al área | el flujo deja el mensaje en el registro; el envío por correo es del Avance Final (`Carlos_Maldonado_LimitesAgente.md`) |
| Que el documento quede guardado en la base | el nodo `Registro` arma la fila y la deja en la ejecución; la escritura es del Avance Final |
| Que la decisión humana se cierre sola | la respuesta de Jefatura de Finanzas se interpreta a mano por ahora; la lee el **segundo agente de IA**, pendiente para el Avance Final |
| Que el agente no pueda ser engañado por el documento | los límites viven en nodos, no en el prompt; un intento de instrucción dentro del documento no cambia el resultado de una comparación aritmética, pero no se probó con un documento malicioso |
