-- ============================================================================
-- ETAPA 2: ANÁLISIS EXPLORATORIO DE DATOS (EDA) - FGJ CDMX
-- ============================================================================

-- 1. CONTEO DE VALORES NULOS, VACÍOS O 'NA' EN LAS 21 COLUMNAS
SELECT
    COUNT(*) AS total_registros,
    COUNT(*) FILTER (WHERE anio_inicio IS NULL OR TRIM(anio_inicio) IN ('', 'NA')) AS nulos_anio_inicio,
    COUNT(*) FILTER (WHERE mes_inicio IS NULL OR TRIM(mes_inicio) IN ('', 'NA')) AS nulos_mes_inicio,
    COUNT(*) FILTER (WHERE fecha_inicio IS NULL OR TRIM(fecha_inicio) IN ('', 'NA')) AS nulos_fecha_inicio,
    COUNT(*) FILTER (WHERE hora_inicio IS NULL OR TRIM(hora_inicio) IN ('', 'NA')) AS nulos_hora_inicio,
    COUNT(*) FILTER (WHERE anio_hecho IS NULL OR TRIM(anio_hecho) IN ('', 'NA')) AS nulos_anio_hecho,
    COUNT(*) FILTER (WHERE mes_hecho IS NULL OR TRIM(mes_hecho) IN ('', 'NA')) AS nulos_mes_hecho,
    COUNT(*) FILTER (WHERE fecha_hecho IS NULL OR TRIM(fecha_hecho) IN ('', 'NA')) AS nulos_fecha_hecho,
    COUNT(*) FILTER (WHERE hora_hecho IS NULL OR TRIM(hora_hecho) IN ('', 'NA')) AS nulos_hora_hecho,
    COUNT(*) FILTER (WHERE delito IS NULL OR TRIM(delito) IN ('', 'NA')) AS nulos_delito,
    COUNT(*) FILTER (WHERE categoria_delito IS NULL OR TRIM(categoria_delito) IN ('', 'NA')) AS nulos_categoria_delito,
    COUNT(*) FILTER (WHERE competencia IS NULL OR TRIM(competencia) IN ('', 'NA')) AS nulos_competencia,
    COUNT(*) FILTER (WHERE fiscalia IS NULL OR TRIM(fiscalia) IN ('', 'NA')) AS nulos_fiscalia,
    COUNT(*) FILTER (WHERE agencia IS NULL OR TRIM(agencia) IN ('', 'NA')) AS nulos_agencia,
    COUNT(*) FILTER (WHERE unidad_investigacion IS NULL OR TRIM(unidad_investigacion) IN ('', 'NA')) AS nulos_unidad_inv,
    COUNT(*) FILTER (WHERE colonia_hecho IS NULL OR TRIM(colonia_hecho) IN ('', 'NA')) AS nulos_colonia_hecho,
    COUNT(*) FILTER (WHERE colonia_catalogo IS NULL OR TRIM(colonia_catalogo) IN ('', 'NA')) AS nulos_colonia_cat,
    COUNT(*) FILTER (WHERE alcaldia_hecho IS NULL OR TRIM(alcaldia_hecho) IN ('', 'NA')) AS nulos_alcaldia_hecho,
    COUNT(*) FILTER (WHERE alcaldia_catalogo IS NULL OR TRIM(alcaldia_catalogo) IN ('', 'NA')) AS nulos_alcaldia_cat,
    COUNT(*) FILTER (WHERE municipio_hecho IS NULL OR TRIM(municipio_hecho) IN ('', 'NA')) AS nulos_municipio_hecho,
    COUNT(*) FILTER (WHERE latitud IS NULL OR TRIM(latitud) IN ('', 'NA')) AS nulos_latitud,
    COUNT(*) FILTER (WHERE longitud IS NULL OR TRIM(longitud) IN ('', 'NA')) AS nulos_longitud
FROM staging_carpetas;

-- 2. CARDINALIDAD / ATRIBUTOS CON VALORES ÚNICOS
SELECT
    COUNT(*) AS total_registros,
    COUNT(DISTINCT fecha_inicio) AS dist_fecha_inicio,
    COUNT(DISTINCT delito) AS dist_delito,
    COUNT(DISTINCT categoria_delito) AS dist_categoria,
    COUNT(DISTINCT fiscalia) AS dist_fiscalia,
    COUNT(DISTINCT agencia) AS dist_agencia,
    COUNT(DISTINCT unidad_investigacion) AS dist_unidad,
    COUNT(DISTINCT colonia_catalogo) AS dist_colonia_cat,
    COUNT(DISTINCT alcaldia_catalogo) AS dist_alcaldia_cat
FROM staging_carpetas;

-- 3. RANGO DE FECHAS (Inicio vs. Hecho)
SELECT
    MIN(fecha_inicio::DATE) AS min_fecha_inicio,
    MAX(fecha_inicio::DATE) AS max_fecha_inicio,
    MIN(fecha_hecho::DATE) AS min_fecha_hecho,
    MAX(fecha_hecho::DATE) AS max_fecha_hecho
FROM staging_carpetas
WHERE fecha_inicio ~ '^\d{4}-\d{2}-\d{2}$'
  AND fecha_hecho ~ '^\d{4}-\d{2}-\d{2}$';

-- 4. ESTADÍSTICAS NUMÉRICAS (Coordenadas geográficas)
SELECT
    MIN(latitud::NUMERIC) AS min_lat,
    MAX(latitud::NUMERIC) AS max_lat,
    ROUND(AVG(latitud::NUMERIC), 6) AS avg_lat,
    MIN(longitud::NUMERIC) AS min_lon,
    MAX(longitud::NUMERIC) AS max_lon,
    ROUND(AVG(longitud::NUMERIC), 6) AS avg_lon
FROM staging_carpetas
WHERE latitud ~ '^-?[0-9]+(\.[0-9]+)?$'
  AND longitud ~ '^-?[0-9]+(\.[0-9]+)?$';

-- 5. DISTRIBUCIÓN CATEGÓRICA (Top categorías y alcaldías)
SELECT categoria_delito, COUNT(*) AS total
FROM staging_carpetas
GROUP BY categoria_delito
ORDER BY total DESC;

SELECT alcaldia_catalogo, COUNT(*) AS total
FROM staging_carpetas
GROUP BY alcaldia_catalogo
ORDER BY total DESC;

-- 6. DUPLICADOS CATEGÓRICOS (Variantes por mayúsculas/minúsculas o espacios)
SELECT UPPER(TRIM(delito)) AS delito_normalizado, COUNT(DISTINCT delito) AS variantes
FROM staging_carpetas
GROUP BY UPPER(TRIM(delito))
HAVING COUNT(DISTINCT delito) > 1;

SELECT UPPER(TRIM(alcaldia_hecho)) AS alcaldia_normalizada, COUNT(DISTINCT alcaldia_hecho) AS variantes
FROM staging_carpetas
GROUP BY UPPER(TRIM(alcaldia_hecho))
HAVING COUNT(DISTINCT alcaldia_hecho) > 1;

-- 7. COLUMNAS REDUNDANTES (Derivación de año/mes y duplicidad hecho vs. catálogo)
SELECT
    COUNT(*) FILTER (WHERE anio_inicio::INT <> EXTRACT(YEAR FROM fecha_inicio::DATE)) AS discrepancias_anio_inicio,
    COUNT(*) FILTER (WHERE anio_hecho::INT <> EXTRACT(YEAR FROM fecha_hecho::DATE)) AS discrepancias_anio_hecho,
    COUNT(*) FILTER (WHERE UPPER(TRIM(alcaldia_hecho)) <> UPPER(TRIM(alcaldia_catalogo))) AS discrepancias_alcaldia
FROM staging_carpetas
WHERE fecha_inicio ~ '^\d{4}-\d{2}-\d{2}$'
  AND fecha_hecho ~ '^\d{4}-\d{2}-\d{2}$'
  AND anio_inicio ~ '^\d+$'
  AND anio_hecho ~ '^\d+$';

-- 8. INCONSISTENCIAS LÓGICAS (Fechas invertidas y coordenadas fuera de CDMX)
SELECT
    COUNT(*) FILTER (WHERE fecha_hecho::DATE > fecha_inicio::DATE) AS hechos_posteriores_al_inicio,
    COUNT(*) FILTER (WHERE latitud::NUMERIC NOT BETWEEN 19.0 AND 19.6 OR longitud::NUMERIC NOT BETWEEN -99.4 AND -98.9) AS coordenadas_fuera_cdmx
FROM staging_carpetas
WHERE fecha_inicio ~ '^\d{4}-\d{2}-\d{2}$'
  AND fecha_hecho ~ '^\d{4}-\d{2}-\d{2}$'
  AND latitud ~ '^-?[0-9]+(\.[0-9]+)?$'
  AND longitud ~ '^-?[0-9]+(\.[0-9]+)?$';