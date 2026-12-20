# Diagramas del documento técnico

| Figura | Diagrama | Archivo | Versión interactiva |
|---|---|---|---|
| Figura 1 | AS-IS | `Figura_1_AS-IS_Calbuco.png` | — |
| Figura 2 | TO-BE | `Figura_2_TO-BE_Calbuco.png` | — |
| Figura 3 | Arquitectura lógica | `Figura_3_Arquitectura_Logica_Calbuco.png` | `Figura_3_Arquitectura_Logica_Calbuco.html` |
| Figura 4 | Modelo E-R | `Figura_4_Modelo_ER_Calbuco.png` | `Figura_4_Modelo_ER_Calbuco.html` |

## Qué muestra cada uno

- **Figura 1 · AS-IS**: proceso actual con tareas atómicas y cuellos de botella medibles; la consulta de vigencia
  del proveedor es manual.
- **Figura 2 · TO-BE**: proceso propuesto con las tareas nuevas —correo, segundo agente, tickets, Error Workflow—
  y el responsable de cada excepción; «Enviar ticket» es el correo al Analista de Adquisiciones cuando un problema
  solo lo resuelve un humano.
- **Figura 3 · Arquitectura lógica**: la construida en el workflow final (`Calbuco - Flujo Final`, 57 nodos, con
  sus subflujos), incluidas las excepciones y la ruta de error.
- **Figura 4 · Modelo E-R**: base relacional `calbuco` con `proveedores`, `documentos`, `responsables`,
  `respuestas_finanzas`, `tickets` y `registro_logs` (`../../1.flujo_automatizado_completo/schema/schema.sql`).
