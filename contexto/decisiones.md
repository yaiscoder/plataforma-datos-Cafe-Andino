# Decisiones de implementación del ejercicio Café Andino

Este registro organiza las decisiones y resultados especificados para las seis partes del ejercicio. Las validaciones descritas son las reportadas en ese registro; no representan ejecuciones realizadas desde este entorno.

## Parte 1. Entorno

### 1. Objetivo
Preparar un entorno Snowflake que separe la recepción y transformación de datos de las consultas analíticas y mantenga controlado el cómputo.

### 2. Implementación realizada
Se definió la base de datos `CAFE_ANDINO` con los esquemas `RAW`, `STAGING` y `ANALYTICS`. Se configuraron `WH_CARGA` y `WH_CONSULTA`, ambos de tamaño `XSMALL`, con suspensión automática después de 60 segundos y reanudación automática. `WH_CARGA` atiende cargas y transformaciones; `WH_CONSULTA`, consultas de usuarios y análisis.

### 3. Objetos de Snowflake involucrados
Base de datos `CAFE_ANDINO`, esquemas `RAW`, `STAGING`, `ANALYTICS` y warehouses `WH_CARGA`, `WH_CONSULTA`.

### 4. Decisiones técnicas y justificación
La organización por capas distingue los datos recibidos, los preparados y los destinados a consumo. La separación de warehouses aísla el cómputo de cargas del de consultas y permite controlar cada uso por separado. XSMALL, auto-suspend y auto-resume responden a la necesidad de limitar cómputo ocioso y permitir que el recurso arranque al necesitarse.

### 5. Validaciones y pruebas
La configuración indicada incluye tamaño XSMALL, suspensión a 60 segundos y reanudación automática para ambos warehouses.

### 6. Resultados obtenidos
Quedó definido un entorno de tres capas con cómputo separado para ingestión/transformación y consulta.

## Parte 2. Cargas por lotes

### 1. Objetivo
Ingerir ventas y clientes desde CSV preservando procedencia, rechazando datos inválidos y evitando duplicar ventas al recargar archivos.

### 2. Implementación realizada
Se crearon `RAW.VENTAS` y `RAW.CLIENTES`. Las cargas conservan las columnas de origen y `archivo_origen` y `fecha_carga`. Se configuraron File Formats y stages internos separados para ventas y clientes; `COPY INTO` carga los archivos desde dichos stages a RAW. `clientes.csv` alimenta el maestro de clientes.

`ventas_1.csv` se validó antes de cargar. La cantidad `dos` de la venta 7 se identificó como inválida; se rechazó esa fila y se cargaron las filas válidas. En `ventas_2.csv`, la venta 7 corregida se incorporó y la venta 8, ya existente, no se duplicó. La fecha día/mes/año de la venta 11 quedó normalizada a `2026-11-05`. `ventas_3.csv` no tenía `precio_unit`; se completó con el precio ya registrado para el mismo producto en las ventas cargadas. Se recargaron archivos para revisar unicidad por `id_venta`.

### 3. Objetos de Snowflake involucrados
`RAW.VENTAS`, `RAW.CLIENTES`, File Formats, stage interno de ventas, stage interno de clientes y cargas con `COPY INTO`.

### 4. Decisiones técnicas y justificación
Los stages separados mantienen las entradas por tipo de fuente. La validación previa permite localizar filas que no cumplen el tipo esperado; omitir el registro inválido permite conservar las filas válidas. La deduplicación por `id_venta` y la corrección de valores antes de integrarlos permiten recargas seguras y consistentes. Se preserva trazabilidad con archivo y fecha de carga.

### 5. Validaciones y pruebas
Se validó `ventas_1.csv` antes de cargar; se ubicó la cantidad no numérica de la venta 7. Se comprobó el tratamiento de la venta 8 ya existente, la venta 7 corregida, la fecha de venta 11 y la ausencia de `precio_unit` en `ventas_3.csv`. Se hizo una prueba de recarga para que cada `id_venta` apareciera una sola vez.

### 6. Resultados obtenidos
Las filas válidas de `ventas_1.csv` se cargaron omitiendo la venta 7 defectuosa; las cargas posteriores corrigieron y normalizaron los casos descritos. `clientes.csv` se cargó en `RAW.CLIENTES`. El resultado reportado de la prueba de recarga fue unicidad de cada `id_venta`.

## Parte 3. Pedidos JSON y carga continua

### 1. Objetivo
Conservar los documentos de pedidos originales y convertir sus productos a registros tabulares preparados para análisis, incluyendo llegada continua de archivos.

### 2. Implementación realizada
`RAW.PEDIDOS` conserva cada JSON completo en una columna `VARIANT`, junto con `archivo_origen` y `fecha_carga`. Un stage interno de pedidos recibe los archivos. `FLATTEN` descompone `items` y produce filas de producto en `STAGING.PEDIDOS_DETALLE`, con pedido, fecha, cliente, ciudad, producto, cantidad, precio y total de línea. `total_linea` es cantidad por precio.

En `pedidos_1.json`, la cantidad textual `"3"` del pedido 102 se convierte a número. La ciudad ausente del cliente del pedido 103 se recupera de `RAW.CLIENTES` mediante `id_cliente`. El pedido 104, sin productos, se registra en `STAGING.PEDIDOS_SIN_ITEMS` y no produce filas de detalle.

Se creó `PIPE_PEDIDOS` para cargar automáticamente JSON llegado a un nuevo stage interno hacia `RAW.PEDIDOS`. `pedidos_2.json` se usó para comprobar pedidos nuevos. Se revisaron el estado del pipe y el historial de carga.

### 3. Objetos de Snowflake involucrados
`RAW.PEDIDOS`, columna `VARIANT`, stage interno de pedidos, `PIPE_PEDIDOS`, `RAW.CLIENTES`, `STAGING.PEDIDOS_DETALLE` y `STAGING.PEDIDOS_SIN_ITEMS`.

### 4. Decisiones técnicas y justificación
Se conserva el JSON intacto en RAW para mantener la estructura de origen y se transforma en STAGING para facilitar consulta por producto. `FLATTEN` representa cada item como fila. El maestro resuelve el dato de ciudad ausente sin inventarlo. Los pedidos sin items se registran aparte para conservar su existencia sin generar detalle falso. Snowpipe automatiza la ingestión de archivos nuevos.

### 5. Validaciones y pruebas
Se comprobaron las reglas para pedidos 102, 103 y 104. Con `pedidos_2.json` se revisó el estado de `PIPE_PEDIDOS` y el historial de cargas para verificar procesamiento único de archivos.

### 6. Resultados obtenidos
El JSON original queda preservado en RAW y sus items se representan en el detalle de STAGING. Las irregularidades indicadas quedan normalizadas o registradas según corresponda. La llegada de pedidos nuevos se probó con `pedidos_2.json`.

## Parte 4. Procesamiento incremental

### 1. Objetivo
Procesar nuevos pedidos y correcciones de pedidos existentes sin duplicar el detalle y mantener actualizado el resumen diario.

### 2. Implementación realizada
Se creó un stream sobre `RAW.PEDIDOS`. `TASK_PEDIDOS_DETALLE` utiliza `WH_CARGA`, tiene frecuencia de cinco minutos y se activa cuando `SYSTEM$STREAM_HAS_DATA` indica cambios. La tarea procesa los registros nuevos aplicando las normalizaciones de la Parte 3. El procedimiento almacenado prepara los cambios del stream en una tabla temporal antes de actualizar `STAGING.PEDIDOS_DETALLE`; al recibir un `pedido_id` existente reemplaza sus filas anteriores.

`ANALYTICS.RESUMEN_DIARIO` es una tabla dinámica que agrupa por fecha, ciudad y producto y calcula unidades e ingresos desde `STAGING.PEDIDOS_DETALLE`, conforme a su retraso objetivo configurado. `pedidos_3.json` incorpora el pedido 107 y la versión corregida del 102, cuya cantidad pasa a 4. Al final se suspendieron la tarea y la tabla dinámica.

### 3. Objetos de Snowflake involucrados
Stream sobre `RAW.PEDIDOS`, `TASK_PEDIDOS_DETALLE`, `WH_CARGA`, `SYSTEM$STREAM_HAS_DATA`, procedimiento almacenado, tabla temporal de preparación, `STAGING.PEDIDOS_DETALLE` y tabla dinámica `ANALYTICS.RESUMEN_DIARIO`.

### 4. Decisiones técnicas y justificación
El stream delimita los cambios disponibles y la condición evita ejecutar la tarea cuando no hay datos. La preparación temporal permite aplicar los cambios antes de modificar el detalle. Reemplazar por `pedido_id` modela una nueva versión del pedido y evita sumar filas obsoletas. La tabla dinámica mantiene el agregado alineado con los cambios de la fuente sin requerir una recarga total manual.

### 5. Validaciones y pruebas
Con `pedidos_3.json` se verificó que el pedido 107 apareciera en detalle, que el pedido 102 quedara con cantidad 4 sin duplicar su versión anterior y que `ANALYTICS.RESUMEN_DIARIO` reflejara ambos cambios.

### 6. Resultados obtenidos
El procesamiento incremental reflejó el pedido nuevo y la corrección del existente en detalle y resumen. Al terminar las pruebas, `TASK_PEDIDOS_DETALLE` y `ANALYTICS.RESUMEN_DIARIO` quedaron suspendidos.

## Parte 5. Rendimiento y costos

### 1. Objetivo
Evaluar lectura de un histórico grande, cachés, pruning y tamaño del warehouse para orientar consultas con buen rendimiento y consumo controlado.

### 2. Implementación realizada
Se creó `ANALYTICS.VENTAS_HISTORICO` con al menos cinco millones de filas. Se probaron consultas por tienda y mes, comparando caché de resultados, ejecución sin caché de resultados y ejecución después de suspender y reanudar el warehouse. Se revisaron micro-particiones y pruning y se probó la agrupación por fecha comparando micro-particiones escaneadas antes y después de aplicar la organización definida.

Se comparó `WH_CONSULTA` en `XSMALL` y `SMALL`, se volvió a `XSMALL` al finalizar y se consultó el historial para identificar las tres consultas más lentas y proponer mejoras. Al terminar se suspendieron ambos warehouses.

### 3. Objetos de Snowflake involucrados
`ANALYTICS.VENTAS_HISTORICO`, `WH_CONSULTA`, historial de consultas y Query Profile.

### 4. Decisiones técnicas y justificación
Los metadatos de micro-particiones habilitan pruning cuando los filtros excluyen rangos de datos. La agrupación por fecha se evaluó para consultas temporales. La separación entre caché de resultados, caché local del warehouse y caché de metadatos permite interpretar diferentes efectos sobre mediciones. El tamaño del warehouse incide en el cómputo; volver a XSMALL y suspender recursos al finalizar limita créditos de cómputo.

### 5. Validaciones y pruebas
Query Profile se usó para revisar tiempo de ejecución, datos escaneados, uso de caché, micro-particiones consultadas y operaciones de mayor consumo. Se compararon los escenarios de caché y la ejecución luego de suspender/reanudar; se compararon XSMALL y SMALL. El historial se consultó para localizar las tres consultas más lentas.

### 6. Resultados obtenidos
Se retornó `WH_CONSULTA` a XSMALL y se suspendieron `WH_CARGA` y `WH_CONSULTA` al terminar. La revisión del historial produjo las tres consultas más lentas para proponer mejoras. No se consignan cifras de tiempos, escaneos o créditos porque no forman parte de los resultados especificados.

## Parte 6. Seguridad y control de acceso

### 1. Objetivo
Aplicar acceso por perfil, proteger correos y restringir la visibilidad de filas, y comprobar los permisos sin convertir accesos temporales de prueba en definitivos.

### 2. Implementación realizada
Se crearon `R_INGENIERIA`, `R_ANALISIS` y `R_GERENCIA` y se otorgaron a `SYSADMIN`. Los privilegios definitivos fueron:

| Rol | Privilegios de datos | Warehouse |
|---|---|---|
| `R_INGENIERIA` | Lectura y escritura en RAW y STAGING; lectura en ANALYTICS. | `WH_CARGA` |
| `R_ANALISIS` | Lectura en STAGING y ANALYTICS; sin acceso a RAW. | `WH_CONSULTA` |
| `R_GERENCIA` | Lectura únicamente en ANALYTICS. | `WH_CONSULTA` |

Se configuraron permisos sobre objetos existentes y futuros en los esquemas correspondientes. `STAGING.CLIENTES` se creó copiando `RAW.CLIENTES`. `ANALYTICS.RESULTADOS_PRUEBAS_ROLES` contiene `ROL`, `ACCION`, `RESULTADO`; se verificaron 18 acciones, con tres permitidas y tres rechazadas para cada rol.

La política `STAGING.MP_CORREO` se aplicó al correo de `STAGING.CLIENTES`: `R_INGENIERIA` ve el correo completo, `R_ANALISIS` ve el correo enmascarado con dominio (por ejemplo, `*****@ejemplo.com`) y `R_GERENCIA` ve únicamente asteriscos. La política `STAGING.RAP_CIUDAD` se aplicó a `STAGING.CLIENTES` y `STAGING.PEDIDOS_DETALLE`: `R_ANALISIS` ve únicamente filas de Bogotá y `R_INGENIERIA` todas las filas.

Se auditó mediante `SHOW GRANTS TO ROLE`. En una prueba temporal del enmascaramiento, `R_GERENCIA` recibió `USAGE` sobre `STAGING` y `SELECT` sobre `STAGING.CLIENTES`; ambos permisos se revocaron después de la prueba.

### 3. Objetos de Snowflake involucrados
Roles `R_INGENIERIA`, `R_ANALISIS`, `R_GERENCIA`; `SYSADMIN`; `WH_CARGA`, `WH_CONSULTA`; `RAW`, `STAGING`, `ANALYTICS`; `STAGING.CLIENTES`; `STAGING.PEDIDOS_DETALLE`; `ANALYTICS.RESULTADOS_PRUEBAS_ROLES`; políticas `STAGING.MP_CORREO` y `STAGING.RAP_CIUDAD`.

### 4. Decisiones técnicas y justificación
Los roles expresan perfiles distintos y se vinculan a los warehouses necesarios para sus actividades. Los privilegios a nivel de base, esquema, objeto y warehouse se combinan para determinar si una persona puede localizar, consultar o modificar datos y ejecutar consultas. Los grants para objetos futuros mantienen el patrón de acceso cuando se creen nuevos objetos. El enmascaramiento cambia el valor presentado según rol sin duplicar tablas; la política por filas filtra registros según el perfil. Los permisos temporales de `R_GERENCIA` se revocaron para preservar el acceso definitivo limitado a ANALYTICS.

### 5. Validaciones y pruebas
La tabla de resultados registró 18 acciones: tres permitidas y tres rechazadas para cada rol. `SHOW GRANTS TO ROLE` reportó 30 grants para `R_INGENIERIA`, 8 para `R_ANALISIS` y 4 para `R_GERENCIA`. Se verificó Enterprise Edition, compatible con las políticas de enmascaramiento y acceso por filas utilizadas. Se comprobó el enmascaramiento durante una concesión temporal a `R_GERENCIA` y luego se revocaron `USAGE` sobre `STAGING` y `SELECT` sobre `STAGING.CLIENTES`.

### 6. Resultados obtenidos
Los resultados reportados son 30, 8 y 4 grants respectivamente, y 18 acciones de prueba con la distribución indicada. Enterprise Edition fue verificada. Los permisos de prueba de `R_GERENCIA` no pertenecen a su conjunto definitivo.
