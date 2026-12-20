# 5. Presentación

Presentación del Avance Final para la demo (puede ser grabada).

| Pieza | Formato | Enlace |
|---|---|---|
| Presentación | HTML/CSS/JS (10 diapositivas, 16:9, sin dependencias externas salvo la tipografía) | [`presentacion/index.html`](presentacion/index.html) |
| Video demo | MP4 | [carpeta de Drive](https://drive.google.com/drive/folders/1xK7LE7Q6jiQ-AIAlaHefi5i8xcpsJLrI) |

## Presentación HTML/CSS/JS

`presentacion/index.html` es un deck que sigue la estructura de `Plantilla_Presentacion_Final.pptx` con el
diseño del deck de AWS (slate-950 + teal).

| # | Diapositiva | Contenido |
|---|---|---|
| 1 | Portada | Proyecto Integrador, título «Automatización del Seguimiento de Aprobaciones Pendientes (Caso B)», frase de a quién ayuda y cómo, logos **Calbuco**, **Skillnest** y **Banco de Chile**, autor y fecha |
| 2 | 01 Problema · AS-IS | A quién afecta, dónde se demora y diagrama **AS-IS con zoom** |
| 3 | 01 Problema · TO-BE | Qué cambia, quién interviene y diagrama **TO-BE v13 con zoom** |
| 4 | 02 Arquitectura | «Inicio y recorrido» (Inicio · Procesamiento general · Procesamiento Caso B), «Resultado y registro» y **arquitectura lógica (Figura 3) con zoom** |
| 5 | 03 Retorno de la inversión | ROI 105 % a 12 meses, recuperación 5,8 meses, cálculo y supuestos, y gráfico de horas activas al mes (36,7 h → 7,3 h) y de recuperación |
| 6 | 04 Demostración en vivo | URL activa editable, los tres pasos con los datos reales del caso (entrada, ejecución, resultado) y la cadena de nodos del caso principal |
| 7 | 04 Demostración en vivo · falla | Falla elegida (correo sin adjunto, prueba N° 5, DOC-0006), ruta de recuperación, evidencia del resultado y la cadena de la ruta de error |
| 8 | 05 Retrospectiva | Qué salió mejor, qué costó y por qué, qué haríamos distinto |
| 9 | 06 Plan de mejoras | 16/16 componentes cerrados, las dos prioridades con causa y acción, y línea de tiempo (Hoy · Primer trimestre) |
| 10 | Cierre | Beneficio demostrado, banda de indicadores (105 %, 5,8 meses, 29,3 h, 16/16) y enlaces a repositorio, pruebas, documentación, backlog, presentación y video |

Cada diapositiva de contenido lleva en el encabezado el logo de Calbuco junto a los de Skillnest y Banco de Chile.

**Controles**: `←` `→` (o `Espacio`) navegan · `Home` / `End` van al inicio y al final · `Z` abre el diagrama de la
diapositiva activa · `Esc` cierra el visor. En el visor: rueda del mouse o doble clic para zoom, arrastre para
mover, `+` `−` `0` y flechas con el teclado, y botones **−** / **+** / **Ajustar** / **Cerrar** en la barra.

El campo **URL activa** de las diapositivas 6 y 7 es editable en el momento de la demo (`contenteditable`): se pega
ahí la URL del túnel y se abre en el navegador. Plan B declarado en la documentación: `localhost:5690`.

## Contenido

1. **Problema y solución**: seguimiento de aprobaciones de documentos de proveedores con umbral de $500.000;
   `Calbuco - Flujo Final` (57 nodos) y sus subflujos publicados.
2. **Arquitectura y datos**: dos bases en dos contenedores (`postgres` relacional con `proveedores`, `documentos`,
   `responsables`, `respuestas_finanzas`, `tickets`, `registro_logs`; `pgvector` con `conocimiento_calbuco`, 7 POL y
   umbral 0,38).
3. **Demo en vivo**: camino principal del Caso B (documento de proveedor > $500.000 → `Pendiente` → aviso a la
   Jefatura de Finanzas → respuesta de la Jefatura → `Aprobado`; caso real DOC-0018, Factura 004590 por $612.400) y
   **una falla provocada y su ruta de error activándose de verdad**: correo de proveedor **sin adjunto**
   (`Sin documento` → `Contingencia` · Adquisiciones · `sin_documento` → ticket al Analista → logs
   `estado_decidido` y `ticket_enviado`), con la falla de negocio probada como segunda evidencia (respuesta sobre un
   documento ya `Aprobado` → `Fuera de estado` → Error Workflow → log `error_flujo`).
4. **Registro de pruebas**: cinco funcionales y tres de error, con esperado antes y obtenido (ver
   [`../3.pruebas_ejecucion_flujo/Pruebas_Ejecucion_Flujo.md`](../3.pruebas_ejecucion_flujo/Pruebas_Ejecucion_Flujo.md)).
   Límites declarados: modelo de la capa gratuita **Gemini 3.1 Flash Lite** (429/503, sin SLA) mitigado con retry
   3×1000 ms y ruta `modelo_no_disponible`; falsos positivos de contenido del RAG; respuesta sin folio ni hilo
   coincidente.
5. **Retrospectiva**: qué funcionó mejor de lo esperado (control de correos repetidos y de quién puede responder a un
   aviso), qué costó más de lo previsto (el `Agente Finanzas` aprobó sin firma el DOC-0010: la línea de nómina del
   User Message se leía como si estuviera en el cuerpo; se corrigió iterando el prompt con pruebas) y qué haríamos
   distinto (definir primero las reglas de validación y después lo que se entrega al modelo).
6. **Roadmap**: dos prioridades con causa y acción — extender el flujo a los casos A, C y D reutilizando la
   validación de identidad, las reglas por política y los tickets; y manejar de forma controlada la respuesta de
   Finanzas sin folio ni hilo coincidente (`respuesta_sin_documento` en lugar de `Fuera de estado`).
