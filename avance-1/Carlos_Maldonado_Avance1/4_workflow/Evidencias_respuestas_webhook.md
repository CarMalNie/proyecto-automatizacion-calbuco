# Evidencias del flujo · cinco pruebas

Se ejecutaron cinco pruebas sobre el flujo publicado, cada una con un documento distinto, contra el registro de
proveedores del entorno de pruebas. Cada prueba tiene su captura de pantalla en esta carpeta, con el cuerpo enviado, el
estado devuelto y el tiempo de respuesta.

## Las cinco pruebas

| # | Documento | Proveedor | Monto | Estado devuelto | Captura |
|---|---|---|---|---|---|
| 1 | OC-9102 | P-101 | $320.000 | **Aprobado** | `Evidencia_1_Aprobado.png` |
| 2 | Factura 4521 | P-101 | $1.250.000 | **Pendiente** | `Evidencia_2_Pendiente.png` |
| 3 | Corrupto | P-101 | ausente | **Contingencia** — «Dato faltante o ilegible: monto» | `Evidencia_3_Contingencia_dato.png` |
| 4 | Borde | P-101 | $500.000 | **Aprobado** | `Evidencia_4_Borde.png` |
| 5 | OC-9300 | P-429 | $1.250.000 | **Contingencia** — «No se pudo consultar al proveedor» | `Evidencia_5_Contingencia_429.png` |

## Qué prueba cada caso

- **Prueba 1 — bajo el umbral.** $320.000 no supera los $500.000: el documento se aprueba sin pasar por Finanzas.
- **Prueba 2 — sobre el umbral.** $1.250.000 queda «Pendiente» y sigue el camino de la Jefatura de Finanzas.
- **Prueba 3 — monto ausente.** Sin monto no hay forma de evaluar la regla, así que el documento va a Contingencia con
  el motivo que identifica la causa. No se aprueba ni se rechaza: se deja registrado para que el Analista de Adquisiciones
  lo resuelva.
- **Prueba 4 — el borde del umbral.** $500.000 exactos se aprueban. La regla es «superior a $500.000», no «igual o
  superior», y esta prueba es la que lo fija.
- **Prueba 5 — servicio de consulta caído.** El registro de proveedores no responde; el flujo reintenta y, agotados los
  intentos, cierra el documento en Contingencia con su motivo.

## La ruta de falla, en detalle

La prueba 5 es la que muestra qué pasa cuando un servicio externo falla:

| Aspecto | Comportamiento |
|---|---|
| Reintentos | tres intentos, con una espera de 1.000 ms entre cada uno |
| Tiempo total de la respuesta | **2,43 s** — es el reintento funcionando, no una demora |
| Efecto sobre el documento | queda registrado en Contingencia, con el motivo «No se pudo consultar al proveedor» |
| Efecto sobre el que envía | recibe `200` con el estado: la petición no se pierde ni se duplica |

El tiempo total de la respuesta en la prueba 5 —2,43 s— es la evidencia de los tres intentos: el flujo insistió antes de
cerrar el documento en Contingencia.

## Cómo replicarlas

1. Levantar el entorno y publicar el flujo (instrucciones en «Cómo probar el workflow», en el README).
2. Enviar `POST` a `http://localhost:5690/webhook/calbuco-documento` con el cuerpo de cada caso.
3. Comparar la respuesta con la columna «Estado devuelto» de la tabla.

Un documento sin estado registrado no existe para este proceso: en los cinco casos, incluso cuando algo falla, la
respuesta deja el estado y el motivo.
