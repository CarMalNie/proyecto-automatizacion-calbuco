# Comparación Make y n8n

## 1. La comparación, en ocho líneas

> Se compararon Make y n8n con ocho criterios: alojamiento y datos, costo, flexibilidad de código, curva de aprendizaje y
> perfil del equipo, versionamiento, operación y soporte, ecosistema y agentes de IA. Cada criterio se ponderó según lo que
> el caso exige: la matriz da **72 para n8n y 61 para Make sobre un máximo de 90**.
>
> - **n8n** gana en **alojamiento y datos** —los RUT y los montos no salen de la infraestructura de Calbuco—, en **costo a
>   volumen creciente** —no cobra por operación— y en **flexibilidad de código**.
> - **Make** gana en **operación y soporte**, en **curva de aprendizaje** y en **ecosistema**.
>
> **Se recomienda n8n instalado en la infraestructura de la empresa**, con una condición: que TI se haga cargo de su
> operación. Si esa condición no se cumple, la recomendación cambia a Make, que entrega la operación resuelta y cobra por
> operación.

---

## 2. Los ocho criterios evaluados

| # | Criterio | Qué se evalúa |
|---|---|---|
| 1 | **Alojamiento y datos** | Dónde se procesan y se guardan los datos, y si pueden o no salir de la empresa |
| 2 | **Costo** | Cuánto cuesta operar a volumen creciente, no sólo el precio de la licencia |
| 3 | **Flexibilidad de código** | Cuánto se puede programar cuando la regla no viene resuelta en un módulo |
| 4 | **Curva de aprendizaje y perfil del equipo** | Cuánto tarda en manos de quien lo va a mantener |
| 5 | **Versionamiento y trabajo en equipo** | Si los flujos se pueden guardar, comparar y volver a una versión anterior |
| 6 | **Operación y soporte** | Quién responde si el flujo se detiene un día |
| 7 | **Ecosistema** | Si existen conectores para los sistemas que se usan y qué pasa cuando no existen |
| 8 | **Agentes de IA** | Qué capacidad ofrece cada herramienta para integrar modelos de lenguaje |

## 3. Por qué cada criterio pesa lo que pesa

El peso va de 1 a 3 y depende del caso: no es una preferencia del equipo técnico, sino la importancia que cada criterio
tiene para quien va a usar el sistema.

| Criterio | Peso | Por qué ese peso en este caso |
|---|---|---|
| Alojamiento y datos | **3** | Los RUT y los montos son datos sensibles de terceros y TI exige que se procesen dentro de su propia infraestructura. Como esos datos no deben salir de la empresa, el criterio tiene un peso decisivo: si salen, ningún otro puntaje lo compensa |
| Costo | **3** | El volumen crece 180 % en doce meses, así que el costo por operación se multiplica; el criterio pesa por lo que va a costar operar, no por lo que cuesta empezar |
| Operación y soporte | **3** | Si el flujo se detiene, un pendiente queda sin seguimiento y se retrasa un pago. Pesa alto a propósito: es el criterio donde n8n no es la mejor opción y su desventaja tiene que verse en el total |
| Curva de aprendizaje y perfil del equipo | 2 | Make es más amigable para cualquier usuario; n8n pide aprender lo esencial, pero eso se aprende y el equipo de TI tiene con qué. Pesa, pero no decide |
| Flexibilidad de código | 2 | Las dos herramientas llaman a cualquier sistema; el código se usa en la lectura del documento, no es el eje de la decisión |
| Ecosistema | 2 | Los sistemas del proceso son pocos y conocidos: el correo, la planilla y el registro de proveedores. Un catálogo más grande no cambia la decisión |
| Agentes de IA | 2 | La lectura inteligente del documento entra en una etapa posterior; hoy no diferencia lo suficiente |
| Versionamiento y trabajo en equipo | 1 | Está resuelto de antemano: los flujos se exportan como archivo y se guardan en un repositorio |

## 4. Matriz de decisión

Se multiplica el peso por el puntaje de cada herramienta y se suman los ocho resultados.

| # | Criterio | Peso | n8n | Make | En qué se basa el puntaje |
|---|---|---|---|---|---|
| 1 | Alojamiento y datos | 3 | **5** | 2 | n8n se instala en la infraestructura de Calbuco; en Make los datos se procesan en servidores de un tercero |
| 2 | Costo | 3 | **4** | 3 | n8n no cobra por ejecución (se pagan servidor y mantención); Make cobra por operación y el volumen crece 180 % |
| 3 | Flexibilidad de código | 2 | **5** | 3 | la lectura del documento y la normalización de datos se resuelven con código |
| 4 | Curva de aprendizaje y perfil del equipo | 2 | 3 | **5** | Make es más amigable para cualquier usuario; n8n pide aprender lo esencial, y el equipo de TI tiene con qué hacerlo |
| 5 | Versionamiento y trabajo en equipo | 1 | **4** | 2 | n8n exporta los flujos como archivo versionable; en Make depende del plan contratado |
| 6 | Operación y soporte | 3 | 3 | **4** | con Make la disponibilidad está incluida; con n8n instalado, la sostiene TI |
| 7 | Ecosistema | 2 | 4 | **5** | Make trae más conectores y plantillas; ambas pueden llamar a cualquier sistema |
| 8 | Agentes de IA | 2 | **4** | 3 | n8n integra modelos con nodos propios y código; Make ofrece módulos más cerrados |
| | **Total** | **18** | **72** | **61** | suma de los ocho pesos: 3+3+2+2+1+3+2+2 |

**Cómo se lee el total.** La suma de los pesos es **18**: si una herramienta obtuviera el máximo de 5 en los ocho
criterios, llegaría a **90**, que es el techo teórico. n8n obtiene **72**, o sea **80 %** del máximo; Make obtiene
**61**, o sea **68 %**.

**Dónde se decide la diferencia.** Make gana en tres criterios: curva de aprendizaje, operación y ecosistema. Y pierde
igual por once puntos porque, donde gana n8n, gana por más: en **alojamiento y datos** n8n saca 5 y Make saca 2. Esos tres
puntos de diferencia, con un peso de 3, aportan **9 de los 11 puntos** de ventaja.

## 5. Qué dice el resultado

- **n8n gana donde el caso pesa más:** alojamiento, costo a volumen creciente, flexibilidad y versionamiento.
- **Make gana donde tiene ventaja natural:** operación y soporte, curva de aprendizaje y ecosistema.
- **El puntaje no decide por sí solo.** Ordena la conversación y obliga a explicar cada peso; lo que decide es si la
  condición que sostiene la ventaja de n8n se cumple.

## 6. La decisión

**Contexto.** Calbuco recibe 6.160 documentos al mes de sus proveedores. 220 quedan «Pendientes» porque superan los
$500.000 y necesitan la decisión de la Jefatura de Finanzas. Son datos de terceros —RUT y montos— y el volumen crece
180 % en doce meses.

**Criterios que más pesaron, y por qué.** Alojamiento y datos, porque la política interna no permite que RUT y montos
salgan de la empresa. Costo, porque un volumen que casi se triplica multiplica el costo por operación. Operación y
soporte, porque si el flujo se detiene un día, un pendiente queda sin seguimiento.

**Recomendación.** **n8n instalado en la infraestructura de Calbuco: 72 puntos contra 61 de Make.** Gana en alojamiento
y datos, en costo a volumen creciente y en flexibilidad de código; pierde en operación y soporte, en curva de aprendizaje
y en ecosistema.

**Condiciones en que se apoya.** Que TI esté dispuesta a operar la instancia —actualizaciones, respaldos y monitoreo— y
que el costo del servidor y su mantención entren en el cálculo.

**Qué haría cambiar la decisión.** Que TI no pueda o no quiera operar la instancia; que la política de datos se relaje y
el equipo que mantenga el flujo no tenga perfil técnico; o que se exija un nivel de disponibilidad garantizado que sólo
un proveedor pueda sostener.

## 7. Por qué no se propone una prueba en Make primero

Una alternativa razonable sería empezar en Make, que arranca más rápido, y migrar a n8n cuando el volumen lo justifique.

No se recomienda por una razón de datos, no de gusto: **un piloto en Make implica procesar RUT y montos de terceros en
servidores de un proveedor, aunque sea por pocas semanas.** Si la política interna impide que esos datos salgan, la
restricción rige también para la prueba, y no hay etapa del proyecto en la que el dato pueda salir.

Si esa política no existiera, la prueba en Make sería la mejor opción: valida las reglas rápido y deja la migración para
cuando el volumen la justifique.

## 8. Qué se documenta para que una eventual migración sea barata

1. **Los flujos exportados como archivo**, en un repositorio con historial de cambios.
2. **Las reglas de negocio en texto**: umbral de $500.000 con el borde aprobado, los tres estados y los motivos de
   contingencia.
3. **Los datos del aviso y de la respuesta**: qué lleva el aviso al pendiente y cuáles son los cuatro datos de la
   respuesta —folio, decisión, responsable y fecha—.
4. **La política de fallas**: qué se reintenta y qué no. Un problema de credenciales o un proveedor inexistente no se
   reintentan; una caída o una saturación del servicio, sí.
5. **El catálogo de contingencias** con sus motivos, que hoy vive en la experiencia de la analista.
