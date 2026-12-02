# proyecto_valeria_oviedo

# Análisis y Normalización de Carpetas de Investigación (FGJ CDMX)
Valeria Yhelenna Oviedo Valle

## Enlace al conjunto de datos original
* **Fuente directa:** [Portal de Datos Abiertos de la Ciudad de México - Carpetas de investigación FGJ]([https://datos.cdmx.gob.mx/dataset/carpetas-de-investigacion-fgj-de-la-ciudad-de-mexico](https://datos.cdmx.gob.mx/dataset/carpetas-de-investigacion-fgj-de-la-ciudad-de-mexico/resource/35e87ce4-8e40-4de4-8dac-0b59645c13eb)) *(ajusta el enlace si descargaste un año o versión específica)*.

---

## Descripción del conjunto de datos

* **Resumen:** El conjunto de datos contiene el registro histórico de las carpetas de investigación iniciadas por delitos en la Ciudad de México, detallando la fecha y hora de inicio de la carpeta, la fecha y hora del hecho, la clasificación del delito, la instancia ministerial encargada y la ubicación geográfica del incidente.
* **Origen y Autoría:** Fiscalía General de Justicia de la Ciudad de México (FGJCDMX), publicado a través de la Agencia Digital de Innovación Pública (ADIP).
* **Justificación:** Transparentar la incidencia delictiva en la capital para facilitar la rendición de cuentas, el análisis criminológico, el diseño de políticas públicas de seguridad y la toma de decisiones basada en evidencia.
* **Disponibilidad y Acceso:** Acceso público y gratuito en formato `.csv` a través del Portal de Datos Abiertos de la CDMX (https://datos.cdmx.gob.mx).
* **Periodicidad de Actualización:** Mensual (se actualiza conforme la FGJ consolida los reportes de incidencia delictiva).
* **Dimensiones:** `2,098,742` registros (filas) y **21** variables (columnas).

---

## Diccionario de Datos

Nota: en la página del gobierno todos los datos aparecen como text, pero en la tabla siguiente se documentan como aparecerán en la normalización en SQL. 

| Nombre de la columna | Tipo de dato | Descripción técnica / Significado |
| :--- | :--- | :--- |
| `anio_inicio` | Entero | Año en el que se inició formalmente la carpeta de investigación. |
| `mes_inicio` | Texto | Mes en el que se inició la carpeta de investigación. |
| `fecha_inicio` | Fecha | Fecha completa de apertura de la carpeta de investigación. |
| `hora_inicio` | Hora | Hora exacta en la que se registró el inicio de la carpeta. |
| `anio_hecho` | Entero | Año en el que ocurrió el presunto delito. |
| `mes_hecho` | Texto | Mes en el que ocurrió el presunto delito. |
| `fecha_hecho` | Fecha | Fecha completa en la que ocurrió el hecho delictivo. |
| `hora_hecho` | Hora | Hora aproximada o exacta en la que ocurrió el delito. |
| `delito` | Texto | Descripción específica del delito registrado. |
| `categoria_delito` | Texto | Clasificación general o de alto impacto a la que pertenece el delito. |
| `competencia` | Texto | Fuero o jurisdicción del delito (ej. Fuero Común, Fuero Federal). |
| `fiscalia` | Texto | Fiscalía territorial o especializada que atiende la carpeta. |
| `agencia` | Texto | Clave o nombre de la agencia del Ministerio Público receptora. |
| `unidad_investigacion` | Texto | Unidad específica encargada de dar seguimiento a la investigación. |
| `colonia_hecho` | Texto | Nombre de la colonia donde ocurrió el hecho según el registro inicial. |
| `colonia_catalogo` | Texto | Nombre estandarizado de la colonia según el catálogo oficial de la CDMX. |
| `alcaldia_hecho` | Texto | Alcaldía donde ocurrió el hecho según el registro inicial. |
| `alcaldia_catalogo` | Texto | Nombre estandarizado de la alcaldía según el catálogo oficial de la CDMX. |
| `municipio_hecho` | Texto | Municipio donde ocurrió el hecho (aplica si el registro involucra zonas limítrofes o foráneas). |
| `latitud` | Decimal | Coordenada geográfica de latitud del lugar del hecho. |
| `longitud` | Decimal | Coordenada geográfica de longitud del lugar del hecho. |


---

## Clasificación de Variables

* **Variables Cuantitativas:** `latitud`, `longitud` (continuas geográficas) y `anio_inicio`, `anio_hecho` (discretas temporales).
* **Variables Cualitativas:** `mes_inicio`, `mes_hecho`, `delito`, `categoria_delito`, `competencia`, `fiscalia`, `agencia`, `unidad_investigacion`, `colonia_hecho`, `colonia_catalogo`, `alcaldia_hecho`, `alcaldia_catalogo`, `municipio_hecho`.
* **Texto No Estructurado:** No existen columnas de texto libre o narrativas extensas (como declaraciones). Aunque campos como `delito` o `colonia_hecho` son cadenas de texto con posibles inconsistencias de captura, funcionan como atributos categóricos.
* **Series Temporales:** `fecha_inicio`, `hora_inicio`, `anio_inicio`, `mes_inicio`, `fecha_hecho`, `hora_hecho`, `anio_hecho`, `mes_hecho`.

---

## Visión Estratégica y Consideraciones Éticas

* **Visión Estratégica:** El objetivo principal es diseñar una base de datos relacional normalizada (hasta 4FN) exclusivamente mediante SQL para eliminar redundancias, corregir inconsistencias entre campos originales y de catálogo, y habilitar consultas analíticas avanzadas. Con el esquema final se buscará analizar tendencias temporales de incidencia delictiva, identificar patrones geográficos por alcaldía/colonia, medir el rezago entre la fecha del hecho y la fecha de denuncia, y evaluar la carga de trabajo por fiscalía y agencia, exponiendo finalmente los datos mediante una API REST con FastAPI.
* **Consideraciones Éticas:**
  * **Privacidad y datos sensibles:** Aunque los datos están anonimizados (no incluyen nombres de víctimas ni imputados), las coordenadas geográficas (`latitud` y `longitud`) deben manejarse con cuidado para evitar la re-identificación de incidentes específicos en domicilios particulares.
  * **Sesgo de subregistro (cifra negra):** Los datos solo reflejan delitos denunciados ante el Ministerio Público, no la totalidad de delitos cometidos. Las conclusiones deben aclarar este sesgo para no estigmatizar colonias o alcaldías únicamente por tener mayor tasa de denuncia.



## Etapa 2: Carga, Análisis Exploratorio (EDA) y Limpieza

### 1. Carga preliminar (`sql/01_staging_carga.sql`)
Se cargaron **2,098,743 registros** en la tabla temporal `staging_carpetas` con las 21 columnas originales en formato `TEXT` para evitar errores de parseo antes de auditar la calidad de los datos.

### 2. Hallazgos del Análisis Exploratorio (`sql/02_analisis_exploratorio.sql`)

| Dimensión | Hallazgo principal | Decisión aplicada |
| :--- | :--- | :--- |
| **Volumen y rango temporal** | 2,098,743 carpetas iniciadas entre `2016-01-01` y `2024-10-25` (hechos registrados desde `1906-06-02`). | Conservar el universo completo de registros. |
| **Columna sin utilidad** | `alcaldia_catalogo` presenta **2,081,157 valores nulos (99.16%)** y el resto corresponde únicamente a `"CDMX (indeterminada)"`. | Descartar `alcaldia_catalogo` y utilizar `alcaldia_hecho` (0 nulos). |
| **Valores nulos / `'NA'`** | `competencia` (50.7% nulos), `colonia_catalogo` (5.9%), `colonia_hecho` (4.9%), `latitud`/`longitud` (4.8%). | Estandarizar cadenas vacías y `'NA'` como `NULL` nativo de SQL. |
| **Duplicados categóricos** | 4 delitos presentaban variantes por mayúsculas o espacios, elevando el catálogo de 353 a 357 valores distintos. | Normalizar textos con `UPPER(TRIM(...))`. |
| **Columnas redundantes** | 0 discrepancias entre `anio_inicio`/`anio_hecho` y sus fechas correspondientes. | Eliminar `anio_*` y `mes_*` (son atributos derivados de `fecha_*`). |
| **Inconsistencias lógicas** | 89 registros con `fecha_hecho > fecha_inicio` y 2 registros con coordenadas fuera del polígono de la CDMX (longitud hasta `-100.23`). | Asignar `NULL` a `fecha_hecho` en los 89 casos invertidos y a las 2 coordenadas atípicas. |
| **Distribución categórica** | `DELITO DE BAJO IMPACTO` concentra el **81.6%** (1,711,755) de las carpetas, seguido de robo a transeúnte (104,401) y robo de vehículo (90,384). | Conservar íntegro para las consultas analíticas. |

### 3. Validación post-limpieza (`sql/03_limpieza.sql`)
Tras ejecutar el script de transformación sobre `carpetas_limpias`:
- **Total de registros:** 2,098,743 (0 pérdidas).
- **Delitos únicos:** 353 (duplicados resueltos).
- **Fechas invertidas restantes:** 0.
- **Coordenadas fuera de rango restantes:** 0.



## Etapa 3: Modelado Relacional y Normalización (hasta 4FN)

### 1. Verificación empírica de dependencias funcionales
Antes de definir el esquema final, se auditaron las dependencias reales sobre `carpetas_limpias`:
- `delito -> categoria_delito`: **0 violaciones** (relación 1 a 1 estricta; se modela como jerarquía).
- `delito -> competencia`: **186 violaciones** (un mismo delito puede tener distinta competencia según el caso; se modela como catálogo independiente).
- `agencia -> fiscalia`: **134 violaciones** (una misma agencia aparece adscrita a más de una fiscalía; se modelan como catálogos independientes).
- `colonia -> alcaldia`: **264 violaciones** (existen colonias homónimas en distintas alcaldías; se modela con restricción `UNIQUE(nombre, id_alcaldia)`).

### 2. Proceso de Normalización
- **1FN (Primera Forma Normal):** Todos los atributos son atómicos, se eliminaron columnas derivadas (`anio_*`, `mes_*`), se descartó `alcaldia_catalogo` (99.16% nulos) y se asignó una llave primaria única (`id_carpeta`).
- **2FN (Segunda Forma Normal):** Al utilizar llaves primarias simples (sustitutas `SERIAL`/`BIGINT`) en todas las tablas, no existen dependencias parciales.
- **3FN (Tercera Forma Normal):** Se eliminaron las dependencias transitivas extrayendo los catálogos descriptivos (`categorias_delito`, `delitos`, `alcaldias`, `colonias`, `competencias`, `fiscalias`, `agencias`, `unidades_investigacion`). En particular, `carpetas_investigacion` referencia únicamente `id_delito` (que determina `id_categoria`) e `id_colonia` (que determina `id_alcaldia`).
- **BCNF y 4FN (Forma Normal de Boyce-Codd y Cuarta Forma Normal):** Todo determinante en cada tabla es una llave candidata (`PRIMARY KEY` o `UNIQUE`). Al separar `competencias`, `fiscalias`, `agencias` y `unidades_investigacion` en catálogos independientes referenciados desde la carpeta, se evitan dependencias multivaluadas no triviales y anomalías de actualización.

### 3. Diagrama Entidad-Relación (ER)

```mermaid
erDiagram
    categorias_delito ||--o{ delitos : "clasifica"
    delitos ||--o{ carpetas_investigacion : "tipifica"
    competencias ||--o{ carpetas_investigacion : "asigna"
    fiscalias ||--o{ carpetas_investigacion : "atiende"
    agencias ||--o{ carpetas_investigacion : "registra"
    unidades_investigacion ||--o{ carpetas_investigacion : "investiga"
    alcaldias ||--o{ colonias : "contiene"
    colonias ||--o{ carpetas_investigacion : "ubica"

    categorias_delito {
        int id_categoria PK
        text nombre UK
    }
    delitos {
        int id_delito PK
        text nombre UK
        int id_categoria FK
    }
    competencias {
        int id_competencia PK
        text nombre UK
    }
    fiscalias {
        int id_fiscalia PK
        text nombre UK
    }
    agencias {
        int id_agencia PK
        text nombre UK
    }
    unidades_investigacion {
        int id_unidad PK
        text nombre UK
    }
    alcaldias {
        int id_alcaldia PK
        text nombre UK
    }
    colonias {
        int id_colonia PK
        text nombre
        int id_alcaldia FK
    }
    carpetas_investigacion {
        bigint id_carpeta PK
        date fecha_inicio
        time hora_inicio
        date fecha_hecho
        time hora_hecho
        int id_delito FK
        int id_competencia FK
        int id_fiscalia FK
        int id_agencia FK
        int id_unidad FK
        int id_colonia FK
        numeric latitud
        numeric longitud
    }
```



## Etapa 4: Consultas Analíticas Avanzadas (`sql/05_consultas_analiticas.sql`)

Sobre el esquema normalizado en 4FN se ejecutaron 6 consultas analíticas utilizando `JOIN`s múltiples, CTEs (`WITH`), agregaciones condicionales (`FILTER`), percentiles y funciones de ventana (`LAG`, `DENSE_RANK`, `SUM() OVER`).

### 1. Evolución anual y variación interanual (YoY)
- **Pico histórico:** 2018 registró el mayor volumen con **255,348** carpetas (+11.84% vs. 2017).
- **Efecto pandemia:** En 2020 las carpetas cayeron **-18.50%** (204,121), seguido de un rebote de **+12.96%** en 2021 y estabilización en 2022–2023 (~240 mil anuales).
- **Nota 2024:** La caída aparente de -20.56% (192,552) se debe a que el corte del dataset llega al 25 de octubre de 2024 (año incompleto).

### 2. Perfil delictivo por alcaldía (Top 3 con `DENSE_RANK`)
- **Violencia familiar** es el delito #1 en **13 de las 16 alcaldías** (destacando Iztapalapa con 45,822 y Gustavo A. Madero con 31,381).
- **Fraude** desplaza al primer lugar únicamente en las 3 alcaldías con mayor concentración comercial y financiera: **Cuauhtémoc** (36,297), **Benito Juárez** (19,976) y **Miguel Hidalgo** (14,071).

### 3. Proporción de delitos de alto impacto vs. bajo impacto
- **Mayor proporción de alto impacto:** **Iztapalapa** (19.35% sobre 304,367 carpetas) y **Gustavo A. Madero** (17.00% sobre 209,034).
- **Mayor volumen total, menor severidad relativa:** **Cuauhtémoc** concentra el mayor número de carpetas de toda la ciudad (318,787), pero solo el 11.93% corresponde a alto impacto debido al peso de fraudes y robos de bajo impacto.
- **Menor proporción de alto impacto:** **Cuajimalpa** (6.58%) y **Milpa Alta** (9.82%).
- *Observación de calidad de datos:* Se detectaron 24,896 registros con la cadena literal `'NAN'` en `alcaldia_hecho` (35.85% de alto impacto), lo cual evidencia registros sin georreferenciación territorial exacta.

### 4. Rezago en la denuncia (`fecha_inicio - fecha_hecho`)
- **Violación** presenta el mayor rezago promedio (**470.4 días**) y la mediana más alta (**3.0 días**), reflejando un volumen importante de denuncias presentadas meses o años después del hecho.
- **Delitos de reacción inmediata:** `HOMICIDIO DOLOSO`, `LESIONES DOLOSAS POR DISPARO DE ARMA DE FUEGO`, `ROBO A TRANSEÚNTE` y `SECUESTRO` presentan una **mediana de 0.0 días** (se denuncian el mismo día del incidente).

### 5. Franjas horarias de mayor incidencia en robos
| Franja horaria | Total de robos | % del total |
| :--- | :---: | :---: |
| 1. Madrugada (00:00 - 05:59) | 31,337 | 11.72% |
| 2. Mañana (06:00 - 11:59) | 66,490 | 24.87% |
| 3. Tarde (12:00 - 17:59) | 82,187 | 30.74% |
| 4. Noche (18:00 - 23:59) | 87,334 | 32.67% |

El **63.41%** de los robos se concentra entre las 12:00 y las 23:59 horas.

### 6. Análisis de Pareto: Carga operativa por fiscalía
- Las **10 fiscalías principales** concentran el **45.22%** de todas las carpetas de la ciudad.
- La **Agencia de Denuncia Digital** ocupa el #1 individual con **150,858 carpetas (7.19%)**, confirmando la adopción del canal digital.
- Se observa duplicidad de nomenclatura territorial (ej. `INVESTIGACIÓN EN IZTAPALAPA` y `FISCALÍA DE INVESTIGACIÓN TERRITORIAL EN IZTAPALAPA`) derivada de la transición institucional de PGJ a FGJ; sumando ambas denominaciones, Iztapalapa y Cuauhtémoc concentran más del 21% de la carga operativa total.



## Etapa 5: API REST con FastAPI (`api/main.py`)

Se implementó una API REST conectada directamente a PostgreSQL (`proyecto_final`) sobre el esquema normalizado en 4FN, utilizando `FastAPI`, `psycopg2` y variables de entorno (`.env`) para resguardar credenciales.

### Endpoints disponibles
| Método | Ruta | Descripción |
| :--- | :--- | :--- |
| `GET` | `/` | Estado de la API y listado de rutas disponibles. |
| `GET` | `/alcaldias` | Catálogo completo de alcaldías registradas. |
| `GET` | `/resumen/anual` | Evolución anual de carpetas y variación porcentual interanual (YoY). |
| `GET` | `/delitos/top` | Top delitos más frecuentes (con filtros opcionales `alcaldia` y `limit`). |
| `GET` | `/carpetas/{id_carpeta}` | Detalle completo de una carpeta reconstruido mediante `JOIN`s entre catálogos. |

### Ejecución local
1. Instalar dependencias:
   ```bash
   python3 -m pip install -r requirements.txt




