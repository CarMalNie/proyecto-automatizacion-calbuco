# Análisis AS-IS y TO-BE — Caso B, seguimiento de aprobaciones pendientes

**Qué contiene este archivo.** El análisis escrito que acompaña a los dos diagramas: los pasos del proceso, los actores y sistemas, las entradas y salidas, los problemas medibles del proceso actual y qué cambia con la automatización, incluyendo qué queda automatizado y qué sigue requiriendo al Analista o a la Jefatura de Finanzas.

**Diagramas de esta carpeta.**

| Archivo | Qué muestra |
|---|---|
| `Diagrama_AS-IS_Calbuco.png` | Proceso actual: el caso general de Calbuco **combinado** con la rama del caso B, con siete notas de problema |
| `Diagrama_TO-BE_Calbuco.png` | Proceso propuesto: el mismo alcance combinado, con las mejoras en verde y los dos controles en negro |

---


## El proceso de referencia y el recorte del caso B

Antes del caso B está el proceso de Calbuco: cinco pasos, **280 documentos por día hábil**, **5 minutos por documento**.
Ése es el proceso de referencia. **El caso B es un corte de ese proceso, no otro proceso**: el tronco es común a toda la
operación, y la bifurcación es el umbral de $500.000, donde el documento queda «Pendiente» y pasa a la Jefatura de
Finanzas. Por eso los dos diagramas muestran el proceso general con la rama del caso B incorporada.

## 1. Delimitación del proceso

| | |
|---|---|
| **Empresa** | Distribuidora Calbuco SpA — mayorista de insumos industriales, 14 sucursales, montos en CLP, IVA 19 % |
| **Proceso elegido** | **Seguimiento de aprobaciones pendientes** (caso B) |
| **Dispara el proceso** | Un documento registrado que **supera el umbral** y queda **Pendiente** |
| **Entrega al final** | El **estado actualizado** del pendiente, con la **decisión registrada**, quién la tomó y cuándo |
| **Precondición declarada** | El documento ya está **registrado en la planilla de control** y marcado Pendiente. La extracción del documento desde el correo pertenece al **proceso base**, no a este proceso |
| **Fuera de alcance** | **El pago** (lo excluye el caso) y la corrección del documento original |

**Métrica del proceso:** **antigüedad de los pendientes** · tiempo de preparación y
seguimiento.

---

## 2. AS-IS — cómo funciona hoy (cinco pasos)

1. La **analista de Adquisiciones** registra el documento en la **planilla de control** y, si el monto supera el
   umbral, lo marca **Pendiente**.
2. **Avisa a la Jefatura de Finanzas por correo**, adjuntando el antecedente del documento.
3. La **Jefatura de Finanzas** revisa los antecedentes y **responde por correo** con su decisión.
4. La analista **busca el registro** en la planilla, **anota la decisión** y la fecha de respuesta.
5. **Vuelve a consultar** la lista de pendientes para saber cuáles siguen abiertos: el seguimiento es manual y no
   tiene recordatorio.

### Actores y sistemas del AS-IS

| Elemento | Rol |
|---|---|
| **Analista de Adquisiciones** | Registra, avisa, persigue la respuesta y actualiza el estado |
| **Jefatura de Finanzas** | **Decide** sobre los montos que superan el umbral |
| **Casilla de correo** | Canal del aviso y de la respuesta |
| **Planilla de control** | Único registro del estado; archivo interno del área |
| **Maestro de proveedores (ERP)** | Vigencia del proveedor, si alguien la consulta manualmente |

### Entradas y salidas del AS-IS

| Entrada | Quién la produce | Salida | A dónde va |
|---|---|---|---|
| Documento del proveedor con su folio, RUT/ID, tipo y monto | Proveedor solicitante | Registro del documento con su estado en la planilla | Planilla de control |
| Instrucción de aviso | Analista de Adquisiciones | Aviso con el antecedente del documento | Casilla de la Jefatura de Finanzas |
| Decisión de la Jefatura | Jefatura de Finanzas | Estado actualizado y fecha de respuesta | Planilla de control |
| Consulta de los pendientes abiertos | Analista de Adquisiciones | Respuesta al proveedor | Casilla del proveedor |

### Problemas medibles del AS-IS

| # | Problema | Dato |
|---|---|---|
| P1 | **No se sabe qué documentos requieren decisión ni cuáles siguen pendientes** sin recorrer la planilla | 220 pendientes/mes |
| P2 | **La antigüedad no se mide**: la planilla guarda el estado, no cuánto lleva esperando | sin campo de antigüedad |
| P3 | **Avisos duplicados** abren el mismo pendiente más de una vez | el caso lo documenta |
| P4 | **La espera se confunde con el trabajo**: 2 días hábiles de la jefatura conviven con el trabajo activo de la analista | 10 min activos por pendiente |
| P5 | **La decisión no tiene respaldo verificable** de quién la tomó ni por qué canal | sin evidencia de autoría |
| P6 | Un monto **ausente o ilegible** queda en un limbo: ni se aprueba ni se puede dejar pendiente por monto | regla R3 del caso |

---

## 3. TO-BE — cómo funcionaría automatizado (cinco pasos)

1. **Recibe el aviso** del documento pendiente, con folio, proveedor, monto total y fecha de aviso.
   *Precondición: el documento ya está registrado.*
2. **Verifica que el aviso traiga los datos necesarios** y **consulta al registro de proveedores** si el proveedor
   existe y mantiene una relación vigente, con un tratamiento definido para cada falla del servicio.
3. **Aplica la regla del umbral**: monto **mayor a $500.000** → **Pendiente** y aviso a Finanzas · monto **igual o
   menor a $500.000** → no genera pendiente (el borde **se aprueba**) · monto **ausente o ilegible** →
   **Contingencia**.
4. **Registra el pendiente** con fecha de aviso y estado, **deduplicando por folio + proveedor** para que un aviso
   repetido no abra un segundo pendiente.
5. **Captura la decisión** de la Jefatura por un **canal interno verificable**, actualiza estado, fecha de respuesta y
   **quién decidió**. Si la instrucción es **ambigua** o la decisión **carece de respaldo**, **deriva al Analista**.
   El sistema calcula y expone la **antigüedad** de cada pendiente.

### Qué cambia respecto del AS-IS

| | AS-IS | TO-BE |
|---|---|---|
| Aviso a Finanzas | Lo escribe la analista | Lo emite el flujo, con los datos del aviso |
| Registro del pendiente | Manual, sin deduplicar | Automático, deduplicado por folio + proveedor |
| Consulta de vigencia | Manual, si se hace | Consulta a la API con rutas de falla definidas |
| Antigüedad | No se mide | Campo calculado y expuesto |
| Decisión | Correo suelto | Canal verificable, con autoría y fecha |
| **Decisión de negocio** | **Jefatura de Finanzas** | **Jefatura de Finanzas — no cambia** |
| Casos ambiguos | Los resuelve la analista | **Derivación explícita al Analista** |

**Qué deja de hacer el Analista:** copiar el aviso, perseguir la respuesta, actualizar la planilla manualmente y adivinar
cuáles siguen abiertos.
**Qué sigue haciendo la Jefatura de Finanzas:** **decidir**. Y una excepción con nombre propio: cuando dos pendientes
del mismo proveedor podrían corresponder al mismo aviso, resuelve el Analista, no el flujo.

### Actividades automatizadas y actividades con intervención humana

| Actividad | Quién la ejecuta en el TO-BE | Por qué |
|---|---|---|
| Descargar y almacenar el documento, abrir el folio interno | Automatizada | No requiere criterio |
| Leer el documento y extraer tipo, RUT/ID, monto y fecha | Automatizada (motor cognitivo) | Sólo interpreta lo que no es legible por máquina |
| Consultar el maestro y verificar existencia y vigencia | Automatizada | Consulta determinista con rutas de falla definidas |
| Aplicar el umbral y registrar el estado | Automatizada | Regla escrita, sin ambigüedad |
| Emitir el aviso, calcular la antigüedad y el plazo | Automatizada | Trabajo repetitivo y medible |
| Leer la respuesta y emparejarla por folio | Automatizada (motor cognitivo) | La comprobación de los cuatro campos es mecánica |
| **Decidir si se aprueba** por sobre el umbral | **Jefatura de Finanzas** | Decisión de negocio que el sistema no toma |
| **Completar el registro** cuando la escritura falló | **Analista de Adquisiciones** | Corrige el dato, no la decisión |
| **Resolver la contingencia** y verificar el motivo | **Analista de Adquisiciones** | Resuelve lo ambiguo o lo excepcional |
| **Liberar** cuando la decisión no es verificable | **Analista de Adquisiciones** | Reenvía al decisor; no redacta la decisión |
| Enviar el resultado al proveedor | Automatizada | Lo dispara la decisión ya registrada |

---

