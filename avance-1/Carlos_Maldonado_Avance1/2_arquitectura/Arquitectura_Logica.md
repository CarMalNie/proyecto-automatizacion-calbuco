# Arquitectura lógica del caso B — Seguimiento de aprobaciones pendientes

**Qué es este esquema**

- Una vista de alto nivel de la solución: **qué** hace, con **qué sistemas** y **dónde** interviene el Analista de
  Adquisiciones o la Jefatura de Finanzas.
- No muestra el detalle técnico: ni pasos internos, ni configuraciones, ni credenciales. Eso corresponde al Avance 2.
- Se apoya en el proceso futuro ya definido en el análisis, que combina el proceso general de Calbuco con la rama del
  caso B.

## Qué se lee aquí y qué se lee en otro lado

| | Este esquema | El detalle técnico (Avance 2) |
|---|---|---|
| Responde | qué hace el proceso y quién decide | cómo está construido por dentro |
| Detalle | seis etapas, todas con la misma estructura | cada paso interno del flujo |
| Para quién | jefatura, área usuaria y equipo de desarrollo | quien mantiene el flujo |

**Cómo se lee**

- Se agrupa por **etapa**, no por paso técnico: seis tarjetas en lugar de decenas de pasos.
- Una etapa entra si **aporta al negocio, consulta a un sistema o toma una decisión**. Lo que sólo mueve datos por dentro
  no se muestra.
- Una falla se muestra sólo cuando **obliga al Analista de Adquisiciones o a otro sistema a actuar**.

---

## 1. Reglas de lectura

1. **Seis tarjetas en fila y todas con la misma estructura**: se leen de a una y se comparan entre sí, sin interpretar un
   formato distinto en cada bloque.
2. **El número de cada tarjeta es el orden de lectura**, no una dependencia rígida.
3. **Las flechas indican qué dato pasa de una etapa a la siguiente.** La continuidad se declara en la entrada y la salida
   de cada tarjeta.
4. **Cada tarjeta cierra con la línea «Intervención humana»** y el cargo que actúa: el Analista de Adquisiciones o la
   Jefatura de Finanzas.
5. **Los sistemas se nombran por su función**, no por su marca ni su versión.

---

## 2. Disparador y datos de entrada

**Disparador.** *El documento quedó registrado y marcado «Pendiente»*. Ese es el evento que inicia el proceso, y es el
punto donde arranca este alcance.

**Datos de entrada** (sin ellos no se puede abrir el expediente):

| Dato | Para qué se usa | Si falta |
|---|---|---|
| Folio del documento | Identifica el expediente y evita duplicados | No se abre el expediente |
| RUT/ID del proveedor | Consulta al registro de proveedores y aviso | No se abre el expediente |
| Tipo de documento | Contexto para la lectura y el registro | No se abre el expediente |
| Monto total | Aplica la regla del umbral | Va a Contingencia con su motivo |
| Fecha de aviso | Antigüedad y plazo | Se toma la del registro |
| Documento adjunto | Lectura y extracción de los datos | Se asume presente |

**Qué queda fuera.** La digitación del documento, que ocurre antes y es precondición, y el pago: el sistema no paga ni
autoriza pagos.

---

## 3. Sistemas y herramientas

| Sistema | Qué hace en el proceso | Qué entrega o recibe | ¿Existe hoy en Calbuco? |
|---|---|---|---|
| **Flujo automatizado** | Recibe, transforma, decide y escribe | Todo el proceso | A construir |
| **Buzón de correo corporativo** | Lleva el aviso a Finanzas y trae la respuesta | Aviso de salida · respuesta de entrada | Sí |
| **Motor cognitivo** | Lee el documento y la respuesta, y devuelve cuatro campos | Texto → cuatro datos | A construir |
| **Registro de proveedores (ERP)** | Confirma si el proveedor existe y tiene relación vigente | RUT/ID → sí / no / error | Sí |
| **Planilla de control** | Registra estado, motivo, folio y plazo | Escritura y consulta | Sí |
| **Registro de fallas** | Deja constancia de lo que no se pudo completar | Situación y motivo | A construir |
| **Roles** | Jefatura de Finanzas decide · Analista completa y resuelve | Instrucción y liberación | Sí |

---

## 4. Las seis etapas

Todas las tarjetas usan **la misma estructura de seis campos**: `Entrada · Sistemas · Información que gestiona ·
Reglas de negocio · Excepción / Validación / Error · Salida`, y cierran con la línea de intervención humana.

Las etapas 1 a 5 son el **tronco común**: se aplican a todo documento. La 6 es la **rama del caso B**, que sólo se
recorre cuando el monto supera el umbral.

### Etapa 1 · Recepción y respaldo del documento

| Campo | Contenido |
|---|---|
| Entrada | llega el documento del proveedor con su correo |
| Sistemas | bandeja de correo · carpeta de almacenamiento |
| Información | los datos del correo y el archivo adjunto |
| Reglas | cada correo se procesa **una sola vez**: se marca como leído y se guarda su identificador |
| Excepción | no aplica: se asume que el proveedor envía el documento |
| Salida | documento descargado y trazable en la carpeta |

### Etapa 2 · Lectura inteligente del documento (IA)

| Campo | Contenido |
|---|---|
| Entrada | documento respaldado |
| Sistemas | motor cognitivo: único punto con inteligencia artificial |
| Información | tipo de documento, RUT/ID, monto total y fecha → **cuatro campos** |
| Reglas | extrae y estandariza los cuatro campos; **no interpreta ni decide** |
| Excepción | si el motor está saturado o caído, se reintenta; agotados los intentos, el documento va a Contingencia con el motivo «no se pudo leer» y se avisa al analista |
| Salida | los cuatro campos ordenados, listos para registrar |
| Intervención humana | **Analista de Adquisiciones** — atiende el aviso y resuelve lo que el motor no pudo leer |

### Etapa 3 · Registro en la planilla y control de calidad

| Campo | Contenido |
|---|---|
| Entrada | los cuatro campos extraídos |
| Sistemas | planilla de control · correo · flujo automatizado |
| Información | los cuatro campos más un **folio único y correlativo** |
| Reglas | 1) se registra sin duplicados, comparando folio y proveedor · 2) se verifica que los cuatro datos estén completos y legibles |
| Excepción | si la escritura falla, completa el **Analista** · si falta un dato o es ilegible, va a Contingencia con su motivo y se pide el reenvío al proveedor |
| Salida | fila registrada y validada, con su folio |
| Intervención humana | **Analista de Adquisiciones** — completa el registro |

### Etapa 4 · Validación del proveedor

| Campo | Contenido |
|---|---|
| Entrada | datos registrados y validados, con folio |
| Sistemas | registro de proveedores del ERP · planilla de control |
| Información | tipo de documento, RUT/ID y folio |
| Reglas | el proveedor **existe y mantiene una relación vigente** con el documento. Este control no existía en el proceso manual |
| Excepción | si el servicio no responde, se reintenta y, agotado, va a Contingencia con el motivo «no se pudo consultar» · si el proveedor no está registrado o no está vigente, va a Contingencia con su propio motivo. En todos los casos el estado se escribe antes de cerrar |
| Salida | relación proveedor-documento validada y vinculada en la planilla |
| Intervención humana | **Analista de Adquisiciones** — verifica el proveedor en el sistema y resuelve la contingencia |

### Etapa 5 · Evaluación del monto y aprobación directa

| Campo | Contenido |
|---|---|
| Entrada | documento validado y vinculado |
| Sistemas | flujo automatizado · planilla de control · correo |
| Información | monto total del documento |
| Reglas | **monto hasta $500.000 → «Aprobado»** · **monto superior a $500.000 → «Pendiente»**, con fecha de aviso y solicitud de revisión a la Jefatura de Finanzas. **El borde se aprueba** |
| Excepción | monto ausente o ilegible → Contingencia con su motivo: un documento sin monto no se evalúa por monto |
| Salida | «Aprobado»: se avisa al proveedor · «Pendiente»: la Jefatura recibe los antecedentes por correo |

### Etapa 6 · Resolución de la Jefatura de Finanzas y cierre

| Campo | Contenido |
|---|---|
| Entrada | respuesta de la persona responsable de la Jefatura |
| Sistemas | correo · motor cognitivo · planilla de control |
| Información | decisión, responsable, fecha de respuesta y folio del documento |
| Reglas | se extraen los cuatro datos —folio, decisión, responsable y fecha—, se cruzan por folio en la planilla y se registran el estado y el plazo |
| Excepción | respuesta ambigua o sin responsable → revisión manual del Analista, que libera la respuesta |
| Salida | planilla actualizada con un cierre verificable y aviso al proveedor |
| Intervención humana | **Jefatura de Finanzas** decide · **Analista de Adquisiciones** libera |

Cada etapa corresponde a un tramo del proceso futuro definido en el análisis.

---

## 5. Validaciones y reglas de negocio

| # | Regla | Dónde se aplica | Qué evita |
|---|---|---|---|
| R1 | **Los datos de entrada están completos** (folio, proveedor, tipo, monto, fecha) | Etapa 1 | Expedientes sin identidad ni responsable |
| R2 | **Un expediente por folio y proveedor** | Etapas 1 y 4 | Que un reenvío abra un segundo pendiente |
| R3 | **El borde del umbral se aprueba**: hasta $500.000 → Aprobado; por sobre → Pendiente | Etapa 5 | Discusiones por $500.000 exactos |
| R4 | **Un monto ausente o ilegible no se interpreta** | Etapas 2 y 3 | Aprobar sobre un número inventado |
| R5 | **Existencia y vigencia del proveedor** antes de aprobar o dejar pendiente | Etapa 4 | Documentos de proveedores que no corresponden |
| R6 | **La respuesta vale si trae los cuatro datos**: folio, decisión, responsable y fecha | Etapa 6 | Decisiones atribuidas a quien no las tomó |
| R7 | **Toda salida deja estado y motivo** | Etapas 2, 3 y 5 | Documentos sin resolver |
| R8 | **El folio que viaja es interno**, no el número de factura del proveedor | Etapas 1, 4 y 5 | Confundir dos facturas 4521 de proveedores distintos |

**Estados.** `Aprobado` · `Pendiente` · `Contingencia`. «No aprobado» es un **motivo**, no un cuarto estado.
**Motivos:** documento (faltante o ilegible) · proveedor (no registrado, no vigente o no se pudo consultar) · decisión (no
aprobado o sin respaldo) · registro (duplicado).

---

## 6. Manejo de errores

**Criterio.** Se muestra la excepción que **obliga al Analista de Adquisiciones o a otro sistema a actuar**. La que el
flujo resuelve por dentro —un reintento, una espera— no se muestra; lo que sí se muestra es qué pasa cuando el reintento
se agota.

| # | Qué falla | Qué hace el flujo | Quién interviene | Qué queda registrado |
|---|---|---|---|---|
| E1 | La escritura en la planilla no quedó | No avanza y devuelve el expediente al inicio de la etapa | **Analista** completa el registro | El expediente, sin cambiar de estado |
| E2 | Falta un dato o es ilegible | Contingencia y solicitud del dato al proveedor | **Analista** resuelve la contingencia | Estado y motivo |
| E3 | El proveedor no existe o no está vigente | Contingencia y cierre del expediente | **Analista** verifica en el registro | Estado y motivo |
| E4 | El registro de proveedores no responde y los reintentos se agotan | Contingencia con el motivo «no se pudo consultar» | **Analista** reintenta o completa manualmente | Estado y motivo |
| E5 | La decisión no es verificable o es ambigua | **No adivina**: deriva | **Analista** revisa y reenvía al decisor | El expediente sigue Pendiente, con su antigüedad |
| E6 | Llega una respuesta repetida del mismo folio | Ignora la segunda y conserva la primera | Nadie | Una sola decisión por expediente |
| E7 | No hay respuesta dentro del plazo | El pendiente se muestra vencido | **Analista** escala | Antigüedad y plazo vencido |

**Regla general.** Ninguna falla es silenciosa: o queda un estado con motivo, o queda una fila en el registro de fallas.
**El flujo no reintenta solo**: si algo quedó a medias, lo levanta el Analista de Adquisiciones.

---

## 7. Salidas del proceso

| Salida | Formato | Destino |
|---|---|---|
| Expediente con estado y motivo | Fila en la planilla | Finanzas y control interno |
| Antigüedad y plazo por pendiente | Campos calculados | Jefatura de Finanzas |
| Aviso de pendiente, con el folio en el asunto | Correo | Buzón de Finanzas |
| Resultado al proveedor | Correo | Proveedor solicitante |
| Solicitud de un dato faltante | Correo | Proveedor solicitante |
| Constancia de lo que no se pudo completar | Registro de fallas | Analista de Adquisiciones |

### Dónde termina cada camino

El tronco fija el final y la rama del caso B lo extiende; el esquema los muestra juntos porque el proceso es uno solo.

| Final | Cuándo | Qué queda |
|---|---|---|
| **Aprobado** | en la etapa 5, cuando el monto no supera el umbral | el expediente cierra en Aprobado: sin aviso a Finanzas ni seguimiento |
| **Pendiente** | después de las etapas 4 y 5 | estado y plazo escritos, y el proveedor notificado: es el único camino con aviso y plazo que medir |
| **Contingencia** | en las etapas 2, 3 o 5 | estado y motivo registrados antes de cerrar, y el Analista de Adquisiciones a cargo de resolverla |

---

## 8. Puntos de intervención humana

| # | Punto | Quién | Qué decide | Lo que el flujo **no** hace |
|---|---|---|---|---|
| H1 | **Aprobar o no aprobar** por sobre el umbral | Jefatura de Finanzas | La decisión de negocio | No aprueba ni autoriza pagos |
| H2 | **Completar el registro** cuando la escritura falló | Analista de Adquisiciones | Cómo se corrige el dato | No decide |
| H3 | **Resolver la contingencia** y verificar el motivo | Analista de Adquisiciones | Si el documento sigue o se cierra | No decide sobre el monto |
| H4 | **Liberar** cuando la decisión no es verificable | Analista de Adquisiciones | Reenviar al decisor | No redacta la decisión por Finanzas |

**El principio que sostiene todo:** *el analista libera, el flujo envía.* Si el analista redactara y enviara la respuesta
al proveedor, volveríamos al proceso manual.

**Lo que deja de hacer el Analista de Adquisiciones:** copiar el aviso, perseguir la respuesta, actualizar la planilla a
mano y adivinar cuáles siguen abiertos. **Lo que sigue haciendo la Jefatura de Finanzas:** decidir.

---

## 9. Alcance y límites

Este esquema no incluye el detalle de implementación —configuraciones, credenciales y pasos internos—: eso corresponde al
Avance 2. Tampoco incluye la digitación previa del documento, que es precondición, ni el pago, que queda fuera del
proceso.

---

**Esquema entregado:** `Diagrama_Arquitectura_Logica_Calbuco.pdf` — seis tarjetas en fila, todas con la misma estructura,
con la continuidad declarada entre una etapa y la siguiente.
