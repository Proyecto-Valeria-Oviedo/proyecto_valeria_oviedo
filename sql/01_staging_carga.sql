-- 1. Crear tabla de staging (todas las columnas en TEXT para evitar errores de carga)
DROP TABLE IF EXISTS staging_carpetas;

CREATE TABLE staging_carpetas (
    anio_inicio TEXT,
    mes_inicio TEXT,
    fecha_inicio TEXT,
    hora_inicio TEXT,
    anio_hecho TEXT,
    mes_hecho TEXT,
    fecha_hecho TEXT,
    hora_hecho TEXT,
    delito TEXT,
    categoria_delito TEXT,
    competencia TEXT,
    fiscalia TEXT,
    agencia TEXT,
    unidad_investigacion TEXT,
    colonia_hecho TEXT,
    colonia_catalogo TEXT,
    alcaldia_hecho TEXT,
    alcaldia_catalogo TEXT,
    municipio_hecho TEXT,
    latitud TEXT,
    longitud TEXT
);