# Café Andino — Decisiones técnicas del proyecto

## 1. Arquitectura general

La plataforma de datos se desarrolla sobre Snowflake y utiliza una arquitectura organizada en tres capas:

- **RAW:** recepción y almacenamiento de los datos originales.
- **STAGING:** limpieza, validación, normalización y preparación de los datos.
- **ANALYTICS:** información procesada y organizada para consultas y análisis del negocio.

La base de datos utilizada en el proyecto es `CAFE_ANDINO`.

Los esquemas principales son:

- `CAFE_ANDINO.RAW`
- `CAFE_ANDINO.STAGING`
- `CAFE_ANDINO.ANALYTICS`

Esta separación permite distinguir los datos recibidos, los datos preparados y la información destinada al análisis.

## 2. Organización de las fuentes de información

Se utilizan archivos CSV y JSON como fuentes de información.

### Archivos CSV

- `ventas_1.csv`
- `ventas_2.csv`
- `ventas_3.csv`
- `clientes.csv`

Los archivos contienen información relacionada con ventas y clientes.

### Archivos JSON

- `pedidos_1.json`
- `pedidos_2.json`
- `pedidos_3.json`

Los archivos contienen información de pedidos y sus respectivos detalles.

Los archivos originales deben conservarse como fuentes de referencia para las pruebas de calidad y la trazabilidad.

## 3. Organización de las tablas

### Capa RAW

Se definieron como objetos principales:

- `RAW.VENTAS`
- `RAW.CLIENTES`
- `RAW.PEDIDOS`

Los documentos JSON se manejan mediante el tipo de dato `VARIANT`, que permite almacenar información semiestructurada.

También se contempla el registro de información de origen y carga, mediante campos como `archivo_origen` y `fecha_carga`, según la estructura implementada.

### Capa STAGING

Se utilizan los siguientes objetos:

- `STAGING.CLIENTES`
- `STAGING.PEDIDOS_DETALLE`
- `STAGING.PEDIDOS_SIN_ITEMS`

Esta capa contiene información preparada para su posterior utilización analítica.

### Capa ANALYTICS

Se contemplan los siguientes objetos:

- `ANALYTICS.RESUMEN_DIARIO`
- `ANALYTICS.VENTAS_HISTORICO`
- `ANALYTICS.RESULTADOS_PRUEBAS_ROLES`

Estos objetos se utilizan para consolidar información, realizar análisis y documentar pruebas relacionadas con la seguridad.

La existencia y configuración actual de cada objeto deben verificarse directamente en Snowflake.

## 4. Reglas de calidad y transformación

Durante el procesamiento de la información se establecieron criterios para tratar los siguientes escenarios:

### Ventas inválidas

En `ventas_1.csv` se identificó un registro con una cantidad representada mediante el texto `"dos"`.

El valor no cumple el formato numérico esperado y debe tratarse como un dato inválido.

### Corrección de ventas

En `ventas_2.csv` se contempló la corrección de la venta con identificador 7 y el control de duplicados para evitar volver a insertar la venta 8.

También se trabajó con la normalización de fechas, incluyendo formatos de día/mes/año.

### Recuperación de precios

En `ventas_3.csv` se contempló la recuperación del precio unitario faltante utilizando el precio registrado para el mismo producto, cuando la información disponible lo permite.

### Tratamiento de pedidos

Se establecieron los siguientes criterios:

- El pedido 102 presentó una cantidad representada como texto y posteriormente recibió una corrección.
- El pedido 103 presentó información de ciudad faltante, cuya recuperación se planteó mediante la relación con los datos de clientes.
- El pedido 104 no contenía artículos y se contempló su registro en `STAGING.PEDIDOS_SIN_ITEMS`, sin generar detalles artificiales.
- El pedido 107 corresponde a un nuevo pedido incorporado durante el procesamiento incremental.

Las reglas deben respetar los datos de origen y evitar generar información que no esté respaldada por ellos.

## 5. Procesamiento incremental

El proyecto contempla el uso de componentes de Snowflake para automatizar la incorporación y el procesamiento de nuevos datos.

Se trabajó con los siguientes componentes:

- **Snowpipe:** automatización de la carga de archivos.
- **Stream:** identificación de cambios en las tablas.
- **Task:** programación de procesos.
- **Stored Procedure:** ejecución de la lógica de procesamiento.
- **Dynamic Table:** actualización de información analítica.

Se documentó el flujo relacionado con `PIPE_PEDIDOS`, el procesamiento de pedidos y la actualización de `ANALYTICS.RESUMEN_DIARIO`.

Los nombres y configuraciones exactas deben contrastarse con los scripts disponibles antes de realizar cualquier modificación.

## 6. Seguridad y control de acceso

Se definieron tres roles de negocio:

- `R_INGENIERIA`
- `R_ANALISIS`
- `R_GERENCIA`

La distribución de responsabilidades documentada es la siguiente:

### R_INGENIERIA

Orientado a las tareas de ingeniería y procesamiento de datos.

Se contempló acceso de lectura y escritura en RAW y STAGING, lectura en ANALYTICS y utilización de `WH_CARGA`.

### R_ANALISIS

Orientado a la consulta y análisis de información.

Se contempló acceso de lectura en STAGING y ANALYTICS, sin acceso directo a RAW, y utilización de `WH_CONSULTA`.

### R_GERENCIA

Orientado a la consulta de información consolidada para la gestión empresarial.

Se contempló acceso de lectura en ANALYTICS, sin acceso a RAW ni STAGING, y utilización de `WH_CONSULTA`.

### Políticas de seguridad

Se trabajó con políticas de protección y filtrado de información:

- `STAGING.MP_CORREO`: política de enmascaramiento sobre información de correo en `STAGING.CLIENTES`.
- `STAGING.RAP_CIUDAD`: política de acceso por filas documentada para `STAGING.CLIENTES` y `STAGING.PEDIDOS_DETALLE`.

Se documentó una prueba en la que el rol `R_ANALISIS` podía visualizar información de Bogotá.

Los privilegios y las políticas deben verificarse en Snowflake antes de asumir que continúan activos.

## 7. Rendimiento y recursos de cómputo

Se trabajó con dos warehouses:

- `WH_CARGA`: destinado a procesos de carga y procesamiento.
- `WH_CONSULTA`: destinado a consultas y análisis.

Se documentaron las siguientes configuraciones de referencia:

- Tamaño X-Small.
- Auto-Suspend de 60 segundos.
- Auto-Resume habilitado.

También se realizaron pruebas relacionadas con:

- Comparación de tamaños X-Small y Small.
- Uso de caché.
- Micro-particiones.
- Pruning.
- Análisis del Query Profile.
- Revisión del historial de consultas.

Se decidió regresar a tamaño X-Small después de las pruebas documentadas.

Los warehouses quedaron suspendidos al finalizar el trabajo registrado.

Estas configuraciones representan el estado documentado del ejercicio y no deben considerarse una comprobación del estado actual de Snowflake.

## 8. Resultados y pruebas de seguridad

Se documentó el uso de `ANALYTICS.RESULTADOS_PRUEBAS_ROLES` para registrar pruebas de acceso.

El ejercicio contempló 18 acciones, distribuidas entre los tres roles, con pruebas de operaciones permitidas y denegadas.

La existencia y los resultados actuales de estas pruebas deben verificarse mediante los scripts o la información disponible.

## 9. Reglas para el equipo de agentes

Todos los agentes deben respetar las siguientes decisiones:

1. Utilizar la arquitectura RAW, STAGING y ANALYTICS como referencia.
2. Consultar el contexto y la documentación antes de emitir recomendaciones.
3. Utilizar los nombres reales de las tablas, esquemas, roles y objetos.
4. No inventar resultados de consultas ni configuraciones.
5. Diferenciar las configuraciones documentadas de las verificadas.
6. No modificar datos ni ejecutar procesos sobre Snowflake sin la autorización correspondiente.
7. No conceder ni retirar privilegios por iniciativa propia.
8. No crear, modificar o eliminar políticas de seguridad sin aprobación humana.
9. No modificar warehouses ni sus configuraciones sin aprobación.
10. Registrar las recomendaciones, decisiones y verificaciones en la bitácora.

## 10. Información pendiente de verificación

Antes de considerar vigentes las configuraciones descritas, se debe comprobar:

- Existencia y estructura actual de las tablas.
- Configuración de Snowpipe, Streams, Tasks y procedimientos.
- Definición y estado de las Dynamic Tables.
- Privilegios efectivos de los roles.
- Definiciones y asignaciones de las políticas de seguridad.
- Configuración actual de los warehouses.
- Resultados de las pruebas registradas.

La documentación histórica sirve como referencia, pero no sustituye la verificación del estado real de Snowflake.
