-- ============================================================================
-- ETAPA 4: CONSULTAS ANALÍTICAS AVANZADAS (SOBRE ESQUEMA NORMALIZADO 4FN)
-- ============================================================================

-- 1. EVOLUCIÓN ANUAL DE CARPETAS Y VARIACIÓN PORCENTUAL INTERANUAL (YoY)
-- Técnica: CTE + Función de ventana LAG()
WITH conteo_anual AS (
    SELECT
        EXTRACT(YEAR FROM fecha_inicio)::INT AS anio,
        COUNT(*) AS total_carpetas
    FROM carpetas_investigacion
    WHERE fecha_inicio IS NOT NULL
    GROUP BY EXTRACT(YEAR FROM fecha_inicio)
)
SELECT
    anio,
    total_carpetas,
    LAG(total_carpetas) OVER (ORDER BY anio) AS carpetas_anio_anterior,
    ROUND(
        ((total_carpetas - LAG(total_carpetas) OVER (ORDER BY anio))::NUMERIC
        / NULLIF(LAG(total_carpetas) OVER (ORDER BY anio), 0)) * 100,
        2
    ) AS variacion_pct_yoy
FROM conteo_anual
ORDER BY anio;


-- 2. TOP 3 DELITOS MÁS FRECUENTES POR ALCALDÍA (EXCLUYENDO FUERA DE CDMX)
-- Técnica: Múltiples JOINs + CTE + Función de ventana DENSE_RANK()
WITH conteo_alcaldia_delito AS (
    SELECT
        a.nombre AS alcaldia,
        d.nombre AS delito,
        COUNT(*) AS total_carpetas,
        DENSE_RANK() OVER (
            PARTITION BY a.nombre
            ORDER BY COUNT(*) DESC
        ) AS ranking
    FROM carpetas_investigacion ci
    JOIN colonias col ON ci.id_colonia = col.id_colonia
    JOIN alcaldias a ON col.id_alcaldia = a.id_alcaldia
    JOIN delitos d ON ci.id_delito = d.id_delito
    WHERE a.nombre NOT IN ('FUERA DE CDMX', 'CDMX (INDETERMINADA)')
    GROUP BY a.nombre, d.nombre
)
SELECT
    alcaldia,
    ranking,
    delito,
    total_carpetas
FROM conteo_alcaldia_delito
WHERE ranking <= 3
ORDER BY alcaldia, ranking;


-- 3. PROPORCIÓN DE DELITOS DE ALTO IMPACTO VS. BAJO IMPACTO POR ALCALDÍA
-- Técnica: JOINs + Agregación condicional FILTER + Porcentaje del total
SELECT
    a.nombre AS alcaldia,
    COUNT(*) AS total_carpetas,
    COUNT(*) FILTER (WHERE cd.nombre = 'DELITO DE BAJO IMPACTO') AS bajo_impacto,
    COUNT(*) FILTER (WHERE cd.nombre NOT IN ('DELITO DE BAJO IMPACTO', 'HECHO NO DELICTIVO')) AS alto_impacto,
    ROUND(
        (COUNT(*) FILTER (WHERE cd.nombre NOT IN ('DELITO DE BAJO IMPACTO', 'HECHO NO DELICTIVO'))::NUMERIC
        / COUNT(*)) * 100,
        2
    ) AS pct_alto_impacto
FROM carpetas_investigacion ci
JOIN colonias col ON ci.id_colonia = col.id_colonia
JOIN alcaldias a ON col.id_alcaldia = a.id_alcaldia
JOIN delitos d ON ci.id_delito = d.id_delito
JOIN categorias_delito cd ON d.id_categoria = cd.id_categoria
GROUP BY a.nombre
ORDER BY pct_alto_impacto DESC;


-- 4. REZAGO EN LA DENUNCIA (DÍAS ENTRE EL HECHO Y EL INICIO DE LA CARPETA)
-- Técnica: Aritmética de fechas + Mediana (PERCENTILE_CONT) y Promedio
SELECT
    cd.nombre AS categoria_delito,
    COUNT(*) AS carpetas_con_fechas,
    ROUND(AVG(ci.fecha_inicio - ci.fecha_hecho), 1) AS promedio_dias_rezago,
    PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY (ci.fecha_inicio - ci.fecha_hecho)) AS mediana_dias_rezago
FROM carpetas_investigacion ci
JOIN delitos d ON ci.id_delito = d.id_delito
JOIN categorias_delito cd ON d.id_categoria = cd.id_categoria
WHERE ci.fecha_inicio IS NOT NULL
  AND ci.fecha_hecho IS NOT NULL
GROUP BY cd.nombre
ORDER BY promedio_dias_rezago DESC;


-- 5. FRANJAS HORARIAS DE MAYOR INCIDENCIA EN ROBOS CON Y SIN VIOLENCIA
-- Técnica: Extracción de hora + CASE + Porcentaje sobre ventana SUM() OVER()
WITH robos_por_franja AS (
    SELECT
        CASE
            WHEN EXTRACT(HOUR FROM ci.hora_hecho) BETWEEN 0 AND 5  THEN '1. Madrugada (00:00 - 05:59)'
            WHEN EXTRACT(HOUR FROM ci.hora_hecho) BETWEEN 6 AND 11 THEN '2. Mañana (06:00 - 11:59)'
            WHEN EXTRACT(HOUR FROM ci.hora_hecho) BETWEEN 12 AND 17 THEN '3. Tarde (12:00 - 17:59)'
            WHEN EXTRACT(HOUR FROM ci.hora_hecho) BETWEEN 18 AND 23 THEN '4. Noche (18:00 - 23:59)'
        END AS franja_horaria,
        COUNT(*) AS total_robos
    FROM carpetas_investigacion ci
    JOIN delitos d ON ci.id_delito = d.id_delito
    JOIN categorias_delito cd ON d.id_categoria = cd.id_categoria
    WHERE ci.hora_hecho IS NOT NULL
      AND cd.nombre LIKE 'ROBO%'
    GROUP BY 1
)
SELECT
    franja_horaria,
    total_robos,
    ROUND((total_robos::NUMERIC / SUM(total_robos) OVER ()) * 100, 2) AS pct_del_total
FROM robos_por_franja
ORDER BY franja_horaria;


-- 6. ANÁLISIS DE PARETO: TOP 10 FISCALÍAS CON MAYOR CARGA OPERATIVA
-- Técnica: CTE + Suma acumulada con ventana SUM() OVER (ORDER BY ...)
WITH carga_fiscalia AS (
    SELECT
        f.nombre AS fiscalia,
        COUNT(*) AS total_carpetas
    FROM carpetas_investigacion ci
    JOIN fiscalias f ON ci.id_fiscalia = f.id_fiscalia
    GROUP BY f.nombre
),
pareto AS (
    SELECT
        fiscalia,
        total_carpetas,
        ROUND((total_carpetas::NUMERIC / SUM(total_carpetas) OVER ()) * 100, 2) AS pct_individual,
        ROUND(
            (SUM(total_carpetas) OVER (ORDER BY total_carpetas DESC)::NUMERIC
            / SUM(total_carpetas) OVER ()) * 100,
            2
        ) AS pct_acumulado
    FROM carga_fiscalia
)
SELECT *
FROM pareto
ORDER BY total_carpetas DESC
LIMIT 10;