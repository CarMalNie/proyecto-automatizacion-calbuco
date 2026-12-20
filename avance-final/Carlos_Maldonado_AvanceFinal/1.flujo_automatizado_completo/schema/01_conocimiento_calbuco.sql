-- Proyecto Calbuco · almacen vectorial de normativa
-- Base: `calbuco` del servicio pgvector (requiere la extension vector).
-- Contiene las politicas y criterios que consulta el segundo agente (herramienta Buscar normativa)
-- y, en general, cualquier agente que necesite respaldar una decision con normativa propia.
--
-- Este archivo crea SOLO la tabla. Las filas (POL-01 a POL-07, con su embedding de 768
-- dimensiones) se cargan ejecutando una vez el workflow `Calbuco - Carga de base de
-- conocimiento` (flujos n8n/11_cargar_base_conocimiento.json): los textos de las politicas
-- viven en su nodo `Documentos`, el nodo `Embeddings` llama a gemini-embedding-001 y el
-- nodo `Consulta SQL` inserta con ON CONFLICT (titulo) DO NOTHING. Si se edita el texto de
-- una politica con el mismo titulo, la fila existente NO se actualiza: hay que borrarla o
-- cambiarle el titulo antes de volver a ejecutar el cargador.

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

COMMENT ON TABLE conocimiento_calbuco IS
    'Normativa propia de Distribuidora Calbuco para los agentes: politica de umbral, criterios de aprobacion y rechazo, estados de proveedor, responsables autorizados.';
COMMENT ON COLUMN conocimiento_calbuco.embedding IS
    'vector(768) generado con gemini-embedding-001 (outputDimensionality = 768).';
COMMENT ON COLUMN conocimiento_calbuco.origen IS
    'Area de negocio de la que sale la regla: adquisiciones, finanzas o maestro de proveedores.';
