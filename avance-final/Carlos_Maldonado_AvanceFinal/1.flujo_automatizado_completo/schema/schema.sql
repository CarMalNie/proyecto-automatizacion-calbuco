-- Proyecto Calbuco · esquema completo de la base relacional `calbuco` (PostgreSQL).
-- Crea la base desde cero: maestros, tablas del flujo, bitacora y tickets.
-- El almacen vectorial (`conocimiento_calbuco`) se crea aparte con 01_conocimiento_calbuco.sql
-- en la base `calbuco` del servicio pgvector (requiere la extension vector).

BEGIN;

-- ─────────────────────────────────────────────────────────────────────────────
-- 1 · Maestros: proveedores y documentos
-- ─────────────────────────────────────────────────────────────────────────────
CREATE TABLE proveedores (
    codigo  text PRIMARY KEY,
    nombre  text NOT NULL,
    estado  text NOT NULL DEFAULT 'vigente',
    CONSTRAINT proveedores_estado_valido CHECK (estado IN ('vigente', 'suspendido'))
);

CREATE TABLE documentos (
    id           integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    documento    text NOT NULL UNIQUE,
    proveedor    text,
    monto_total  numeric(12, 0),
    estado       text NOT NULL,
    creado_en    timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT documentos_monto_valido CHECK (monto_total >= 0),
    CONSTRAINT documentos_estado_valido CHECK (estado IN ('Aprobado', 'Pendiente', 'Contingencia')),
    CONSTRAINT documentos_proveedor_fk FOREIGN KEY (proveedor) REFERENCES proveedores (codigo)
);

CREATE INDEX documentos_proveedor_idx ON documentos (proveedor);

-- ─────────────────────────────────────────────────────────────────────────────
-- 2 · Datos de partida (ejemplo)
-- ─────────────────────────────────────────────────────────────────────────────
INSERT INTO proveedores (codigo, nombre, estado) VALUES
    ('P-101', 'Ferretería Andes', 'vigente'),
    ('P-102', 'Transportes del Sur', 'vigente'),
    ('P-103', 'Insumos Norte', 'suspendido');

INSERT INTO documentos (documento, proveedor, monto_total, estado) VALUES
    ('OC-9102', 'P-101', 320000, 'Aprobado'),
    ('Factura 4521', 'P-101', 1250000, 'Pendiente'),
    ('Corrupto', 'P-101', NULL, 'Contingencia'),
    ('Borde', 'P-102', 500000, 'Aprobado');

-- ─────────────────────────────────────────────────────────────────────────────
-- 3 · Identidad del proveedor y columnas de seguimiento
-- ─────────────────────────────────────────────────────────────────────────────
ALTER TABLE proveedores
    ADD COLUMN IF NOT EXISTS identificador_emisor text;

ALTER TABLE proveedores DROP CONSTRAINT IF EXISTS proveedores_identificador_emisor_forma;
ALTER TABLE proveedores
    ADD CONSTRAINT proveedores_identificador_emisor_forma
    CHECK (identificador_emisor IS NULL OR identificador_emisor ~ '^[0-9]{7,8}-[0-9K]$');

CREATE UNIQUE INDEX IF NOT EXISTS proveedores_identificador_emisor_unico
    ON proveedores (identificador_emisor) WHERE identificador_emisor IS NOT NULL;

UPDATE proveedores SET identificador_emisor = '79555111-6' WHERE codigo = 'P-101';
UPDATE proveedores SET identificador_emisor = '77666555-3' WHERE codigo = 'P-102';
UPDATE proveedores SET identificador_emisor = '76111111-1' WHERE codigo = 'P-103';

ALTER TABLE documentos
    ADD COLUMN IF NOT EXISTS tipo_documento       text,
    ADD COLUMN IF NOT EXISTS identificador_emisor text,
    ADD COLUMN IF NOT EXISTS fecha_documento      date,
    ADD COLUMN IF NOT EXISTS destino_derivacion   text,
    ADD COLUMN IF NOT EXISTS motivo_derivacion    text,
    ADD COLUMN IF NOT EXISTS distancia_rag        numeric(6,4),
    ADD COLUMN IF NOT EXISTS documento_ref        text,
    ADD COLUMN IF NOT EXISTS ejecucion_id         text,
    ADD COLUMN IF NOT EXISTS recibido_en          timestamptz,
    ADD COLUMN IF NOT EXISTS prompt_version       text,
    ADD COLUMN IF NOT EXISTS workflow_version     text,
    ADD COLUMN IF NOT EXISTS derivado_en          timestamptz,
    ADD COLUMN IF NOT EXISTS derivado_a           text;

ALTER TABLE documentos ALTER COLUMN proveedor DROP NOT NULL;

ALTER TABLE documentos DROP CONSTRAINT IF EXISTS documentos_destino_valido;
ALTER TABLE documentos
    ADD CONSTRAINT documentos_destino_valido
    CHECK (destino_derivacion IS NULL OR destino_derivacion IN
           ('Area de Finanzas', 'Jefatura de Finanzas', 'Adquisiciones', 'Area de Reclamos', 'Proveedor'));

ALTER TABLE documentos DROP CONSTRAINT IF EXISTS documentos_motivo_coherente;
ALTER TABLE documentos
    ADD CONSTRAINT documentos_motivo_coherente
    CHECK (estado = 'Aprobado' OR
           (motivo_derivacion IS NOT NULL AND length(btrim(motivo_derivacion)) > 0))
    NOT VALID;

-- ─────────────────────────────────────────────────────────────────────────────
-- 4 · Seguimiento del flujo, bitacora, tickets y respuestas de la Jefatura
-- ─────────────────────────────────────────────────────────────────────────────
ALTER TABLE documentos
    ADD COLUMN IF NOT EXISTS reenvio_remitente_en timestamptz;

ALTER TABLE documentos
    ADD COLUMN IF NOT EXISTS remitente text;

CREATE TABLE IF NOT EXISTS responsables (
    id            integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    correo        text NOT NULL UNIQUE,
    nombre        text NOT NULL,
    identificador text NOT NULL UNIQUE,
    rol           text NOT NULL,
    vigente       boolean NOT NULL DEFAULT true,
    desde         date NOT NULL DEFAULT CURRENT_DATE,
    hasta         date,

    CONSTRAINT responsables_correo_forma CHECK (correo = lower(btrim(correo)) AND correo LIKE '%@%'),
    CONSTRAINT responsables_identificador_forma CHECK (identificador ~ '^[A-Z]{2,4}-[0-9]{2,4}$'),
    CONSTRAINT responsables_rol_valido CHECK (rol IN ('Jefatura de Finanzas', 'Analista de Adquisiciones')),
    CONSTRAINT responsables_fechas CHECK (hasta IS NULL OR hasta >= desde)
);

CREATE TABLE IF NOT EXISTS registro_logs (
    id           integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    documento_id integer REFERENCES documentos (id) ON DELETE SET NULL,
    solicitud_id text,
    evento       text NOT NULL,
    detalle      text,
    ejecucion_id text,
    creado_en    timestamptz NOT NULL DEFAULT now(),

    CONSTRAINT registro_logs_evento_no_vacio CHECK (length(btrim(evento)) > 0)
);

CREATE INDEX IF NOT EXISTS registro_logs_documento_idx ON registro_logs (documento_id);
CREATE INDEX IF NOT EXISTS registro_logs_creado_en_idx ON registro_logs (creado_en);

ALTER TABLE documentos
    ADD COLUMN IF NOT EXISTS solicitud_id          text,
    ADD COLUMN IF NOT EXISTS estado_proveedor      text,
    ADD COLUMN IF NOT EXISTS aviso_finanzas_en     timestamptz,
    ADD COLUMN IF NOT EXISTS respuesta_finanzas_en timestamptz,
    ADD COLUMN IF NOT EXISTS respuesta_finanzas    text,
    ADD COLUMN IF NOT EXISTS politica_citada       text;

CREATE UNIQUE INDEX IF NOT EXISTS documentos_solicitud_id_unico
    ON documentos (solicitud_id) WHERE solicitud_id IS NOT NULL;

ALTER TABLE documentos DROP CONSTRAINT IF EXISTS documentos_estado_proveedor_valido;
ALTER TABLE documentos
    ADD CONSTRAINT documentos_estado_proveedor_valido
    CHECK (estado_proveedor IS NULL OR estado_proveedor IN ('vigente', 'suspendido'));

ALTER TABLE documentos
    ADD COLUMN IF NOT EXISTS mensaje_id text;

CREATE UNIQUE INDEX IF NOT EXISTS documentos_mensaje_id_unico
    ON documentos (mensaje_id) WHERE mensaje_id IS NOT NULL;

CREATE SEQUENCE IF NOT EXISTS documentos_folio_seq START WITH 1 INCREMENT BY 1;

CREATE TABLE IF NOT EXISTS tickets (
    id            integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    documento_id  integer REFERENCES documentos (id) ON DELETE SET NULL,
    solicitud_id  text NOT NULL,
    motivo_codigo text NOT NULL,
    motivo_texto  text NOT NULL,
    destinatario  text NOT NULL,
    estado        text NOT NULL DEFAULT 'enviado',
    message_id    text,
    creado_en     timestamptz NOT NULL DEFAULT now(),

    CONSTRAINT tickets_motivo_codigo_valido CHECK (length(btrim(motivo_codigo)) > 0),
    CONSTRAINT tickets_estado_valido CHECK (estado IN ('enviado', 'revisado', 'cerrado'))
);

CREATE INDEX IF NOT EXISTS tickets_documento_idx ON tickets (documento_id);
CREATE UNIQUE INDEX IF NOT EXISTS tickets_documento_motivo_unico
    ON tickets (documento_id, motivo_codigo) WHERE documento_id IS NOT NULL;

ALTER TABLE documentos
    ADD COLUMN IF NOT EXISTS hilo_id          text,
    ADD COLUMN IF NOT EXISTS aviso_message_id text;

CREATE TABLE IF NOT EXISTS respuestas_finanzas (
    id                integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    documento_id      integer REFERENCES documentos (id) ON DELETE SET NULL,
    responsable_id    integer REFERENCES responsables (id) ON DELETE SET NULL,
    solicitud_id      text NOT NULL,
    remitente         text NOT NULL,
    mensaje_id        text,
    texto             text,
    autorizado        boolean NOT NULL DEFAULT false,
    estado_resultante text,
    motivo_codigo     text,
    politica_citada   text,
    creado_en         timestamptz NOT NULL DEFAULT now(),

    CONSTRAINT respuestas_finanzas_estado_valido
        CHECK (estado_resultante IS NULL OR estado_resultante IN ('Aprobado', 'Contingencia', 'Pendiente'))
);

CREATE UNIQUE INDEX IF NOT EXISTS respuestas_finanzas_mensaje_unico
    ON respuestas_finanzas (mensaje_id) WHERE mensaje_id IS NOT NULL;
CREATE INDEX IF NOT EXISTS respuestas_finanzas_documento_idx ON respuestas_finanzas (documento_id);

ALTER TABLE documentos
    ADD COLUMN IF NOT EXISTS reintentos_respuesta smallint NOT NULL DEFAULT 0;

ALTER TABLE documentos DROP CONSTRAINT IF EXISTS documentos_reintentos_rango;
ALTER TABLE documentos
    ADD CONSTRAINT documentos_reintentos_rango
    CHECK (reintentos_respuesta BETWEEN 0 AND 2);

-- ─────────────────────────────────────────────────────────────────────────────
-- 5 · Responsable de Finanzas de ejemplo
-- ─────────────────────────────────────────────────────────────────────────────
INSERT INTO responsables (correo, nombre, identificador, rol)
VALUES ('jefatura.finanzas@ejemplo.cl', 'Nombre Apellido Ejemplo', 'JEF-000', 'Jefatura de Finanzas')
ON CONFLICT (correo) DO NOTHING;

COMMIT;
