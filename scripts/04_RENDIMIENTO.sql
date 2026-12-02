USE ROLE SYSADMIN;
USE WAREHOUSE WH_CONSULTA;
USE DATABASE CAFE_ANDINO;
USE SCHEMA ANALYTICS;

-- Generar 5 millones de ventas

CREATE OR REPLACE TABLE CAFE_ANDINO.ANALYTICS.VENTAS_HISTORICO AS
SELECT
    SEQ4() + 1 AS ID_VENTA,

    DATEADD(
        DAY,
        UNIFORM(0, 699, RANDOM()),
        '2025-01-01'::DATE
    ) AS FECHA,

    CASE UNIFORM(1, 4, RANDOM())
        WHEN 1 THEN 'Bogotá'
        WHEN 2 THEN 'Medellín'
        ELSE 'Cali'
    END AS TIENDA,

    CASE UNIFORM(1, 4, RANDOM())
        WHEN 1 THEN 'Café americano'
        WHEN 2 THEN 'Capuchino'
        ELSE 'Croissant'
    END AS PRODUCTO,

    UNIFORM(1, 11, RANDOM()) AS CANTIDAD,

    CASE PRODUCTO
        WHEN 'Café americano' THEN 6500
        WHEN 'Capuchino' THEN 9000
        ELSE 8000
    END AS PRECIO_UNIT

FROM TABLE(GENERATOR(ROWCOUNT => 5000000));

SELECT *
FROM CAFE_ANDINO.ANALYTICS.VENTAS_HISTORICO
LIMIT 10;


SELECT COUNT(*) AS TOTAL_REGISTROS
FROM CAFE_ANDINO.ANALYTICS.VENTAS_HISTORICO;

--  Ingresos por tienda y por mes de 2026

SELECT
    TIENDA,
    DATE_TRUNC('MONTH', FECHA) AS MES,
    SUM(CANTIDAD * PRECIO_UNIT) AS INGRESOS
FROM CAFE_ANDINO.ANALYTICS.VENTAS_HISTORICO
WHERE FECHA >= '2026-01-01'
  AND FECHA < '2027-01-01'
GROUP BY
    TIENDA,
    DATE_TRUNC('MONTH', FECHA)
ORDER BY
    MES,
    TIENDA;
    
-- A. Primera vez
-- 1s, 36 filas, 10.89MB

-- B. Inmediatamente después
-- 143ms, 36 filas

-- C. Con el caché de resultados desactivado en la sesión
ALTER SESSION SET USE_CACHED_RESULT = FALSE;
-- 1s, 36 filas, 10.89MB

-- D. Después de suspender y reanudar el warehouse
ALTER WAREHOUSE WH_CONSULTA SUSPEND;
ALTER WAREHOUSE WH_CONSULTA RESUME;
-- 833ms, 36 filas, 10.89MB

-- Tabla con tiempo total, los datos escaneados y si se usó algún caché en cada caso
-- Situacion | Tiempo | Datos escaneados | Cache utilizado
-- A         | 1.0 s  | 10.89 MB         | No
-- B         | 143 ms | Sin nuevo escaneo| Result Cache (100%)
-- C         | 1.0 s  | 10.89 MB         | No
-- D         | 833 ms | 10.89 MB         | No

-- Ejecutar la situación (c) con WH_CONSULTA en tamaño XSMALL y luego en tamaño SMALL
ALTER WAREHOUSE WH_CONSULTA
SET WAREHOUSE_SIZE = 'SMALL';
SHOW WAREHOUSES LIKE 'WH_CONSULTA';
-- 1.2s, 36 filas, 10.89MB

/* Conviene aumentar el tamaño del Warehouse cuando se procesan grandes volúmenes de datos, 
existen consultas complejas o hay muchas consultas ejecutándose simultáneamente.
No conviene aumentarlo para consultas pequeñas que ya tienen buenos tiempos de respuesta,
porque se consumen más créditos sin obtener necesariamente una mejora de rendimiento.*/

ALTER WAREHOUSE WH_CONSULTA
SET WAREHOUSE_SIZE = 'XSMALL';


-- Consultar las ventas de enero de 2026
SELECT
    TIENDA,
    DATE_TRUNC('MONTH', FECHA) AS MES,
    SUM(CANTIDAD * PRECIO_UNIT) AS INGRESOS
FROM VENTAS_HISTORICO
WHERE FECHA >= '2026-01-01'
  AND FECHA < '2026-02-01'
GROUP BY
    TIENDA,
    DATE_TRUNC('MONTH', FECHA)
ORDER BY TIENDA;

-- RESULTADOS ANTES DEL CLUSTERING
-- Tiempo total: 1.1 segundos
-- Datos escaneados: 10.89 MB
-- Micro-particiones escaneadas: 1
-- Micro-particiones totales: 1
-- Porcentaje escaneado desde cache: 0%
-- Filas del resultado: 3


ALTER TABLE CAFE_ANDINO.ANALYTICS.VENTAS_HISTORICO
CLUSTER BY (FECHA);

SELECT SYSTEM$CLUSTERING_INFORMATION(
    'CAFE_ANDINO.ANALYTICS.VENTAS_HISTORICO',
    '(FECHA)'
);

ALTER SESSION SET USE_CACHED_RESULT = FALSE;

-- repetir consulta del mes de enero
-- RESULTADOS DESPUES DEL CLUSTERING
-- Clustering key: FECHA
-- Estado de clustering: OPTIMA
-- Tiempo total: 1.0 segundos
-- Datos escaneados: 10.89 MB
-- Micro-particiones escaneadas: 1
-- Micro-particiones totales: 1
-- Porcentaje escaneado desde cache: 0%



-- TRES CONSULTAS MAS LENTAS

SELECT
    QUERY_ID,
    START_TIME,
    TOTAL_ELAPSED_TIME / 1000.0 AS TIEMPO_SEGUNDOS,
    BYTES_SCANNED / 1024 / 1024 AS MB_ESCANEADOS,
    WAREHOUSE_NAME,
    EXECUTION_STATUS,
    QUERY_TEXT
FROM TABLE(
    CAFE_ANDINO.INFORMATION_SCHEMA.QUERY_HISTORY(
        DATEADD('DAY', -6, CURRENT_TIMESTAMP()),
        CURRENT_TIMESTAMP(),
        10000
    )
)
WHERE WAREHOUSE_NAME IN ('WH_CARGA', 'WH_CONSULTA')
  AND QUERY_TEXT NOT ILIKE '%QUERY_HISTORY%'
ORDER BY TOTAL_ELAPSED_TIME DESC
LIMIT 3;


-- 1. INSERT INTO STAGING.PEDIDOS_SIN_ITEMS
/* Tiempo: 12.317 segundos
Warehouse: WH_CARGA
Mejora: Filtrar los registros antes de insertarlos
y evitar reprocesar registros que ya existen.*/

-- 2. CREATE OR REPLACE TABLE VENTAS_HISTORICO
/* Tiempo: 5.373 segundos
Warehouse: WH_CONSULTA
Mejora: Optimizar la generacion de los registros
y evitar calculos repetidos durante su creacion.*/

-- 3. CALL RAW.PROCESAR_PEDIDOS()
/*Tiempo: 4.110 segundos
Warehouse: WH_CARGA
Mejora: Procesar unicamente pedidos nuevos o modificados
para evitar recorrer informacion que no ha cambiado.*/


-- Suspender WAREHOUSES
ALTER WAREHOUSE WH_CARGA SUSPEND;
ALTER WAREHOUSE WH_CONSULTA SUSPEND;
SHOW WAREHOUSES;