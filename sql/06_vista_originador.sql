SET search_path TO control_documental;

CREATE OR REPLACE VIEW v_calidad_por_originador AS
SELECT originador,
       COUNT(*) AS documentos,
       COUNT(*) FILTER (WHERE r01+r02+r03+r04+r12+r13 > 0) AS con_error,
       ROUND(100.0 * COUNT(*) FILTER (WHERE r01+r02+r03+r04+r12+r13 > 0) / COUNT(*), 1) AS pct_error
FROM v_documento_calidad
GROUP BY originador;

GRANT SELECT ON v_calidad_por_originador TO docontrol;

-- Comprobación: la suma de con_error debe ser 3458
SELECT * FROM v_calidad_por_originador ORDER BY pct_error DESC;
SELECT SUM(con_error) AS total_con_error, SUM(documentos) AS total_documentos
FROM v_calidad_por_originador;