-- Esquema del proyecto Calbuco para el Avance 2 · caso general + caso B
--
-- Fuente de cada columna:
--   · La base tipada, con trazabilidad e historico, sale del diseno del proyecto.
--   · La identidad del proveedor se resuelve en nuestra tabla de proveedores, no en el ERP.
--                                                   nuestro padrón, no en el ERP
--   §1.10 (Actividad 11.6 · Evidencias/02_parte_1_diseno.md) → el RUT impreso es la llave
--
-- NOMBRE DE LA COLUMNA (13-dic-2026): se llama `identificador_emisor`, no `rut`.
-- Razón: es el nombre del contrato que emite el agente y el mismo que ya usa
-- `documentos.identificador_emisor`, así el cruce se lee solo:
--     documentos.identificador_emisor = proveedores.identificador_emisor
-- Y `rut` queda como glosa en el COMMENT, para el lector comercial.
--
-- REGLA DE NOMBRES — no volver a cambiarla (13-dic-2026).
--   `estado` existe en las dos tablas y NO significa lo mismo:
--     proveedores.estado → 'vigente' | 'suspendido'                    ¿puede operar?
--     documentos.estado  → 'Aprobado' | 'Pendiente' | 'Contingencia'   ¿qué pasó con el documento?
--   La del proveedor se mantiene una vez por proveedor. La del documento se decide una vez por
--   documento, en el flujo. NO se copia la una en la otra: sería la misma verdad escrita dos veces
--   y las copias se separan en cuanto el padrón cambie.
--   NO existe `estado_documento`. Existió entre el 12 y el 13-dic-2026 como duplicado vacío de
--   `documentos.estado` y se eliminó: creaba dos columnas para un solo hecho.
--
-- QUÉ HACE EL FLUJO CON ESTA TABLA: sólo leerla. El padrón se mantiene con altas de
-- proveedor, fuera del workflow. Ningún documento que entra escribe acá.

BEGIN;

-- ─────────────────────────────────────────────────────────────────────────────
-- 1 · proveedores: el identificador del emisor es la llave con la que se busca
-- ─────────────────────────────────────────────────────────────────────────────
-- El maestro del ERP no busca por RUT ni por nombre: sólo entiende su código
-- (`GET /api/v1/proveedores/<CODIGO>`). El papel trae el RUT. La traducción vive acá.
ALTER TABLE proveedores
    ADD COLUMN IF NOT EXISTS identificador_emisor text;

ALTER TABLE proveedores
    DROP CONSTRAINT IF EXISTS proveedores_identificador_emisor_forma;
ALTER TABLE proveedores
    ADD CONSTRAINT proveedores_identificador_emisor_forma
    CHECK (identificador_emisor IS NULL OR identificador_emisor ~ '^[0-9]{7,8}-[0-9K]$');

CREATE UNIQUE INDEX IF NOT EXISTS proveedores_identificador_emisor_unico
    ON proveedores (identificador_emisor) WHERE identificador_emisor IS NOT NULL;

COMMENT ON COLUMN proveedores.identificador_emisor IS
    'RUT del proveedor en forma canónica, sin puntos (ejemplo: 76111111-1). Es el índice donde el flujo busca.';

-- ─────────────────────────────────────────────────────────────────────────────
-- 2 · documentos: lo que la planilla no necesita guardar
-- ─────────────────────────────────────────────────────────────────────────────
ALTER TABLE documentos
    ADD COLUMN IF NOT EXISTS tipo_documento       text,
    ADD COLUMN IF NOT EXISTS identificador_emisor text,        -- §1.10: constancia del RUT usado
    ADD COLUMN IF NOT EXISTS fecha_documento      date,
    -- El estado del documento NO se agrega acá: es `documentos.estado`, de la 9.2. Ver «regla de nombres».
    ADD COLUMN IF NOT EXISTS destino_derivacion   text,
    ADD COLUMN IF NOT EXISTS motivo_derivacion    text,
    ADD COLUMN IF NOT EXISTS distancia_rag        numeric(6,4),
    ADD COLUMN IF NOT EXISTS documento_ref        text,        -- referencia en el sistema de origen
    ADD COLUMN IF NOT EXISTS ejecucion_id         text,        -- id de la corrida de n8n
    ADD COLUMN IF NOT EXISTS recibido_en          timestamptz, -- cuando entro al flujo
    ADD COLUMN IF NOT EXISTS prompt_version       text,        -- version del prompt usada
    ADD COLUMN IF NOT EXISTS workflow_version     text,        -- version del workflow
    ADD COLUMN IF NOT EXISTS derivado_en          timestamptz, -- cuando se derivo
    ADD COLUMN IF NOT EXISTS derivado_a           text;        -- a quien se derivo

-- Un emisor puede no estar dado de alta. Ese caso («no existe») no crea fila en `proveedores`:
-- no hay proveedor que representar y no se inventa un centinela. Su única traza es el documento:
-- estado 'Contingencia', el motivo y el RUT leído en `identificador_emisor`, sin código.
-- Por eso `proveedor` deja de ser NOT NULL: la 9.2 lo exigía porque no contemplaba este caso.
ALTER TABLE documentos ALTER COLUMN proveedor DROP NOT NULL;

-- ─────────────────────────────────────────────────────────────────────────────
-- 3 · Los CHECK nombrados: el estado no puede ser cualquier texto
-- ─────────────────────────────────────────────────────────────────────────────
-- El estado del DOCUMENTO vive en `estado` (columna de la 9.2), no en una copia.
-- El nombre de la restricción es el de la 9.2: protege la misma regla sobre la misma columna.
ALTER TABLE documentos DROP CONSTRAINT IF EXISTS documentos_estado_valido;
ALTER TABLE documentos
    ADD CONSTRAINT documentos_estado_valido
    CHECK (estado IN ('Aprobado', 'Pendiente', 'Contingencia'));

ALTER TABLE documentos DROP CONSTRAINT IF EXISTS documentos_destino_valido;
ALTER TABLE documentos
    ADD CONSTRAINT documentos_destino_valido
    CHECK (destino_derivacion IS NULL OR destino_derivacion IN
           ('Area de Finanzas', 'Jefatura de Finanzas', 'Adquisiciones', 'Area de Reclamos', 'Proveedor'));

-- `NOT VALID`: rige para lo que se escriba de acá en adelante y no le exige motivo al histórico
-- de la 9.2, que se cargó antes de que existiera `motivo_derivacion`.
ALTER TABLE documentos DROP CONSTRAINT IF EXISTS documentos_motivo_coherente;
ALTER TABLE documentos
    ADD CONSTRAINT documentos_motivo_coherente
    CHECK (estado = 'Aprobado' OR
           (motivo_derivacion IS NOT NULL AND length(btrim(motivo_derivacion)) > 0))
    NOT VALID;

-- La regla del monto ya vive en `documentos_monto_valido` (9.2): `monto_total >= 0`, y NULL pasa
-- un CHECK por definición. La duplicada se retira para que no haya dos verdades sobre lo mismo.
ALTER TABLE documentos DROP CONSTRAINT IF EXISTS documentos_monto_no_negativo;

-- ─────────────────────────────────────────────────────────────────────────────
-- 4 · Datos de referencia del padrón — quién es quién
-- ─────────────────────────────────────────────────────────────────────────────
-- Estas son las tres filas que ya existían (Actividad 9.2) más una cuarta que se
-- agrega para poder ejercitar la falla del ERP.
--
-- Regla de forma: el valor va SIN puntos, en forma canónica, porque es la forma en
-- que el documento entra y la forma en que la herramienta busca. El RUT impreso
-- ("76.111.111-1") y el almacenado ("76111111-1") son el mismo dato.
--
-- El dígito verificador NO se valida: los RUT sintéticos del laboratorio no lo
-- tienen correcto (76.111.111-1 debería ser -6). Se valida forma y el DV queda
-- declarado como endurecimiento de producción. Ver la nota sobre el dígito verificador.

UPDATE proveedores SET identificador_emisor = '79555111-6' WHERE codigo = 'P-101';  -- Ferretería Andes      · ERP: vigente
UPDATE proveedores SET identificador_emisor = '77666555-3' WHERE codigo = 'P-102';  -- Transportes del Sur   · ERP: vigente
UPDATE proveedores SET identificador_emisor = '76111111-1' WHERE codigo = 'P-103';  -- Insumos Norte         · ERP: suspendido

-- Estas tres son TODAS las filas del padrón. No se agrega ninguna otra.
--
-- Lo que queda fuera, y por qué:
--   96.888.444-2  Comercial Andes   → no está dado de alta. Es el caso que prueba que el
--                                     flujo frena antes de gastar una llamada al ERP.
--   88.777.666-5 / P-500             → NO se registra. P-500 existe sólo en el maestro del
--                                     ERP del laboratorio, como código de falla simulada;
--                                     no es un proveedor de Calbuco y no debe figurar acá.

-- ─────────────────────────────────────────────────────────────────────────────
-- 5 · Verificación
-- ─────────────────────────────────────────────────────────────────────────────
-- Debe devolver tres filas, todas con identificador_emisor no nulo:
--   SELECT codigo, nombre, estado, identificador_emisor
--     FROM proveedores ORDER BY codigo;
--
-- Y las columnas nuevas de documentos:
--   SELECT column_name FROM information_schema.columns
--    WHERE table_name IN ('proveedores','documentos')
--      AND column_name IN ('identificador_emisor','tipo_documento','fecha_documento',
--          'destino_derivacion','motivo_derivacion','distancia_rag',
--          'documento_ref','ejecucion_id','recibido_en','prompt_version','workflow_version',
--          'derivado_en','derivado_a')
--    ORDER BY column_name;

COMMIT;
