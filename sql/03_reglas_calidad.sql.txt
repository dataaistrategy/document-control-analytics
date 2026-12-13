-- 03_reglas_calidad.sql
-- Reglas de calidad sobre control_documental. Cada regla devuelve los documentos que la incumplen.
-- Cada evaluación compara lo detectado con verdad.verdad_errores (solo para medir, no para detectar).
SET search_path TO control_documental;

-- R01: metadato obligatorio vacío
SELECT id_documento FROM documentos
WHERE disciplina IS NULL OR tipo IS NULL OR zona IS NULL;

-- R02: metadato con valor fuera del catálogo
SELECT id_documento FROM documentos
WHERE (disciplina IS NOT NULL AND disciplina NOT IN (SELECT cod_disciplina FROM disciplinas))
   OR (tipo       IS NOT NULL AND tipo       NOT IN (SELECT cod_tipo       FROM tipos_documento))
   OR (zona       IS NOT NULL AND zona       NOT IN (SELECT cod_zona       FROM zonas));

-- R03: código que no cumple la convención de nomenclatura
SELECT id_documento FROM documentos
WHERE codigo !~ '^(PSF|PEO)[0-9]{2}-(PRO|ING|EPC[0-9]|SUB[0-9])-(GEN|PRQ|SES|LAT)-[CEMIASG]-(DR|MD|SP|CA|RP|PR|SH|MI|CE)-[0-9]{4}$';

-- R04: disciplina del código distinta de la disciplina de los metadatos
SELECT id_documento FROM documentos
WHERE codigo ~ '^(PSF|PEO)[0-9]{2}-(PRO|ING|EPC[0-9]|SUB[0-9])-(GEN|PRQ|SES|LAT)-[CEMIASG]-(DR|MD|SP|CA|RP|PR|SH|MI|CE)-[0-9]{4}$'
  AND disciplina IN (SELECT cod_disciplina FROM disciplinas)
  AND split_part(codigo, '-', 4) <> disciplina;

-- ================= EVALUACIONES =================

-- Evaluación de R01 (resultado: 587 aciertos, 0 falsos positivos, 0 no detectados)
WITH detectado AS (
  SELECT id_documento AS id FROM documentos
  WHERE disciplina IS NULL OR tipo IS NULL OR zona IS NULL),
real AS (
  SELECT id FROM verdad.verdad_errores
  WHERE error = 1 AND subtipo = 'metadato_vacio')
SELECT
  (SELECT COUNT(*) FROM detectado d JOIN real r USING (id)) AS aciertos,
  (SELECT COUNT(*) FROM detectado WHERE id NOT IN (SELECT id FROM real)) AS falsos_positivos,
  (SELECT COUNT(*) FROM real WHERE id NOT IN (SELECT id FROM detectado)) AS no_detectados;

-- Evaluación de R02 (resultado: 998 aciertos, 0 falsos positivos, 0 no detectados)
WITH detectado AS (
  SELECT id_documento AS id FROM documentos
  WHERE (disciplina IS NOT NULL AND disciplina NOT IN (SELECT cod_disciplina FROM disciplinas))
     OR (tipo       IS NOT NULL AND tipo       NOT IN (SELECT cod_tipo       FROM tipos_documento))
     OR (zona       IS NOT NULL AND zona       NOT IN (SELECT cod_zona       FROM zonas))),
real AS (
  SELECT id FROM verdad.verdad_errores
  WHERE error = 1 AND subtipo = 'metadato_variante')
SELECT
  (SELECT COUNT(*) FROM detectado d JOIN real r USING (id)) AS aciertos,
  (SELECT COUNT(*) FROM detectado WHERE id NOT IN (SELECT id FROM real)) AS falsos_positivos,
  (SELECT COUNT(*) FROM real WHERE id NOT IN (SELECT id FROM detectado)) AS no_detectados;

-- Evaluación de R03 (resultado: 1299 aciertos, 0 falsos positivos, 0 no detectados)
WITH detectado AS (
  SELECT id_documento AS id FROM documentos
  WHERE codigo !~ '^(PSF|PEO)[0-9]{2}-(PRO|ING|EPC[0-9]|SUB[0-9])-(GEN|PRQ|SES|LAT)-[CEMIASG]-(DR|MD|SP|CA|RP|PR|SH|MI|CE)-[0-9]{4}$'),
real AS (
  SELECT id FROM verdad.verdad_errores
  WHERE error = 2 AND subtipo IN ('numero_sin_ceros','separador_erroneo','disciplina_inexistente','campo_faltante'))
SELECT
  (SELECT COUNT(*) FROM detectado d JOIN real r USING (id)) AS aciertos,
  (SELECT COUNT(*) FROM detectado WHERE id NOT IN (SELECT id FROM real)) AS falsos_positivos,
  (SELECT COUNT(*) FROM real WHERE id NOT IN (SELECT id FROM detectado)) AS no_detectados;

-- Evaluación de R04 (resultado: 321 aciertos, 0 falsos positivos, 0 no detectados)
WITH detectado AS (
  SELECT id_documento AS id FROM documentos
  WHERE codigo ~ '^(PSF|PEO)[0-9]{2}-(PRO|ING|EPC[0-9]|SUB[0-9])-(GEN|PRQ|SES|LAT)-[CEMIASG]-(DR|MD|SP|CA|RP|PR|SH|MI|CE)-[0-9]{4}$'
    AND disciplina IN (SELECT cod_disciplina FROM disciplinas)
    AND split_part(codigo, '-', 4) <> disciplina),
real AS (
  SELECT id FROM verdad.verdad_errores
  WHERE error = 2 AND subtipo = 'disciplina_incoherente')
SELECT
  (SELECT COUNT(*) FROM detectado d JOIN real r USING (id)) AS aciertos,
  (SELECT COUNT(*) FROM detectado WHERE id NOT IN (SELECT id FROM real)) AS falsos_positivos,
  (SELECT COUNT(*) FROM real WHERE id NOT IN (SELECT id FROM detectado)) AS no_detectados;

-- ================= REGLAS DE REVISIONES Y FLUJO (R05-R12) =================

-- R05: documento con más de una revisión vigente
-- Resultado: 251 filas | 251 aciertos, 0 falsos positivos, 0 no detectados
SELECT id_documento FROM revisiones
GROUP BY id_documento
HAVING COUNT(*) FILTER (WHERE es_vigente) > 1;

-- R06: la revisión vigente no es la última (mayor num_orden) del documento
-- Resultado: 531 filas | 531 aciertos, 0 falsos positivos, 0 no detectados
-- Nota: se solapa con R05 (vigente_duplicada también deja una vigente que no es la última)
SELECT DISTINCT r.id_documento
FROM revisiones r
WHERE r.es_vigente
  AND r.num_orden < (SELECT MAX(num_orden) FROM revisiones x WHERE x.id_documento = r.id_documento);

-- R07: salto en la secuencia de letras de revisión (A, C...)
-- Resultado: 62 filas | 62 aciertos, 0 falsos positivos, 64 no detectados
-- Limitación: no ve el salto en la primera revisión (no hay letra anterior); lo cubre R07b
WITH l AS (
  SELECT id_revision, id_documento, revision,
         LAG(revision) OVER (PARTITION BY id_documento ORDER BY num_orden) AS rev_prev
  FROM revisiones
  WHERE revision ~ '^[A-Z]$')
SELECT id_revision FROM l
WHERE rev_prev ~ '^[A-Z]$' AND ASCII(revision) - ASCII(rev_prev) > 1;

-- R07b: primera revisión con letra distinta de A, excluyendo documentos duplicados
-- Resultado: 64 filas | R07 + R07b = 126 aciertos de 126, 0 falsos positivos, 0 no detectados
SELECT r.id_revision
FROM revisiones r JOIN documentos d USING (id_documento)
WHERE r.num_orden = 1 AND r.revision ~ '^[A-Z]$' AND r.revision <> 'A'
  AND d.titulo !~ ' rev [A-Z0-9]+$';

-- R08: plazo de respuesta sin definir
-- Resultado: 348 filas | 348 aciertos, 0 falsos positivos, 0 no detectados
SELECT id_revision FROM revisiones WHERE plazo_dias IS NULL;

-- R09: revisión sin revisor asignado
-- Resultado: 362 filas | 362 aciertos, 0 falsos positivos, 0 no detectados
SELECT id_revision FROM revisiones WHERE revisor IS NULL;

-- R10: respuesta registrada fuera de plazo (ciclo superior a 30 días)
-- Resultado: 341 filas | 284 aciertos, 57 falsos positivos, 12 no detectados
-- Precisión 83 %, exhaustividad 96 %. Las respuestas naturales llegan a 45 días y las
-- inyectadas van de 30 a 59, así que ningún umbral separa ambos grupos.
-- Curva de umbrales (umbral: aciertos / falsos positivos):
--   25: 296 / 230 | 30: 284 / 57 | 35: 226 / 14 | 40: 176 / 2 | 45: 130 / 0
SELECT id_revision FROM revisiones WHERE ciclo_dias > 30;

-- R11: aprobada sin respuesta registrada en el sistema
-- Resultado: 334 filas | 334 aciertos, 0 falsos positivos, 0 no detectados
SELECT id_revision FROM revisiones
WHERE resultado = 'Aprobado' AND fecha_respuesta IS NULL;

-- R12: documento registrado como revisión de otro (el título termina en "rev X")
-- Resultado: 176 filas | 176 aciertos, 0 falsos positivos, 0 no detectados
SELECT id_documento FROM documentos WHERE titulo ~ ' rev [A-Z0-9]+$';

-- ================= REGLAS DE REGISTRO Y PERMISOS (R13-R19) =================

-- R13: documento con canal "Correspondencia"
-- Resultado: 356 | 356 aciertos, 0 FP, 0 no detectados
SELECT id_documento FROM documentos WHERE canal_registro = 'Correspondencia';

-- R14: transmittal formal sin ninguna línea
-- Resultado: 60 | 60 aciertos, 0 FP, 0 no detectados
SELECT t.id_transmittal FROM transmittals t
WHERE t.tipo_envio = 'Formal'
  AND NOT EXISTS (SELECT 1 FROM transmittal_documentos td WHERE td.id_transmittal = t.id_transmittal);

-- R15: transmittal con documentos técnicos marcado como correspondencia
-- Resultado: 70 | 70 aciertos, 0 FP, 0 no detectados
SELECT t.id_transmittal FROM transmittals t
WHERE t.tipo_envio = 'Correspondencia'
  AND EXISTS (SELECT 1 FROM transmittal_documentos td WHERE td.id_transmittal = t.id_transmittal);

-- R16: acceso activo tras la baja del usuario
-- Resultado: 52 | 52 aciertos, 0 FP, 0 no detectados
SELECT a.id_acceso FROM accesos a JOIN usuarios u USING (id_usuario)
WHERE u.fecha_baja IS NOT NULL AND (a.fecha_retirada IS NULL OR a.fecha_retirada > u.fecha_baja);

-- R17: usuario de baja que sigue en la lista de distribución
-- Resultado: 51 | 51 aciertos, 0 FP, 0 no detectados
SELECT a.id_acceso FROM accesos a JOIN usuarios u USING (id_usuario)
WHERE u.fecha_baja IS NOT NULL AND a.recibe_distribucion;

-- R18: acceso a una disciplina ajena (subcontrata fuera de su ámbito)
-- Resultado: 34 | 34 aciertos, 0 FP, 0 no detectados
SELECT a.id_acceso FROM accesos a JOIN usuarios u USING (id_usuario)
WHERE u.rol NOT IN ('Project Manager','Document Controller')
  AND ((u.id_org = 'SUB1' AND a.disciplina NOT IN ('E','I'))
    OR (u.id_org = 'SUB2' AND a.disciplina <> 'C')
    OR (u.id_org = 'SUB3' AND a.disciplina <> 'M')
    OR (u.id_org = 'SUB4' AND a.disciplina <> 'A')
    OR (u.id_org = 'SUB5' AND a.disciplina NOT IN ('C','E','M','S')));

-- R19: acceso ausente (combinación usuario/proyecto/disciplina que falta en subcontratas)
-- Resultado: 7 huecos detectados | 7 aciertos, 0 FP, 13 no detectados.
-- Limitación: solo subcontratas y solo pares usuario/proyecto que conservan algún acceso
WITH ambito(id_org, disciplina) AS (
  VALUES ('SUB1','E'),('SUB1','I'),('SUB2','C'),('SUB3','M'),('SUB4','A'),
         ('SUB5','C'),('SUB5','E'),('SUB5','M'),('SUB5','S')),
usuario_proyecto AS (
  SELECT DISTINCT a.id_usuario, a.id_proyecto, u.id_org
  FROM accesos a JOIN usuarios u USING (id_usuario)
  WHERE u.id_org LIKE 'SUB%' AND u.rol NOT IN ('Project Manager','Document Controller'))
SELECT up.id_usuario, up.id_proyecto, am.disciplina
FROM usuario_proyecto up
JOIN ambito am ON am.id_org = up.id_org
WHERE NOT EXISTS (
  SELECT 1 FROM accesos a
  WHERE a.id_usuario = up.id_usuario AND a.id_proyecto = up.id_proyecto
    AND a.disciplina = am.disciplina);







