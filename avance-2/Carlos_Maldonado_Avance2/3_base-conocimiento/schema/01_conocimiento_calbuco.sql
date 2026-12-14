-- Actividad Práctica 11.9 · Base de conocimiento propia del Avance 2
-- Almacén: servicio `pgvector` (pgvector/pgvector:pg17), base `calbuco`.
--
-- Por qué una tabla propia y no `politicas_calbuco` del ejemplo de la clase:
--   el nombre del ejemplo no dice nada del proyecto y arrastra el `vector(3072)`
--   del material. El Avance 2 se evalúa contra «tu proyecto propio».
--
-- Por qué 768 dimensiones:
--   el modelo (`gemini-embedding-001`) produce 3072 por defecto y acepta una dimensión
--   menor vía `outputDimensionality` (MRL: los primeros N números ya forman un vector
--   válido). Se pide 768 EXPLÍCITAMENTE en las dos llamadas (carga y pregunta) porque:
--     a) es la dimensión de `nomic-embed-text`, el plan C local, así que el día que
--        se cambie de modelo no hay que tocar el esquema;
--     b) la tabla pesa 4 veces menos y la comparación es más liviana.
--   Si una de las dos llamadas omite el parámetro, trae 3072 y la consulta falla
--   por dimensión. Ese es el error que hay que saber leer.
--
-- Por qué no hay índice (ivfflat / hnsw):
--   con cuatro documentos el recorrido secuencial es más rápido y más exacto que
--   cualquier índice; un índice sobre tan pocas filas devuelve aproximaciones peores
--   que la tabla completa. Se agrega cuando la base crezca, y eso se declara, no se
--   hace de más para «parecer producción».

CREATE EXTENSION IF NOT EXISTS vector;

CREATE TABLE IF NOT EXISTS conocimiento_calbuco (
    id             integer     GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    titulo         text        NOT NULL,
    texto          text        NOT NULL,
    embedding      vector(768) NOT NULL,
    origen         text        NOT NULL,
    actualizado_en timestamptz NOT NULL DEFAULT now(),

    CONSTRAINT conocimiento_titulo_unico    UNIQUE (titulo),
    CONSTRAINT conocimiento_texto_no_vacio  CHECK (length(btrim(texto))  > 0),
    CONSTRAINT conocimiento_origen_no_vacio CHECK (length(btrim(origen)) > 0)
);

COMMENT ON TABLE  conocimiento_calbuco IS
    'Normativa propia de Distribuidora Calbuco para el agente del Avance 2: política de umbral, criterios de aprobación, estados de proveedor y catálogo de proveedores registrados.';
COMMENT ON COLUMN conocimiento_calbuco.embedding IS
    'vector(768) generado con gemini-embedding-001 y outputDimensionality=768; coincide con la dimensión de nomic-embed-text (plan C local).';
COMMENT ON COLUMN conocimiento_calbuco.origen IS
    'De qué área de negocio sale la regla: adquisiciones o el maestro de proveedores del ERP.';

-- Verificación posterior a la carga (debe devolver 4):
--   SELECT count(*) FROM conocimiento_calbuco;
