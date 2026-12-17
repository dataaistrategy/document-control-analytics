-- Dos esquemas: datos de análisis y "clave de respuestas" (separada a propósito)
CREATE SCHEMA IF NOT EXISTS control_documental;
CREATE SCHEMA IF NOT EXISTS verdad;

SET search_path TO control_documental;

-- Sin claves foráneas ni restricciones sobre los campos de negocio:
-- los errores (metadatos vacíos, códigos mal formados...) tienen que poder cargarse
-- para después detectarlos con SQL.

CREATE TABLE proyectos (
    id_proyecto        TEXT PRIMARY KEY,
    nombre             TEXT,
    tecnologia         TEXT,
    mw                 INTEGER,
    fecha_inicio       DATE,
    fecha_fin_prevista DATE
);

CREATE TABLE organizaciones (
    id_org  TEXT PRIMARY KEY,
    nombre  TEXT,
    rol     TEXT
);

CREATE TABLE usuarios (
    id_usuario  TEXT PRIMARY KEY,
    nombre      TEXT,
    id_org      TEXT,
    rol         TEXT,
    fecha_alta  DATE,
    fecha_baja  DATE
);

CREATE TABLE disciplinas     (cod_disciplina TEXT PRIMARY KEY, nombre TEXT);
CREATE TABLE tipos_documento (cod_tipo       TEXT PRIMARY KEY, nombre TEXT);
CREATE TABLE zonas           (cod_zona       TEXT PRIMARY KEY, nombre TEXT);
CREATE TABLE estados         (cod_estado     TEXT PRIMARY KEY, nombre TEXT);

CREATE TABLE documentos (
    id_documento   TEXT PRIMARY KEY,
    codigo         TEXT,
    titulo         TEXT,
    id_proyecto    TEXT,
    originador     TEXT,
    zona           TEXT,
    disciplina     TEXT,
    tipo           TEXT,
    responsable    TEXT,
    fecha_prevista DATE,
    canal_registro TEXT
);

CREATE TABLE revisiones (
    id_revision     TEXT PRIMARY KEY,
    id_documento    TEXT,
    num_orden       INTEGER,
    revision        TEXT,
    estado          TEXT,
    fecha_emision   DATE,
    fecha_respuesta DATE,
    ciclo_dias      NUMERIC,
    plazo_dias      NUMERIC,
    resultado       TEXT,
    es_vigente      BOOLEAN,
    revisor         TEXT
);

CREATE TABLE transmittals (
    id_transmittal  TEXT PRIMARY KEY,
    id_proyecto     TEXT,
    remitente       TEXT,
    destinatario    TEXT,
    fecha_envio     DATE,
    fecha_respuesta DATE,
    n_revisiones    INTEGER,
    tipo_envio      TEXT
);

CREATE TABLE transmittal_documentos (
    id_transmittal TEXT,
    id_revision    TEXT
);

CREATE TABLE accesos (
    id_acceso           TEXT PRIMARY KEY,
    id_usuario          TEXT,
    id_proyecto         TEXT,
    disciplina          TEXT,
    tipo_acceso         TEXT,
    recibe_distribucion BOOLEAN,
    fecha_concesion     DATE,
    fecha_retirada      DATE
);

CREATE TABLE verdad.verdad_errores (
    tabla    TEXT,
    id       TEXT,
    error    INTEGER,
    subtipo  TEXT,
    detalle  TEXT
);