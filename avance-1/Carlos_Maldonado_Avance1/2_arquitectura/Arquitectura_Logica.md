# Arquitectura lógica del caso B — Seguimiento de aprobaciones pendientes

**Qué es este esquema**

- Una vista de alto nivel de la solución: **qué** hace el proceso, con **qué sistemas** y **dónde** decide una persona.
- No muestra el detalle técnico: ni pasos internos, ni configuraciones, ni credenciales. Eso corresponde al Avance 2.
- Se apoya en el proceso futuro ya definido en el análisis, que combina el proceso general de Calbuco con la rama del
  caso B.

## Qué se lee aquí y qué se lee en otro lado

| | Este esquema | El detalle técnico (Avance 2) |
| --- | --- | --- |
| Responde | qué hace el proceso y quién decide | cómo está construido por dentro |
| Detalle | el recorrido del documento, sus decisiones y sus correcciones | cada paso interno del flujo |
| Para quién | jefatura, área usuaria y equipo de desarrollo | quien mantiene el flujo |

**Cómo se lee**

- El documento **recorre una sola línea** de arriba abajo. Cada decisión abre su rama; las que fallan se apartan y
  terminan en un estado o en una persona.
- Entra al esquema lo que **aporta al negocio, consulta a un sistema o toma una decisión**. Lo que sólo mueve datos por
  dentro no se muestra.
- Una falla se muestra cuando **obliga al Analista de Adquisiciones o a otro sistema a actuar**.

---

## 1. Cómo se lee el diagrama

| Forma | Significado |
| --- | --- |
| Rectángulo redondeado gris | Persona que actúa: proveedor, Analista de Adquisiciones o Jefatura de Finanzas |
| Rectángulo azul | Sistema que ejecuta un paso |
| Rombo amarillo | Decisión del proceso: una regla que se evalúa |
| Rectángulo rojo | Contingencia: el expediente queda con estado «Contingencia» y su motivo |
| Rectángulo verde | Final del proceso |

**Cinco decisiones y tres contingencias.** Dos de las decisiones no van a una contingencia sino a una **corrección
manual**: cuando la escritura falla o cuando la decisión recibida no es verificable, el expediente vuelve al Analista y
regresa al mismo punto del recorrido.

**En números:** un expediente por folio y proveedor · cinco decisiones · tres contingencias · dos correcciones manuales ·
un umbral de $500.000 · tres roles y dos estados posibles al cierre, «Aprobado» y «Pendiente».

**Cómo se llaman los sistemas.** El diagrama nombra la herramienta; este texto nombra la función, para que el lector no
dependa de una marca. La correspondencia es una sola:

| En el diagrama | En este texto | Qué aporta al proceso |
| --- | --- | --- |
| `n8n Webhook · Gmail` | Orquestador y canal de entrada | Recibe el aviso del documento |
| `Google Drive` | Almacenamiento del expediente | Deja el documento disponible |
| `Motor Cognitivo IA` | Motor cognitivo | Extrae los datos del documento y de la respuesta |
| `Google Sheets` | Planilla de control | Registra el expediente, el folio, el estado y el plazo |
| `API ERP Calbuco` | Maestro de proveedores | Confirma existencia y vigencia |
| `Gmail` | Canal de correo | Avisa al proveedor y recibe la decisión |

**Por qué la planilla aparece cinco veces.** El **título** de una caja nombra el **sistema**; el **subtítulo** dice **qué
hace en ese paso**. `Google Sheets - Planilla Registro/Control` se repite porque es el mismo sistema en cinco momentos
distintos: registra la fila del documento, crea o actualiza el folio, deja el proveedor relacionado, escribe el estado
«Pendiente» con fecha y plazo, y guarda la decisión con su responsable y su fecha. Repetir el título dice **«siempre es
la misma planilla»**; el subtítulo es el que distingue el paso. Así el diagrama se lee como un rastro: **cada paso deja
algo escrito en un solo lugar.**

---

## 2. Disparador y datos de entrada

**Disparador.** *Llega el aviso con el documento del proveedor.* Ese es el evento de negocio; el esquema muestra que el
recorrido empieza ahí y no en la carga previa del documento.

**Datos de entrada** (sin ellos no hay expediente):

| Dato | Para qué se usa | Si falta |
| --- | --- | --- |
| Folio del documento | Deduplicación: un expediente por folio y proveedor | Se detiene: no se puede registrar |
| RUT/ID del proveedor | Consulta al maestro y aviso | Se detiene |
| Tipo de documento | Contexto de la lectura y del registro | Se detiene |
| Monto total | Regla del umbral | Va a contingencia con su motivo |
| Fecha de aviso | Antigüedad y plazo | Se toma la del registro |

**El proceso arranca cuando llega el documento del proveedor.** El documento trae su propio número, que sirve para
deduplicar, pero **no trae estado**: el estado lo asigna el proceso. Lo que ocurre antes —la carga del documento en el
sistema de origen— no se dibuja en este esquema (§8); lo que **sí** forma parte es la corrección manual del registro
cuando la escritura automática falla, que es otra cosa.

---

## 3. El recorrido del documento

| Paso | Quién o qué actúa | Qué hace |
| --- | --- | --- |
| 1 | Proveedor | Envía el documento |
| 2 | Orquestador · canal de entrada | Recibe el aviso |
| 3 | Almacenamiento del expediente | Deja el documento registrado y disponible |
| 4 | Motor cognitivo | Extrae y estructura los cuatro datos: tipo de documento, RUT/ID, monto y fecha |
| 5 | Planilla de control | Registra la fila del documento |
| 6 | **Decisión: el registro quedó bien** | Si quedó mal, el Analista lo completa a mano y vuelve al registro |
| 7 | Planilla de control | **Asigna el folio del expediente** en su fila |
| 8 | **Decisión: faltan datos o son ilegibles** | Separa el documento legible del que no lo es |
| 9 | Maestro de proveedores del ERP | Consulta si el proveedor existe y está vigente |
| 10 | **Decisión: la relación documento-proveedor es válida** | Tres salidas: válida, no registrado o no vigente, y sin respuesta |
| 11 | Planilla de control | Registra el proveedor relacionado con su documento |
| 12 | **Decisión: el monto supera $500.000** | Decide el camino del expediente |
| 13 | Planilla de control | Escribe el estado: «Aprobado», o «Pendiente» con fecha de aviso y plazo |
| 14 | Canal de correo | Avisa al proveedor, o pide la revisión y decisión a la Jefatura de Finanzas |
| 15 | Canal de correo | Recibe la respuesta de la Jefatura |
| 16 | Motor cognitivo | Extrae la decisión, el responsable y la fecha del cuerpo del mensaje |
| 17 | **Decisión: la decisión registrada es verificable** | Si no lo es, el Analista la reverifica y vuelve al decisor |
| 18 | Planilla de control | Registra la decisión, el responsable y la fecha de respuesta |
| 19 | Canal de correo | Informa al proveedor el resultado |

**El folio no se asigna al recibir el aviso**: se asigna cuando el documento entra en la planilla. Por eso todo lo que
viene después —la consulta al maestro, el estado y el cruce de la respuesta— viaja con ese folio interno.

---

## 4. Las cinco decisiones

| Decisión | Regla | Qué evita |
| --- | --- | --- |
| **¿El registro quedó correctamente en la planilla?** | Si la escritura falló, el expediente no avanza: el Analista completa el registro | Expedientes que siguen sin estar registrados |
| **¿Faltan datos o son ilegibles?** | Sin los cuatro datos no hay expediente válido: va a contingencia con su motivo | Aprobaciones sobre datos inventados |
| **¿La relación documento-proveedor existe y está vigente?** | El proveedor debe tener relación vigente con el documento; este control no existía en el proceso manual | Documentos de proveedores que no corresponden |
| **¿El monto supera $500.000?** | `monto > $500.000` → **Pendiente** · `monto ≤ $500.000` → **Aprobado**. **El borde se aprueba** | Discusión por montos exactos al umbral |
| **¿La decisión recibida es verificable?** | La respuesta vale si trae folio, decisión, responsable y fecha; si no, se deriva | Decisiones atribuidas a quien no las tomó |

**Estados.** `Aprobado` · `Pendiente` · `Contingencia`. «No aprobado» es un **motivo**, no un cuarto estado.
**Contingencia** puede quedar escrito en tres momentos —dato faltante, maestro sin respuesta y proveedor no
vigente—; **Aprobado** y **Pendiente** se escriben una sola vez, al evaluar el umbral.

---

## 5. Las contingencias y las dos correcciones manuales

| Qué pasó | Qué hace el proceso | Quién lo resuelve |
| --- | --- | --- |
| **Dato faltante o ilegible** | Deja la contingencia y pide el reenvío al proveedor | Analista de Adquisiciones |
| **El maestro no responde** | Reintenta; agotados los reintentos, registra el estado «Contingencia» con el motivo | Analista de Adquisiciones |
| **El proveedor no está registrado o no está vigente** | Registra el estado «Contingencia» con su propio motivo | Analista de Adquisiciones |
| **La escritura en la planilla falló** | No avanza; el expediente vuelve al registro | Analista de Adquisiciones, que completa a mano |
| **La decisión recibida no es verificable** | No adivina: devuelve el expediente al decisor | Analista de Adquisiciones, que reverifica |

**Tres motivos distintos, tres caminos distintos.** «No se pudo consultar» no es lo mismo que «no existe», y ninguna de
las dos es «dato ilegible»: el motivo escrito es lo que permite al Analista saber qué hacer sin volver a investigar.

**Ninguna falla es silenciosa.** O queda el estado con su motivo, o vuelve a una persona. El proceso **no reintenta por
su cuenta**: si algo quedó a medias, lo levanta el Analista de Adquisiciones.

---

## 6. Puntos de intervención humana

| Punto | Quién | Qué decide | Lo que el proceso **no** hace |
| --- | --- | --- | --- |
| **Aprobar o no aprobar** por sobre el umbral | Jefatura de Finanzas | La decisión de negocio | No aprueba ni autoriza pagos |
| **Completar el registro** cuando la escritura falló | Analista de Adquisiciones | Cómo se corrige el dato | No decide sobre el monto |
| **Reverificar la decisión** cuando no es verificable | Analista de Adquisiciones | Reenviar al decisor | No redacta la decisión por Finanzas |
| **Resolver la contingencia** y verificar el motivo | Analista de Adquisiciones | Si el documento sigue o se cierra | No decide sobre el monto |

**El principio que sostiene todo:** *el analista libera, el proceso envía.* Si el analista redactara y enviara la
respuesta al proveedor, volveríamos al proceso manual.

**Lo que deja de hacer el Analista de Adquisiciones:** copiar el aviso, perseguir la respuesta, actualizar la planilla a
mano y adivinar cuáles siguen abiertos. **Lo que sigue haciendo la Jefatura de Finanzas:** decidir.

---

## 7. Salidas del proceso

| Salida | Formato | Destino |
| --- | --- | --- |
| Expediente con estado y motivo | Fila en la planilla | Finanzas y control interno |
| Antigüedad y plazo por pendiente | Campos calculados | Jefatura de Finanzas |
| Aviso de pendiente, con el folio en el asunto | Correo | Buzón de Finanzas |
| Resultado al proveedor | Correo | Proveedor solicitante |
| Solicitud de un dato faltante | Correo | Proveedor solicitante |
| Constancia de lo que no se pudo completar | Registro de fallas | Analista de Adquisiciones |

### Dónde termina cada camino

| Final | Cuándo | Qué queda |
| --- | --- | --- |
| **Aprobado** | cuando el monto no supera el umbral | el expediente cierra en Aprobado, y el proveedor recibe el aviso |
| **Pendiente** | cuando el monto supera el umbral | estado, fecha de aviso y plazo escritos, y la Jefatura notificada: es el único camino con aviso y plazo que medir |
| **Contingencia** | cuando falta un dato, el proveedor no corresponde o el maestro no responde | estado y motivo registrados antes de cerrar, y el Analista de Adquisiciones a cargo de resolverla |

---

## 8. Alcance y límites

**Qué no muestra.** El detalle de implementación —configuraciones, credenciales y pasos internos—: eso corresponde al
Avance 2.

**Qué queda fuera del proceso**, y conviene no confundirlo con una corrección:

- **La carga inicial del documento.** El proceso empieza cuando llega el documento del proveedor. Cómo se cargó antes en
  el sistema de origen —quién lo digitalizó, en qué sistema— ocurre antes y no forma parte de esta solución. **El estado
  no viaja con el documento:** lo asigna el proceso, y el primero que puede quedar escrito es «Contingencia».
- **El pago.** El proceso no paga ni autoriza pagos; deja el expediente con su estado y su motivo, y la decisión de
  pagar es de la Jefatura de Finanzas.

**Qué sí forma parte, aunque sea manual.** Cuando la escritura automática en la planilla falla, o cuando la decisión
recibida no se puede verificar, **el Analista de Adquisiciones interviene y completa o reverifica a mano**. No es la
carga inicial del documento: el expediente ya existe, conserva su folio y vuelve al mismo punto del recorrido. Por eso
la corrección manual se dibuja y la carga inicial no.

---

## 9. Qué se construye como subflujo y qué no

**En una frase.** El recorrido tiene **dos puntos** donde no alcanza con hacer algo: hay que **comprobar que se hizo
bien** y, si no, devolvérselo a una persona. Esas dos piezas se construyen aparte y se prueban aparte. El resto del
recorrido ocurre **una sola vez, en un solo lugar**, y queda en el flujo principal.

**Por qué importa, en números.** El proceso mueve **280 documentos por día hábil** y hoy cada uno cuesta **5 minutos** de
trabajo manual. Los dos caminos de corrección son la **única salida que depende de una persona**: si el registro en la
planilla falla, o si la respuesta de Finanzas no se puede verificar, el expediente **no puede quedar sin estado** — se
perdería el rastro del documento y el proveedor quedaría sin respuesta. Aislar esas dos piezas es lo que permite
probarlas sin ejecutar el recorrido completo, y lo que evita que un cambio en una de ellas toque la otra.

**Los dos subflujos del diagrama.**

| Subflujo | Qué comprueba | Si falla |
|---|---|---|
| **Registro verificado** | que la fila del documento quedó escrita en la planilla | el Analista la completa a mano y el expediente **vuelve al registro**, con su folio |
| **Respuesta verificada** | que la decisión de la Jefatura de Finanzas es legible y atribuible a alguien | el Analista revisa y reverifica y el expediente **vuelve a la lectura de la respuesta**, para volver a decidir |

Los dos comparten la misma forma —**comprobar, avisar al Analista con el motivo, esperar y devolver el expediente al
punto donde se detuvo**—, y por eso se construyen con el mismo criterio aunque comprueben cosas distintas.

**Lo que queda en el flujo principal:** la consulta al registro de proveedores del ERP con sus tres reintentos, la
evaluación del umbral de **$500.000**, la asignación del folio y las escrituras que no necesitan comprobación. Cada una
ocurre una sola vez y en un solo punto del recorrido: no se repiten, así que no hay nada que separar.

**En el diagrama.** Los dos recuadros de borde punteado encierran cada subflujo completo —lo que se escribe o se lee, la
comprobación y el retorno al Analista— y el resto de las cajas queda en el flujo principal.
