-- ============================================================================
-- ETAPA 2: LIMPIEZA Y TRANSFORMACIÓN DE DATOS (STAGING -> LIMPIO)
-- ============================================================================

DROP TABLE IF EXISTS carpetas_limpias;

CREATE TABLE carpetas_limpias AS
WITH base_limpia AS (
    SELECT
        -- 1. Conversión segura de fechas y horas (cadenas vacías o 'NA' -> NULL)
        CASE 
            WHEN fecha_inicio ~ '^\d{4}-\d{2}-\d{2}$' THEN fecha_inicio::DATE 
            ELSE NULL 
        END AS fecha_inicio,
        CASE 
            WHEN hora_inicio ~ '^\d{2}:\d{2}(:\d{2})?$' THEN hora_inicio::TIME 
            ELSE NULL 
        END AS hora_inicio,
        CASE 
            WHEN fecha_hecho ~ '^\d{4}-\d{2}-\d{2}$' THEN fecha_hecho::DATE 
            ELSE NULL 
        END AS fecha_hecho_raw,
        CASE 
            WHEN hora_hecho ~ '^\d{2}:\d{2}(:\d{2})?$' THEN hora_hecho::TIME 
            ELSE NULL 
        END AS hora_hecho,

        -- 2. Estandarización de textos (resuelve los 4 delitos duplicados y limpia 'NA')
        NULLIF(NULLIF(UPPER(TRIM(delito)), ''), 'NA') AS delito,
        NULLIF(NULLIF(UPPER(TRIM(categoria_delito)), ''), 'NA') AS categoria_delito,
        NULLIF(NULLIF(UPPER(TRIM(competencia)), ''), 'NA') AS competencia,
        NULLIF(NULLIF(UPPER(TRIM(fiscalia)), ''), 'NA') AS fiscalia,
        NULLIF(NULLIF(UPPER(TRIM(agencia)), ''), 'NA') AS agencia,
        NULLIF(NULLIF(UPPER(TRIM(unidad_investigacion)), ''), 'NA') AS unidad_investigacion,

        -- 3. Ubicación (se descarta alcaldia_catalogo por tener 99.16% nulos)
        NULLIF(NULLIF(UPPER(TRIM(colonia_hecho)), ''), 'NA') AS colonia_hecho,
        NULLIF(NULLIF(UPPER(TRIM(colonia_catalogo)), ''), 'NA') AS colonia_catalogo,
        NULLIF(NULLIF(UPPER(TRIM(alcaldia_hecho)), ''), 'NA') AS alcaldia_hecho,
        NULLIF(NULLIF(UPPER(TRIM(municipio_hecho)), ''), 'NA') AS municipio_hecho,

        -- 4. Conversión numérica de coordenadas
        CASE 
            WHEN latitud ~ '^-?[0-9]+(\.[0-9]+)?$' THEN latitud::NUMERIC(10, 7) 
            ELSE NULL 
        END AS lat_raw,
        CASE 
            WHEN longitud ~ '^-?[0-9]+(\.[0-9]+)?$' THEN longitud::NUMERIC(10, 7) 
            ELSE NULL 
        END AS lon_raw
    FROM staging_carpetas
)
SELECT
    ROW_NUMBER() OVER () AS id_carpeta,
    fecha_inicio,
    hora_inicio,
    -- 5. Corrección de las 89 inconsistencias cronológicas (fecha_hecho > fecha_inicio)
    CASE 
        WHEN fecha_hecho_raw > fecha_inicio THEN NULL 
        ELSE fecha_hecho_raw 
    END AS fecha_hecho,
    hora_hecho,
    delito,
    categoria_delito,
    competencia,
    fiscalia,
    agencia,
    unidad_investigacion,
    colonia_hecho,
    colonia_catalogo,
    alcaldia_hecho,
    municipio_hecho,
    -- 6. Corrección de las 2 coordenadas fuera del polígono de CDMX
    CASE 
        WHEN lat_raw BETWEEN 19.0 AND 19.6 AND lon_raw BETWEEN -99.4 AND -98.9 THEN lat_raw 
        ELSE NULL 
    END AS latitud,
    CASE 
        WHEN lat_raw BETWEEN 19.0 AND 19.6 AND lon_raw BETWEEN -99.4 AND -98.9 THEN lon_raw 
        ELSE NULL 
    END AS longitud
FROM base_limpia;

-- Verificación rápida de la tabla limpia
SELECT 
    COUNT(*) AS total_limpios,
    COUNT(DISTINCT delito) AS delitos_unicos,
    COUNT(*) FILTER (WHERE fecha_hecho > fecha_inicio) AS fechas_invertidas_restantes,
    COUNT(*) FILTER (WHERE latitud IS NOT NULL AND (latitud NOT BETWEEN 19.0 AND 19.6 OR longitud NOT BETWEEN -99.4 AND -98.9)) AS coords_fuera_restantes
FROM carpetas_limpias;