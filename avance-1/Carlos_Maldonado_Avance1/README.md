# Avance 1: Carlos Maldonado

## Mi proceso

Se propone automatizar el **seguimiento de las aprobaciones pendientes** de Distribuidora Calbuco SpA (caso B): los
documentos de proveedores que superan los $500.000 quedan registrados en una planilla con estado «Pendiente» y requieren
la decisión de la Jefatura de Finanzas, de modo que hoy el aviso, el seguimiento de la respuesta y el registro de la
decisión se realizan manualmente desde Adquisiciones.

**Alcance.** El sistema no paga ni autoriza pagos, y no aprueba: deja el expediente registrado, **le asigna su estado** y
avisa. La carga inicial del documento en el sistema de origen queda fuera del alcance: el proceso arranca cuando el
documento llega, y el estado —«Aprobado», «Pendiente» o «Contingencia»— lo asigna el propio proceso.

## Contenido de la entrega

1. **Análisis AS-IS y TO-BE** — `1_analisis/Analisis_AS-IS_TO-BE.md`. El documento escrito describe los pasos del proceso,
   los actores y sistemas, las entradas y salidas, y qué cambia con la automatización.

   - **1.1 AS-IS** — `Diagrama_AS-IS_Calbuco.png`: cómo funciona hoy, con siete notas de problema medibles —capacidad,
     errores, retrabajo, espera y trabajo manual—.
   - **1.2 TO-BE** — `Diagrama_TO-BE_Calbuco.png`: cómo funcionaría automatizado, con las mejoras que responden a cada
     problema y dos controles que sostienen la trazabilidad; cierra con qué sigue necesitando al Analista de Adquisiciones
     o a la Jefatura de Finanzas.
2. **Matriz de priorización y ROI** — [Planilla Matriz y ROI](https://drive.google.com/drive/folders/1TGYgKNqLVDHvoGB55sq_Cljvsyt74X-J?usp=sharing),
   en la carpeta de Drive. Tiene tres pestañas: **matriz de priorización** (tres oportunidades × cinco criterios, con su
   justificación), **ROI y payback** con su sensibilidad, y **decisión y riesgos**.
   **Puntaje total 15 de 20** (factibilidad 4 · impacto 4 · retorno 4 · plazo 3) y **riesgo 3, fuera de la suma**: los
   montos y los RUT son datos de terceros y la aprobación de un pago siempre es de la Jefatura de Finanzas. Las otras dos
   oportunidades se puntúan pero no se monetizan, porque no hay cifras de inversión ni de operación para el tronco ni
   para el control de vigencia; el **ahorro neto de $179.667 al mes, payback de 5,8 meses y ROI de 105 % a doce meses**
   corresponden a la oportunidad elegida.
3. **Arquitectura lógica** — `2_arquitectura/Arquitectura_Logica.md` y el esquema en
   `2_arquitectura/Diagrama_Arquitectura_Logica_Calbuco.pdf`. Muestra el **recorrido del expediente en diecinueve pasos**
   —recepción del aviso, respaldo del documento, extracción de los cuatro datos, registro con su folio, control de
   integridad, validación del proveedor, evaluación del monto y decisión de la Jefatura—, con **cinco decisiones, tres
   contingencias y dos correcciones manuales**; cada caja dice qué sistema actúa y qué deja escrito en la planilla.
   Incluye los roles que intervienen, las reglas de negocio —entre ellas el umbral de **$500.000**, que se aprueba en el
   borde—, **qué pasa cuando un servicio falla** y los cuatro puntos donde interviene el Analista de Adquisiciones o la
   Jefatura de Finanzas, y en el §9 **qué se construye como subflujo** —los dos recuadros punteados: el **registro
   verificado** y la **respuesta verificada**, cada uno con su retorno al Analista— y qué queda en el flujo principal.
4. **Comparación Make y n8n** — `3_comparacion/Comparacion_Make_vs_n8n.md`: ocho criterios ponderados sobre un máximo de
   90 puntos, que dan **72 para n8n y 61 para Make**. **Recomendación: n8n instalado en la infraestructura de la
   empresa**, porque gana en alojamiento y datos, en costo a volumen creciente y en flexibilidad de código; la condición
   que la sostiene es que **TI se haga cargo de su operación**, y si no se cumple, la recomendación cambia a Make. La
   comparación es previa a la implementación: se decide con las restricciones del cliente, no con lo que ya exista.
5. **Workflow de Calbuco** — `4_workflow/Carlos_Maldonado_WorkflowCalbuco.json` (sin claves) y las **cinco pruebas** en
   capturas de pantalla: `Evidencia_1_Aprobado.png`, `Evidencia_2_Pendiente.png`,
   `Evidencia_3_Contingencia_dato.png`, `Evidencia_4_Borde.png` y `Evidencia_5_Contingencia_429.png`. El detalle de cada
   prueba está en `4_workflow/Evidencias_respuestas_webhook.md`.

   **Ruta de falla:** si la consulta al registro de proveedores falla, el flujo no se detiene. El documento cierra en
   «Contingencia» con su motivo, y ninguna petición queda sin respuesta.

## Cómo probar el workflow

1. **Importar y asignar la credencial.** En n8n, *Workflows → Import from File* y elegir
   `Carlos_Maldonado_WorkflowCalbuco.json`. El archivo trae la credencial del nodo de consulta por **nombre**
   (`API Lab Calbuco`), no la clave: hay que crearla o seleccionarla en esa instancia.
2. **Publicar y levantar el entorno.** Activar el workflow y, desde la carpeta del laboratorio, ejecutar
   `docker compose up -d`; esperar unos 15 segundos hasta que el editor y el servicio de pruebas respondan.
3. **Enviar un documento.** `POST http://localhost:5690/webhook/calbuco-documento` con el cuerpo
   `{"documento": "Factura 4521", "proveedor": "P-101", "monto_total": 1250000}`. Se espera `HTTP 200` y
   `"estado": "Pendiente"`; con `monto_total: 500000` responde `"estado": "Aprobado"`, porque el borde del umbral se
   aprueba.

## Adaptación a mi proyecto

El workflow común ya resuelve el caso: recibe el documento, consulta un dato externo, decide por reglas y responde.
Ingresa un aviso con folio, RUT/ID, tipo, monto y fecha; el dato externo es el registro de proveedores del ERP. Se
mantiene el umbral —más de $500.000 queda Pendiente y el borde se aprueba— y se agregan la verificación de vigencia, la
deduplicación por folio y proveedor y la decisión en cuatro datos. Si la consulta al registro de proveedores del ERP
falla —401, 404, 429 o 500—, se reintenta hasta tres veces y, si persiste, el documento cierra en «Contingencia» con el
motivo «No se pudo consultar al proveedor». La intervención humana queda en dos puntos: la aprobación por sobre el
umbral, en la Jefatura de Finanzas; la liberación, en el Analista de Adquisiciones.

## Qué no pude completar

**Nada.** Todo lo previsto en el alcance quedó completo: los dos diagramas, la planilla con la matriz y el ROI, la
arquitectura lógica y su esquema, la comparación de herramientas y el workflow publicado con sus cinco pruebas.

Los supuestos de alcance están declarados y acotados —el documento llega sin estado y el proceso se lo asigna, el
proveedor envía el adjunto y el pago queda fuera del proceso—, así que no queda trabajo pendiente dentro de ese alcance.
