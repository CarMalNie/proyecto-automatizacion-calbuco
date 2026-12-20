-- Proyecto Calbuco · Avance Final — esquema de base de datos
-- Base: calbuco (PostgreSQL). Ejecutar una sola vez, despues de los esquemas previos.

BEGIN;

-- 1 · documentos: fecha del ultimo reenvio del aviso a la Jefatura
ALTER TABLE documentos
    ADD COLUMN IF NOT EXISTS reenvio_remitente_en timestamptz;

-- 2 · responsables: nomina de la Jefatura de Finanzas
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

-- 3 · registro_logs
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

-- 4 · documentos: registro de seguimiento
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

-- 5 · idempotencia, folio, tickets, hilo del aviso, respuestas y reintentos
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

-- 6 · responsable de Finanzas de ejemplo (los correos reales se cargan en el laboratorio)
INSERT INTO responsables (correo, nombre, identificador, rol)
VALUES ('jefatura.finanzas@ejemplo.cl', 'Nombre Apellido Ejemplo', 'JEF-000', 'Jefatura de Finanzas')
ON CONFLICT (correo) DO NOTHING;

COMMIT;
