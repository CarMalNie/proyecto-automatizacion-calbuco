# Avance 2: Registro de las dos ramas de derivación

**Qué documenta:** las dos ramas del `IF` ejecutadas con corridas reales —no diseñadas, ejecutadas— y la frase que
separa lo que este laboratorio puede demostrar de lo que no.

> **Alcance.** Este registro es el de la compuerta de confianza **medida en el flujo aislado de consulta**, que es donde
> el umbral se fijó y donde las dos ramas se ejercitan a voluntad. Las siete salidas del **flujo integrado** —una por
> cada rama de decisión, con su ejecución y su motivo— están en
> [`Carlos_Maldonado_RegistroIntegrado.md`](Carlos_Maldonado_RegistroIntegrado.md).

---

## Qué corridas son la evidencia de esta entrega

Las dos ramas se ejecutaron de nuevo al cerrar la dimensión, con las mismas preguntas que la medición original y el flujo ya construido:

| Corrida | Pregunta | Distancia | Rama | Evidencia |
|---|---|---|---|---|
| `291` | sobre el umbral de monto | **0,1634** | responde citando `POL-01` | `3_base-conocimiento/Pruebas/consulta-responde/` |
| `292` | sobre plazos de entrega | **0,4295** | deriva con la distancia en el motivo | `3_base-conocimiento/Pruebas/consulta-deriva/` |

Las corridas `213` y `215` que se describen a continuación son las de la **medición original**, cuando se fijó el umbral. Las de arriba son las que quedan como evidencia en las carpetas, con captura, salida y datos de la ejecución. Las distancias coinciden dentro de la repetibilidad de ±0,006.

## Corrida 1 · rama de derivación (ejecución **213**)

| Dato | Valor |
|---|---|
| Workflow | `Calbuco 11.9 Consulta de similitud` |
| Ejecución | **#213** · `Succeeded` · 1,229 s |
| Pregunta | `¿Cuánto demora el reembolso de una devolución?` |
| Documento más cercano | `[POL-01 \| Política de umbral \| v1]` |
| **Distancia** | **0,455417897848875** |
| Umbral | 0,35 → **supera** → rama `true` |

Salida del nodo `Derivar`:

```json
{
  "estado": "Contingencia",
  "disparador": "baja_confianza",
  "destino": "Adquisiciones",
  "documento_mas_cercano": "[POL-01 | Política de umbral | v1]",
  "motivo": "La distancia del documento más cercano (0.4554) supera el umbral de confianza (0.35), falta o está desactualizada la normativa sobre esta consulta."
}
```

El `motivo` **cita el valor real** que disparó la derivación (0,4554) y el umbral contra el que se comparó (0,35). No
es un texto genérico: si mañana la distancia fuera 0,36, el motivo diría 0,36.

## Corrida 2 · rama de confianza suficiente (ejecución **215**)

| Dato | Valor |
|---|---|
| Workflow | `Calbuco 11.9 Consulta de similitud` |
| Ejecución | **#215** · `Succeeded` · 3,471 s |
| Pregunta | `¿A partir de qué monto un documento queda pendiente de aprobación?` |
| Documento más cercano | `[POL-01 \| Política de umbral \| v1]` |
| **Distancia** | **0,16391446199426485** |
| Umbral | 0,35 → **no supera** → rama `false` |

El documento recuperado entra al prompt del agente (verificado en el panel de entrada: el texto completo de `POL-01`
está dentro del prompt enviado al modelo). Salida del `AI Agent`:

```
Un documento queda pendiente de aprobación cuando su monto total es mayor a $500.000.

[POL-01 | Política de umbral | v1]
```

La respuesta usa **solo** el documento recibido y lo **cita por su identificador**: se puede rastrear de dónde salió
cada afirmación, que es lo que un registro de decisiones necesita.

---

## Lo que las dos corridas demuestran

| Verificación exigida por la práctica | Cómo se cumplió |
|---|---|
| Las **dos ramas** del `IF` con ejecuciones reales | ejecución **213** (derivación) y **215** (respuesta) |
| El prompt de entrada contiene **el texto real** del documento | panel de entrada del `AI Agent` en la 215 |
| El `motivo` de la derivación cita **el dato que la disparó** | `0.4554` y `0.35` dentro del `motivo` |
| Distinguir **mecanismo** de **calidad semántica** | la frase de abajo |

---

## La frase de la Parte 5

> **Lo verificado:** el mecanismo funciona de punta a punta — la consulta de similitud corre contra la tabla propia con
> vectores generados contra el endpoint de embeddings, el umbral está medido sobre este corpus, y las dos ramas se
> ejecutaron con corridas reales. La separación del corpus también está medida: las preguntas cubiertas caen entre 0,158
> y 0,290, las que no están cubiertas entre 0,430 y 0,456, y el umbral de 0,35 vive en esa banda de 0,14.
>
> **Lo que no se puede afirmar:** que cualquier pregunta futura quede bien ubicada, ni que la respuesta final del agente
> sea fiel al documento en todos los casos. Con cuatro documentos y una consulta concreta se puede comprobar la
> respuesta; afirmar la pertinencia general exigiría un conjunto de preguntas de referencia con respuestas esperadas,
> que este laboratorio no tiene.

## Una observación sobre la repetibilidad

La misma pregunta del umbral dio **0,158** en una corrida y **0,1639** en otra: el proveedor no devuelve el vector
idéntico al último decimal. La variación medida es de **~0,006**, diez veces menor que el margen del umbral (0,06). El
umbral tolera esa variación; un umbral copiado sin margen no la toleraría.

Por eso el registro de la 11.3 ya había concluido que **la estabilidad se demuestra repitiendo, no fijando
`temperature`**: en Gemini 3.x ese parámetro se ignora en silencio.

## Cómo se registra una derivación

El registro de una derivación conserva **los cuatro datos del documento** y **la decisión**:

| Qué guarda | De dónde sale |
|---|---|
| Tipo de documento, identificador del emisor, monto y fecha | la extracción, ya normalizada |
| Estado del documento, destino y motivo | la compuerta que derivó o el nodo de aprobación |

El **estado del proveedor no se guarda** como dato del documento. Es la información con la que el agente decide, vive en el maestro del ERP y se consulta cada vez; copiarlo al documento sería guardar dos veces un dato que cambia en el ERP sin que el documento se entere. Su efecto queda escrito donde corresponde: en el motivo («Proveedor suspendido segun el maestro del ERP»).

Lo que falta, y se declara acá para no confundirlo con un olvido: **el registro todavía no escribe en la base**. Hoy deja los campos en la ejecución del flujo. Escribirlos exige un nodo que ejecute el alta o la actualización sobre `documentos`, y eso es parte del Avance Final: cada estado nuevo que se quiera persistir necesita su propia sentencia, y con seis ramas de decisión eso es una pieza en sí misma.

---

## Qué no hace este registro

| No hace | Por qué | Dónde se resuelve |
|---|---|---|
| No envía correos | el aviso de este avance es un **mensaje informativo** que queda en la ejecución: sin destinatario, asunto ni cuerpo | Avance Final, con las direcciones reales de cada rol |
| No escribe en la base | el registro deja los campos en la ejecución; escribir exige una sentencia por cada estado | Avance Final: un nodo de alta o actualización |
| No lee la respuesta de Jefatura de Finanzas | interpretar esa respuesta y continuar el circuito es el caso B completo | Avance Final: el **segundo agente de IA**, el que distingue aviso, consulta de estado y respuesta de Finanzas |
| No atiende el reclamo | el reclamo se señala y se entrega: está fuera del caso general y del caso B | `Area de Reclamos` |
| No autoriza ni ejecuta pagos | el flujo clasifica estados y entrega; el dinero no está en su alcance | `Area de Finanzas`, fuera de este proceso |

Los cinco puntos están fuera por decisión, no por falta de tiempo: cada uno agrega una responsabilidad que no corresponde al flujo que extrae y verifica documentos.
