# Matriz de responsabilidades del ejercicio Café Andino

Esta matriz distribuye las actividades de las seis partes del ejercicio entre la persona responsable y los agentes especializados. Los agentes pueden analizar, diseñar, revisar y documentar; no ejecutan SQL ni modifican Snowflake. Si una tarea implica ejecución o cambios, la persona los realiza y revisa la propuesta antes de proceder.

| Parte | Actividad | Esfuerzo | Impacto | Responsable | Revisión humana |
|---|---|---|---|---|---|
| Parte 1. Entorno | Diseñar la creación de la base de datos `CAFE_ANDINO` | Medio | Alto | Ambos | Sí |
| Parte 1. Entorno | Crear la base de datos `CAFE_ANDINO` en Snowflake | Medio | Alto | Persona | Sí |
| Parte 1. Entorno | Diseñar la organización de los esquemas `RAW`, `STAGING` y `ANALYTICS` | Bajo | Medio | Agente | No |
| Parte 1. Entorno | Crear los esquemas `RAW`, `STAGING` y `ANALYTICS` | Bajo | Alto | Persona | Sí |
| Parte 1. Entorno | Proponer la separación de cómputo entre cargas y consultas | Bajo | Medio | Agente | No |
| Parte 1. Entorno | Configurar `WH_CARGA` y `WH_CONSULTA` | Medio | Alto | Persona | Sí |
| Parte 1. Entorno | Configurar tamaño `XSMALL`, suspensión automática a 60 segundos y reanudación automática | Bajo | Alto | Persona | Sí |
| Parte 2. Cargas por lotes | Diseñar `RAW.VENTAS` y `RAW.CLIENTES` con campos de origen, `archivo_origen` y `fecha_carga` | Medio | Medio | Ambos | Sí |
| Parte 2. Cargas por lotes | Crear `RAW.VENTAS` y `RAW.CLIENTES` | Medio | Alto | Persona | Sí |
| Parte 2. Cargas por lotes | Proponer File Formats y stages internos separados para ventas y clientes | Medio | Medio | Agente | No |
| Parte 2. Cargas por lotes | Configurar File Formats y stages internos | Medio | Alto | Persona | Sí |
| Parte 2. Cargas por lotes | Revisar `ventas_1.csv` antes de cargar e identificar problemas de formato | Bajo | Medio | Ambos | No |
| Parte 2. Cargas por lotes | Identificar y rechazar la cantidad inválida `dos` de la venta 7 | Bajo | Alto | Ambos | Sí |
| Parte 2. Cargas por lotes | Cargar las filas válidas de `ventas_1.csv` | Medio | Alto | Persona | Sí |
| Parte 2. Cargas por lotes | Diseñar la carga de `ventas_2.csv`, la incorporación de la venta 7 corregida y la deduplicación de la venta 8 | Medio | Alto | Ambos | Sí |
| Parte 2. Cargas por lotes | Cargar `ventas_2.csv`, corregir la venta 7 y evitar duplicar la venta 8 | Medio | Alto | Persona | Sí |
| Parte 2. Cargas por lotes | Normalizar la fecha de la venta 11 a `2026-11-05` | Bajo | Medio | Ambos | Sí |
| Parte 2. Cargas por lotes | Diseñar cómo completar `precio_unit` en `ventas_3.csv` con el precio registrado para el producto | Medio | Medio | Ambos | Sí |
| Parte 2. Cargas por lotes | Cargar `ventas_3.csv` completando `precio_unit` | Medio | Alto | Persona | Sí |
| Parte 2. Cargas por lotes | Revisar la lógica de recarga y deduplicación por `id_venta` | Bajo | Medio | Agente | No |
| Parte 2. Cargas por lotes | Ejecutar la recarga y comprobar que no haya duplicados por `id_venta` | Medio | Alto | Persona | Sí |
| Parte 2. Cargas por lotes | Cargar `clientes.csv` en `RAW.CLIENTES` | Bajo | Alto | Persona | Sí |
| Parte 3. Pedidos JSON y carga continua | Diseñar `RAW.PEDIDOS` para conservar JSON en `VARIANT` y registrar archivo y fecha de carga | Medio | Medio | Ambos | Sí |
| Parte 3. Pedidos JSON y carga continua | Crear `RAW.PEDIDOS` con columna `VARIANT` | Medio | Alto | Persona | Sí |
| Parte 3. Pedidos JSON y carga continua | Configurar el stage interno de pedidos | Medio | Alto | Persona | Sí |
| Parte 3. Pedidos JSON y carga continua | Diseñar la transformación de pedidos con `FLATTEN` | Medio | Medio | Agente | No |
| Parte 3. Pedidos JSON y carga continua | Crear `STAGING.PEDIDOS_DETALLE` y transformar pedidos con `FLATTEN` | Alto | Alto | Ambos | Sí |
| Parte 3. Pedidos JSON y carga continua | Normalizar a número la cantidad del pedido 102 | Bajo | Medio | Ambos | Sí |
| Parte 3. Pedidos JSON y carga continua | Recuperar la ciudad del pedido 103 desde `RAW.CLIENTES` por `id_cliente` | Medio | Medio | Ambos | Sí |
| Parte 3. Pedidos JSON y carga continua | Registrar el pedido 104 sin productos en `STAGING.PEDIDOS_SIN_ITEMS` | Bajo | Medio | Ambos | Sí |
| Parte 3. Pedidos JSON y carga continua | Diseñar `PIPE_PEDIDOS` y su destino `RAW.PEDIDOS` | Medio | Alto | Ambos | Sí |
| Parte 3. Pedidos JSON y carga continua | Crear `PIPE_PEDIDOS` | Medio | Alto | Persona | Sí |
| Parte 3. Pedidos JSON y carga continua | Cargar `pedidos_2.json` | Bajo | Alto | Persona | Sí |
| Parte 3. Pedidos JSON y carga continua | Analizar el estado del pipe y el historial de cargas para detectar errores o duplicados | Medio | Medio | Ambos | Sí |
| Parte 4. Procesamiento incremental | Diseñar el stream sobre `RAW.PEDIDOS` | Medio | Medio | Ambos | Sí |
| Parte 4. Procesamiento incremental | Crear el stream sobre `RAW.PEDIDOS` | Bajo | Alto | Persona | Sí |
| Parte 4. Procesamiento incremental | Diseñar `TASK_PEDIDOS_DETALLE` con `WH_CARGA`, frecuencia de cinco minutos y condición `SYSTEM$STREAM_HAS_DATA` | Medio | Alto | Ambos | Sí |
| Parte 4. Procesamiento incremental | Crear y configurar `TASK_PEDIDOS_DETALLE` | Medio | Alto | Persona | Sí |
| Parte 4. Procesamiento incremental | Diseñar el procedimiento almacenado para procesar cambios del stream | Alto | Alto | Ambos | Sí |
| Parte 4. Procesamiento incremental | Crear el procedimiento almacenado y preparar cambios en una tabla temporal | Alto | Alto | Persona | Sí |
| Parte 4. Procesamiento incremental | Revisar que una nueva versión de `pedido_id` reemplace el detalle anterior | Medio | Alto | Ambos | Sí |
| Parte 4. Procesamiento incremental | Implementar la sustitución de detalle de un pedido cuando llega una versión nueva | Alto | Alto | Persona | Sí |
| Parte 4. Procesamiento incremental | Diseñar `ANALYTICS.RESUMEN_DIARIO` y sus agregaciones | Medio | Alto | Ambos | Sí |
| Parte 4. Procesamiento incremental | Crear la tabla dinámica `ANALYTICS.RESUMEN_DIARIO` | Medio | Alto | Persona | Sí |
| Parte 4. Procesamiento incremental | Procesar `pedidos_3.json` | Medio | Alto | Persona | Sí |
| Parte 4. Procesamiento incremental | Validar la presencia del pedido 107 y la cantidad corregida del pedido 102, sin duplicados | Medio | Alto | Ambos | Sí |
| Parte 4. Procesamiento incremental | Comprobar que el resumen diario refleje los cambios de los pedidos 107 y 102 | Medio | Alto | Ambos | Sí |
| Parte 4. Procesamiento incremental | Suspender `TASK_PEDIDOS_DETALLE` y la tabla dinámica al finalizar las pruebas | Bajo | Alto | Persona | Sí |
| Parte 5. Rendimiento y costos | Diseñar la creación de `ANALYTICS.VENTAS_HISTORICO` con al menos cinco millones de filas | Alto | Alto | Ambos | Sí |
| Parte 5. Rendimiento y costos | Crear y poblar `ANALYTICS.VENTAS_HISTORICO` | Alto | Alto | Persona | Sí |
| Parte 5. Rendimiento y costos | Diseñar consultas de ingresos por tienda y mes | Medio | Medio | Agente | No |
| Parte 5. Rendimiento y costos | Ejecutar consultas de ingresos por tienda y mes | Medio | Alto | Persona | Sí |
| Parte 5. Rendimiento y costos | Analizar y comparar escenarios de caché de resultados, caché del warehouse y ejecución tras suspender/reanudar | Medio | Medio | Ambos | Sí |
| Parte 5. Rendimiento y costos | Ejecutar las pruebas comparativas de caché | Medio | Alto | Persona | Sí |
| Parte 5. Rendimiento y costos | Evaluar micro-particiones y pruning usando consultas y metadatos | Medio | Medio | Ambos | Sí |
| Parte 5. Rendimiento y costos | Proponer y evaluar la agrupación por fecha y el escaneo de micro-particiones | Alto | Alto | Ambos | Sí |
| Parte 5. Rendimiento y costos | Revisar Query Profile para identificar tiempo, datos escaneados, caché y operaciones costosas | Medio | Medio | Ambos | Sí |
| Parte 5. Rendimiento y costos | Comparar `WH_CONSULTA` en `XSMALL` y `SMALL` | Medio | Alto | Ambos | Sí |
| Parte 5. Rendimiento y costos | Revisar historial, identificar las tres consultas más lentas y proponer mejoras | Medio | Medio | Ambos | Sí |
| Parte 5. Rendimiento y costos | Restaurar `WH_CONSULTA` a `XSMALL` y suspender los warehouses al finalizar | Bajo | Alto | Persona | Sí |
| Parte 6. Seguridad | Diseñar los roles `R_INGENIERIA`, `R_ANALISIS` y `R_GERENCIA` y sus privilegios definitivos | Alto | Alto | Ambos | Sí |
| Parte 6. Seguridad | Crear los tres roles y asignarlos a `SYSADMIN` | Medio | Alto | Persona | Sí |
| Parte 6. Seguridad | Proponer privilegios por esquema y para objetos existentes y futuros según cada perfil | Alto | Alto | Ambos | Sí |
| Parte 6. Seguridad | Asignar privilegios sobre esquemas, objetos existentes y futuros | Alto | Alto | Persona | Sí |
| Parte 6. Seguridad | Crear `STAGING.CLIENTES` a partir de `RAW.CLIENTES` | Bajo | Alto | Persona | Sí |
| Parte 6. Seguridad | Diseñar pruebas de acciones permitidas y rechazadas para los tres roles | Medio | Alto | Ambos | Sí |
| Parte 6. Seguridad | Ejecutar las pruebas de permisos para los tres roles | Medio | Alto | Persona | Sí |
| Parte 6. Seguridad | Registrar los resultados en `ANALYTICS.RESULTADOS_PRUEBAS_ROLES` | Bajo | Alto | Persona | Sí |
| Parte 6. Seguridad | Diseñar `STAGING.MP_CORREO` según el enmascaramiento requerido para cada rol | Medio | Alto | Ambos | Sí |
| Parte 6. Seguridad | Crear y aplicar `STAGING.MP_CORREO` a la columna de correo de `STAGING.CLIENTES` | Medio | Alto | Persona | Sí |
| Parte 6. Seguridad | Diseñar `STAGING.RAP_CIUDAD` y revisar sus filtros por rol | Medio | Alto | Ambos | Sí |
| Parte 6. Seguridad | Crear y aplicar `STAGING.RAP_CIUDAD` a `STAGING.CLIENTES` y `STAGING.PEDIDOS_DETALLE` | Medio | Alto | Persona | Sí |
| Parte 6. Seguridad | Verificar el comportamiento de las políticas para cada rol | Medio | Alto | Ambos | Sí |
| Parte 6. Seguridad | Analizar la salida de `SHOW GRANTS TO ROLE` y documentar los recuentos | Bajo | Alto | Ambos | Sí |
| Parte 6. Seguridad | Ejecutar la auditoría `SHOW GRANTS TO ROLE` y registrar los resultados | Bajo | Alto | Persona | Sí |
| Parte 6. Seguridad | Verificar que la cuenta utiliza Enterprise Edition | Bajo | Alto | Persona | Sí |
| Parte 6. Seguridad | Revisar la necesidad y el alcance de los permisos temporales para la prueba de `R_GERENCIA` | Medio | Alto | Ambos | Sí |
| Parte 6. Seguridad | Otorgar temporalmente y luego revocar `USAGE` sobre `STAGING` y `SELECT` sobre `STAGING.CLIENTES` para la prueba de `R_GERENCIA` | Medio | Alto | Persona | Sí |

## Justificación por parte

### Parte 1. Entorno
La persona crea y configura recursos porque esos cambios afectan infraestructura y costos. El agente puede diseñar la estructura y recomendar parámetros; la revisión humana es obligatoria antes de aplicar cambios.

### Parte 2. Cargas por lotes
El agente puede revisar formatos, identificar anomalías y proponer deduplicación y normalización. La persona ejecuta cargas y cambios que afectan datos; debe revisar las decisiones de rechazo, corrección y deduplicación.

### Parte 3. Pedidos JSON y carga continua
El agente puede proponer la transformación, las reglas de normalización y el diseño del pipe. Crear objetos, cargar archivos y procesar datos corresponde a la persona, con revisión humana por el efecto sobre la plataforma y los datos.

### Parte 4. Procesamiento incremental
El agente puede diseñar y revisar la lógica de cambios y detectar riesgo de duplicados. La persona crea y configura stream, tarea, procedimiento y tabla dinámica, ejecuta la prueba y suspende los objetos; todas estas acciones requieren revisión humana.

### Parte 5. Rendimiento y costos
El agente puede analizar perfiles, comparar resultados y recomendar mejoras. La persona ejecuta consultas y cambia el tamaño o estado de warehouses. Las pruebas y ajustes tienen posibles efectos en costos, por lo que requieren revisión humana.

### Parte 6. Seguridad
El agente puede diseñar una matriz de permisos, revisar políticas y analizar grants. La persona administra roles, privilegios y políticas, ejecuta pruebas y concede o revoca permisos. Toda acción de seguridad requiere revisión humana explícita.

## Criterios generales de delegación

- **Agente:** análisis de requerimientos, explicación técnica, diseño de propuestas SQL sin ejecución, revisión de consultas y estructuras, diagnóstico, análisis de resultados y documentación.
- **Persona:** ejecución de SQL y toda creación o modificación directa en Snowflake; administración de roles, privilegios y políticas; aprobación de cambios sobre datos, infraestructura, costos o seguridad.
- **Ambos:** actividades en las que el agente prepara o analiza la propuesta y la persona la ejecuta, comprueba o valida.
- La columna **Revisión humana** marca `Sí` para acciones con cambios, cargas, validaciones de datos, acceso, infraestructura o posible impacto en costos o seguridad. El análisis y diseño sin ejecución pueden delegarse con `No` cuando no aprueban ni aplican cambios.
- Ningún agente puede ejecutar SQL, modificar Snowflake, conceder permisos ni afirmar que un cambio o una validación ocurrió sin evidencia verificable.
