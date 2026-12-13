-- 02_perfilado.sql
-- Primera mirada a los datos, sin usar la tabla de verdad.
SET search_path TO control_documental;

-- 1. Volumen por tabla
SELECT 'documentos' AS tabla, COUNT(*) AS filas FROM documentos
UNION ALL SELECT 'revisiones', COUNT(*) FROM revisiones
UNION ALL SELECT 'transmittals', COUNT(*) FROM transmittals;

-- 2. Completitud de metadatos clave en documentos (% de nulos)
SELECT
  ROUND(100.0 * COUNT(*) FILTER (WHERE disciplina IS NULL) / COUNT(*), 2) AS pct_disciplina_nula,
  ROUND(100.0 * COUNT(*) FILTER (WHERE tipo IS NULL) / COUNT(*), 2)       AS pct_tipo_nulo,
  ROUND(100.0 * COUNT(*) FILTER (WHERE zona IS NULL) / COUNT(*), 2)       AS pct_zona_nula
FROM documentos;

-- 3. Valores distintos de disciplina (¿hay variantes fuera del catálogo?)
SELECT disciplina, COUNT(*) AS n
FROM documentos
GROUP BY disciplina
ORDER BY n DESC;