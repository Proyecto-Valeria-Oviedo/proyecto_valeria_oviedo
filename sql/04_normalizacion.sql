-- ============================================================================
-- ETAPA 3: MODELADO RELACIONAL Y NORMALIZACIÓN HASTA 4FN
-- ============================================================================

-- 0. Limpieza previa si se re-ejecuta el script
DROP TABLE IF EXISTS carpetas_investigacion CASCADE;
DROP TABLE IF EXISTS delitos CASCADE;
DROP TABLE IF EXISTS categorias_delito CASCADE;
DROP TABLE IF EXISTS competencias CASCADE;
DROP TABLE IF EXISTS fiscalias CASCADE;
DROP TABLE IF EXISTS agencias CASCADE;
DROP TABLE IF EXISTS unidades_investigacion CASCADE;
DROP TABLE IF EXISTS colonias CASCADE;
DROP TABLE IF EXISTS alcaldias CASCADE;

-- ============================================================================
-- 1. CREACIÓN DE TABLAS CATÁLOGO (3FN / BCNF / 4FN)
-- ============================================================================

CREATE TABLE categorias_delito (
    id_categoria SERIAL PRIMARY KEY,
    nombre TEXT NOT NULL UNIQUE
);

CREATE TABLE delitos (
    id_delito SERIAL PRIMARY KEY,
    nombre TEXT NOT NULL UNIQUE,
    id_categoria INT NOT NULL REFERENCES categorias_delito(id_categoria)
);

CREATE TABLE competencias (
    id_competencia SERIAL PRIMARY KEY,
    nombre TEXT NOT NULL UNIQUE
);

CREATE TABLE fiscalias (
    id_fiscalia SERIAL PRIMARY KEY,
    nombre TEXT NOT NULL UNIQUE
);

CREATE TABLE agencias (
    id_agencia SERIAL PRIMARY KEY,
    nombre TEXT NOT NULL UNIQUE
);

CREATE TABLE unidades_investigacion (
    id_unidad SERIAL PRIMARY KEY,
    nombre TEXT NOT NULL UNIQUE
);

CREATE TABLE alcaldias (
    id_alcaldia SERIAL PRIMARY KEY,
    nombre TEXT NOT NULL UNIQUE
);

CREATE TABLE colonias (
    id_colonia SERIAL PRIMARY KEY,
    nombre TEXT NOT NULL,
    id_alcaldia INT NOT NULL REFERENCES alcaldias(id_alcaldia),
    UNIQUE (nombre, id_alcaldia)
);

-- ============================================================================
-- 2. CREACIÓN DE LA TABLA PRINCIPAL (HECHOS)
-- ============================================================================

CREATE TABLE carpetas_investigacion (
    id_carpeta BIGINT PRIMARY KEY,
    fecha_inicio DATE,
    hora_inicio TIME,
    fecha_hecho DATE,
    hora_hecho TIME,
    id_delito INT NOT NULL REFERENCES delitos(id_delito),
    id_competencia INT REFERENCES competencias(id_competencia),
    id_fiscalia INT REFERENCES fiscalias(id_fiscalia),
    id_agencia INT NOT NULL REFERENCES agencias(id_agencia),
    id_unidad INT REFERENCES unidades_investigacion(id_unidad),
    id_colonia INT NOT NULL REFERENCES colonias(id_colonia),
    latitud NUMERIC(10, 7),
    longitud NUMERIC(10, 7)
);

-- ============================================================================
-- 3. POBLADO DE CATÁLOGOS
-- ============================================================================

INSERT INTO categorias_delito (nombre)
SELECT DISTINCT categoria_delito
FROM carpetas_limpias
WHERE categoria_delito IS NOT NULL;

INSERT INTO delitos (nombre, id_categoria)
SELECT DISTINCT cl.delito, cd.id_categoria
FROM carpetas_limpias cl
JOIN categorias_delito cd ON cl.categoria_delito = cd.nombre
WHERE cl.delito IS NOT NULL;

INSERT INTO competencias (nombre)
SELECT DISTINCT competencia
FROM carpetas_limpias
WHERE competencia IS NOT NULL;

INSERT INTO fiscalias (nombre)
SELECT DISTINCT fiscalia
FROM carpetas_limpias
WHERE fiscalia IS NOT NULL;

INSERT INTO agencias (nombre)
SELECT DISTINCT agencia
FROM carpetas_limpias
WHERE agencia IS NOT NULL;

INSERT INTO unidades_investigacion (nombre)
SELECT DISTINCT unidad_investigacion
FROM carpetas_limpias
WHERE unidad_investigacion IS NOT NULL;

INSERT INTO alcaldias (nombre)
SELECT DISTINCT alcaldia_hecho
FROM carpetas_limpias
WHERE alcaldia_hecho IS NOT NULL;

INSERT INTO colonias (nombre, id_alcaldia)
SELECT DISTINCT COALESCE(cl.colonia_hecho, 'NO ESPECIFICADA'), a.id_alcaldia
FROM carpetas_limpias cl
JOIN alcaldias a ON cl.alcaldia_hecho = a.nombre;

-- ============================================================================
-- 4. MIGRACIÓN DE LOS 2,098,743 REGISTROS A LA TABLA PRINCIPAL
-- ============================================================================

INSERT INTO carpetas_investigacion (
    id_carpeta, fecha_inicio, hora_inicio, fecha_hecho, hora_hecho,
    id_delito, id_competencia, id_fiscalia, id_agencia, id_unidad,
    id_colonia, latitud, longitud
)
SELECT
    cl.id_carpeta,
    cl.fecha_inicio,
    cl.hora_inicio,
    cl.fecha_hecho,
    cl.hora_hecho,
    d.id_delito,
    comp.id_competencia,
    f.id_fiscalia,
    ag.id_agencia,
    u.id_unidad,
    col.id_colonia,
    cl.latitud,
    cl.longitud
FROM carpetas_limpias cl
JOIN delitos d ON cl.delito = d.nombre
LEFT JOIN competencias comp ON cl.competencia = comp.nombre
LEFT JOIN fiscalias f ON cl.fiscalia = f.nombre
JOIN agencias ag ON cl.agencia = ag.nombre
LEFT JOIN unidades_investigacion u ON cl.unidad_investigacion = u.nombre
JOIN alcaldias a ON cl.alcaldia_hecho = a.nombre
JOIN colonias col ON col.nombre = COALESCE(cl.colonia_hecho, 'NO ESPECIFICADA')
                 AND col.id_alcaldia = a.id_alcaldia;

-- ============================================================================
-- 5. ÍNDICES PARA ACELERAR LAS CONSULTAS DE LA ETAPA 4 Y LA API (ETAPA 5)
-- ============================================================================

CREATE INDEX idx_carpetas_fecha_inicio ON carpetas_investigacion(fecha_inicio);
CREATE INDEX idx_carpetas_delito ON carpetas_investigacion(id_delito);
CREATE INDEX idx_carpetas_colonia ON carpetas_investigacion(id_colonia);
CREATE INDEX idx_carpetas_fiscalia ON carpetas_investigacion(id_fiscalia);

-- ============================================================================
-- 6. VERIFICACIÓN DE INTEGRIDAD (0 PÉRDIDAS)
-- ============================================================================

SELECT
    (SELECT COUNT(*) FROM carpetas_limpias) AS total_limpias,
    (SELECT COUNT(*) FROM carpetas_investigacion) AS total_normalizadas,
    (SELECT COUNT(*) FROM categorias_delito) AS cat_categorias,
    (SELECT COUNT(*) FROM delitos) AS cat_delitos,
    (SELECT COUNT(*) FROM alcaldias) AS cat_alcaldias,
    (SELECT COUNT(*) FROM colonias) AS cat_colonias;