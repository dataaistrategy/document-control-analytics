-- 05_vista_documento_calidad.sql
-- Vista con una fila por documento y un indicador 0/1 por regla de calidad (R01-R13).
-- Alimenta la página "Calidad por organización y proyecto" de Power BI.
-- Las reglas de revisiones (R05-R11) se agregan a nivel de documento: un documento
-- cuenta una sola vez aunque varias de sus revisiones incumplan la regla.
SET search_path TO control_documental;

CREATE OR REPLACE VIEW v_documento_calidad AS
WITH base AS (
  SELECT r.*,
         LAG(r.revision) OVER (PARTITION BY r.id_documento ORDER BY r.num_orden) AS rev_prev,
         MAX(r.num_orden) OVER (PARTITION BY r.id_documento) AS max_orden
  FROM revisiones r
),
rev AS (
  SELECT id_documento,
    COUNT(*) FILTER (WHERE es_vigente) > 1                              AS r05,
    BOOL_OR(es_vigente AND num_orden < max_orden)                       AS r06,
    BOOL_OR(revision ~ '^[A-Z]$' AND rev_prev ~ '^[A-Z]$'
            AND ASCII(revision) - ASCII(rev_prev) > 1)                  AS r07,
    BOOL_OR(plazo_dias IS NULL)                                         AS r08,
    BOOL_OR(revisor IS NULL)                                            AS r09,
    BOOL_OR(ciclo_dias > 30)                                            AS r10,
    BOOL_OR(resultado = 'Aprobado' AND fecha_respuesta IS NULL)         AS r11
  FROM base
  GROUP BY id_documento
)
SELECT d.id_documento, d.codigo, d.titulo,
       d.id_proyecto, p.nombre AS proyecto, p.tecnologia,
       d.originador, o.nombre AS organizacion, o.rol AS rol_organizacion,
       d.disciplina, d.tipo, d.zona, d.fecha_prevista,
       (d.disciplina IS NULL OR d.tipo IS NULL OR d.zona IS NULL)::int AS r01,
       ((d.disciplina IS NOT NULL AND d.disciplina NOT IN (SELECT cod_disciplina FROM disciplinas))
        OR (d.tipo IS NOT NULL AND d.tipo NOT IN (SELECT cod_tipo FROM tipos_documento))
        OR (d.zona IS NOT NULL AND d.zona NOT IN (SELECT cod_zona FROM zonas)))::int AS r02,
       (d.codigo !~ '^(PSF|PEO)[0-9]{2}-(PRO|ING|EPC[0-9]|SUB[0-9])-(GEN|PRQ|SES|LAT)-[CEMIASG]-(DR|MD|SP|CA|RP|PR|SH|MI|CE)-[0-9]{4}$')::int AS r03,
       COALESCE(d.codigo ~ '^(PSF|PEO)[0-9]{2}-(PRO|ING|EPC[0-9]|SUB[0-9])-(GEN|PRQ|SES|LAT)-[CEMIASG]-(DR|MD|SP|CA|RP|PR|SH|MI|CE)-[0-9]{4}$'
        AND d.disciplina IN (SELECT cod_disciplina FROM disciplinas)
        AND split_part(d.codigo,'-',4) <> d.disciplina, false)::int AS r04,
       COALESCE(v.r05,false)::int AS r05,
       COALESCE(v.r06,false)::int AS r06,
       COALESCE(v.r07,false)::int AS r07,
       COALESCE(v.r08,false)::int AS r08,
       COALESCE(v.r09,false)::int AS r09,
       COALESCE(v.r10,false)::int AS r10,
       COALESCE(v.r11,false)::int AS r11,
       (d.titulo ~ ' rev [A-Z0-9]+$')::int AS r12,
       (d.canal_registro = 'Correspondencia')::int AS r13
FROM documentos d
LEFT JOIN rev v USING (id_documento)
LEFT JOIN proyectos p ON p.id_proyecto = d.id_proyecto
LEFT JOIN organizaciones o ON o.id_org = d.originador;

GRANT SELECT ON v_documento_calidad TO docontrol;

-- ================= COMPROBACIÓN =================
-- Resultado obtenido:
-- filas=20176 | r01=587 | r02=998 | r03=1299 | r04=321 | r05=251 | r06=531 | r07=62
-- r08=339 | r09=354 | r10=326 | r11=326 | r12=176 | r13=356
-- r01-r06, r12 y r13 coinciden con los recuentos de las reglas por fila.
-- r07 no incluye R07b (primera revisión con letra distinta de A): limitación asumida.
-- r08-r11 son algo menores que por revisión porque aquí cuenta cada documento una vez.
SELECT COUNT(*) AS filas,
       SUM(r01) AS r01, SUM(r02) AS r02, SUM(r03) AS r03, SUM(r04) AS r04,
       SUM(r05) AS r05, SUM(r06) AS r06, SUM(r07) AS r07, SUM(r08) AS r08,
       SUM(r09) AS r09, SUM(r10) AS r10, SUM(r11) AS r11, SUM(r12) AS r12,
       SUM(r13) AS r13
FROM v_documento_calidad;