import os
from typing import Optional
from dotenv import load_dotenv
from fastapi import FastAPI, HTTPException, Query
import psycopg2
from psycopg2.extras import RealDictCursor

load_dotenv()

app = FastAPI(
    title="API Carpetas de Investigación FGJ CDMX",
    description="API REST conectada a PostgreSQL (esquema normalizado 4FN) con 2.09M de registros.",
    version="1.0.0",
)


def get_connection():
    return psycopg2.connect(
        host=os.getenv("DB_HOST", "localhost"),
        port=os.getenv("DB_PORT", "5423"),
        dbname=os.getenv("DB_NAME", "proyecto_final"),
        user=os.getenv("DB_USER", "postgres"),
        password=os.getenv("DB_PASSWORD", ""),
        cursor_factory=RealDictCursor,
    )


@app.get("/", tags=["General"])
def root():
    return {
        "mensaje": "API FGJ CDMX activa",
        "documentacion": "/docs",
        "endpoints": [
            "/alcaldias",
            "/resumen/anual",
            "/delitos/top",
            "/carpetas/{id_carpeta}",
        ],
    }


@app.get("/alcaldias", tags=["Catálogos"])
def listar_alcaldias():
    with get_connection() as conn:
        with conn.cursor() as cur:
            cur.execute("SELECT id_alcaldia, nombre FROM alcaldias ORDER BY nombre;")
            return cur.fetchall()


@app.get("/resumen/anual", tags=["Analítica"])
def resumen_anual():
    query = """
        WITH conteo_anual AS (
            SELECT
                EXTRACT(YEAR FROM fecha_inicio)::INT AS anio,
                COUNT(*) AS total_carpetas
            FROM carpetas_investigacion
            WHERE fecha_inicio IS NOT NULL
            GROUP BY 1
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
    """
    with get_connection() as conn:
        with conn.cursor() as cur:
            cur.execute(query)
            return cur.fetchall()


@app.get("/delitos/top", tags=["Analítica"])
def top_delitos(
    alcaldia: Optional[str] = Query(None, description="Ej. CUAUHTEMOC, IZTAPALAPA"),
    limit: int = Query(10, ge=1, le=50, description="Cantidad de delitos a mostrar"),
):
    params = []
    filtro_alcaldia = ""
    if alcaldia:
        filtro_alcaldia = "WHERE a.nombre = UPPER(TRIM(%s))"
        params.append(alcaldia)

    params.append(limit)

    query = f"""
        SELECT
            d.nombre AS delito,
            cd.nombre AS categoria,
            COUNT(*) AS total_carpetas
        FROM carpetas_investigacion ci
        JOIN delitos d ON ci.id_delito = d.id_delito
        JOIN categorias_delito cd ON d.id_categoria = cd.id_categoria
        JOIN colonias col ON ci.id_colonia = col.id_colonia
        JOIN alcaldias a ON col.id_alcaldia = a.id_alcaldia
        {filtro_alcaldia}
        GROUP BY d.nombre, cd.nombre
        ORDER BY total_carpetas DESC
        LIMIT %s;
    """
    with get_connection() as conn:
        with conn.cursor() as cur:
            cur.execute(query, params)
            resultados = cur.fetchall()
            if alcaldia and not resultados:
                raise HTTPException(status_code=404, detail="Alcaldía no encontrada")
            return resultados


@app.get("/carpetas/{id_carpeta}", tags=["Carpetas"])
def detalle_carpeta(id_carpeta: int):
    query = """
        SELECT
            ci.id_carpeta,
            ci.fecha_inicio,
            ci.hora_inicio,
            ci.fecha_hecho,
            ci.hora_hecho,
            d.nombre AS delito,
            cd.nombre AS categoria_delito,
            comp.nombre AS competencia,
            f.nombre AS fiscalia,
            ag.nombre AS agencia,
            u.nombre AS unidad_investigacion,
            col.nombre AS colonia,
            a.nombre AS alcaldia,
            ci.latitud,
            ci.longitud
        FROM carpetas_investigacion ci
        JOIN delitos d ON ci.id_delito = d.id_delito
        JOIN categorias_delito cd ON d.id_categoria = cd.id_categoria
        LEFT JOIN competencias comp ON ci.id_competencia = comp.id_competencia
        LEFT JOIN fiscalias f ON ci.id_fiscalia = f.id_fiscalia
        JOIN agencias ag ON ci.id_agencia = ag.id_agencia
        LEFT JOIN unidades_investigacion u ON ci.id_unidad = u.id_unidad
        JOIN colonias col ON ci.id_colonia = col.id_colonia
        JOIN alcaldias a ON col.id_alcaldia = a.id_alcaldia
        WHERE ci.id_carpeta = %s;
    """
    with get_connection() as conn:
        with conn.cursor() as cur:
            cur.execute(query, (id_carpeta,))
            carpeta = cur.fetchone()
            if not carpeta:
                raise HTTPException(status_code=404, detail="Carpeta no encontrada")
            return carpeta