# proyecto_valeria_oviedo

# Análisis y Normalización de Carpetas de Investigación (FGJ CDMX)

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
