-- TABLA RESUMEN DE CALIDAD
SET search_path TO control_documental;

CREATE TABLE IF NOT EXISTS resumen_calidad (
    regla            TEXT PRIMARY KEY,
    descripcion      TEXT,
    error_tipo       INTEGER,
    detectados       INTEGER,
    aciertos         INTEGER,
    falsos_positivos INTEGER,
    no_detectados    INTEGER,
    precision_pct    NUMERIC(5,1),
    exhaustividad_pct NUMERIC(5,1)
);

TRUNCATE resumen_calidad;

INSERT INTO resumen_calidad
(regla, descripcion, error_tipo, detectados, aciertos, falsos_positivos, no_detectados) VALUES
('R01','Metadato obligatorio vacío',1,587,587,0,0),
('R02','Metadato fuera de catálogo',1,998,998,0,0),
('R03','Código fuera de convención',2,1299,1299,0,0),
('R04','Disciplina del código incoherente con metadatos',2,321,321,0,12),
('R05','Más de una revisión vigente',3,251,251,0,0),
('R06','Revisión vigente no es la última',3,531,531,0,0),
('R07','Salto en la secuencia de revisiones (R07+R07b)',3,126,126,0,0),
('R08','Plazo de respuesta sin definir',5,348,348,0,0),
('R09','Revisión sin revisor',5,362,362,0,0),
('R10','Respuesta fuera de plazo (>30 días)',5,341,284,57,12),
('R11','Aprobada sin respuesta registrada',5,334,334,0,0),
('R12','Documento registrado como revisión de otro',3,176,176,0,0),
('R13','Documento enviado por correspondencia',4,356,356,0,0),
('R14','Transmittal formal vacío',4,60,60,0,0),
('R15','Transmittal técnico como correspondencia',4,70,70,0,0),
('R16','Acceso activo tras la baja',6,52,52,0,0),
('R17','Baja que sigue en distribución',6,51,51,0,0),
('R18','Acceso a disciplina ajena',6,34,34,0,0),
('R19','Acceso ausente (solo subcontratas)',6,7,7,0,13);

UPDATE resumen_calidad SET
  precision_pct     = ROUND(100.0 * aciertos / NULLIF(detectados, 0), 1),
  exhaustividad_pct = ROUND(100.0 * aciertos / NULLIF(aciertos + no_detectados, 0), 1);

GRANT SELECT ON resumen_calidad TO docontrol;

SELECT * FROM resumen_calidad ORDER BY regla;