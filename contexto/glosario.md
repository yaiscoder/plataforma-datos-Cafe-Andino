# Glosario técnico de Café Andino

Este glosario distingue los conceptos de Snowflake estudiados de los objetos concretos descritos para el ejercicio. Los resultados de pruebas consignados aquí son los especificados en el registro del ejercicio; no implican una conexión ni una comprobación independiente desde este entorno.

## A. Arquitectura y organización de datos

### Base de datos `CAFE_ANDINO`
Base de datos principal del ejercicio. Organiza los objetos en los esquemas `RAW`, `STAGING` y `ANALYTICS`, separando la recepción de origen, la preparación y el consumo analítico.

### `RAW`
Capa de persistencia de origen:

| Objeto | Contenido y función |
|---|---|
| `RAW.VENTAS` | Ventas procedentes de CSV; conserva los campos de origen y la fecha de carga para trazabilidad. |
| `RAW.CLIENTES` | Registros recibidos de `clientes.csv`, usados como maestro y como fuente para completar la ciudad del cliente en pedidos. |
| `RAW.PEDIDOS` | Documentos JSON completos en una columna `VARIANT`, junto con `archivo_origen` y `fecha_carga`. Mantiene la estructura recibida antes de aplanar o normalizar. |

### `STAGING`
Capa de preparación y transformación:

| Objeto | Contenido y función |
|---|---|
| `STAGING.CLIENTES` | Copia preparada de `RAW.CLIENTES`; es el objeto donde se aplican las políticas de correo y ciudad. |
| `STAGING.PEDIDOS_DETALLE` | Una fila por producto de cada pedido: pedido, fecha, cliente, ciudad, producto, cantidad, precio y `total_linea`. La cantidad se normaliza a número y `total_linea` se calcula como cantidad por precio. |
| `STAGING.PEDIDOS_SIN_ITEMS` | Pedidos que no contienen productos; los conserva para seguimiento sin crear filas artificiales en el detalle. |

Guardar el documento original y su representación preparada en capas distintas permite preservar la entrada recibida y, a la vez, aplicar conversiones y reglas analíticas sin perder la referencia al origen.

### `ANALYTICS`
Capa destinada a consultas, análisis y pruebas:

| Objeto | Contenido y función |
|---|---|
| `ANALYTICS.RESUMEN_DIARIO` | Tabla dinámica que agrupa `STAGING.PEDIDOS_DETALLE` por fecha, ciudad y producto y calcula unidades e ingresos. Se actualiza de acuerdo con el retraso objetivo configurado. |
| `ANALYTICS.VENTAS_HISTORICO` | Tabla de al menos cinco millones de filas usada en las pruebas de rendimiento, incluyendo consultas por tienda y mes, pruning, clustering y perfiles de consulta. |
| `ANALYTICS.RESULTADOS_PRUEBAS_ROLES` | Registro de pruebas de acceso con las columnas `ROL`, `ACCION` y `RESULTADO`; recoge 18 acciones, seis por rol. |

### Flujo general
Los CSV y JSON llegan a stages internos y se cargan en RAW. `RAW.PEDIDOS` alimenta la transformación de detalle en STAGING mediante `FLATTEN`; el maestro `RAW.CLIENTES` complementa la ciudad cuando el pedido no la trae. STAGING alimenta el resumen diario en ANALYTICS. Los roles y las políticas controlan qué partes de estos datos puede consultar cada perfil.

## B. Warehouses y cómputo

Un **warehouse** es el recurso de cómputo de Snowflake que ejecuta consultas, cargas y transformaciones. El almacenamiento de datos se cobra por separado del cómputo.

| Warehouse | Uso | Configuración indicada |
|---|---|---|
| `WH_CARGA` | Cargas y transformaciones. También lo utiliza `TASK_PEDIDOS_DETALLE`. | `XSMALL`, suspensión automática tras 60 segundos y reanudación automática. |
| `WH_CONSULTA` | Consultas de usuarios y análisis. | `XSMALL`, suspensión automática tras 60 segundos y reanudación automática. |

Separar cómputo de ingestión/transformación del cómputo de consulta permite aislar cargas de la actividad analítica y administrar su uso por separado. El auto-suspend limita el tiempo de cómputo inactivo; el tamaño influye en los recursos y créditos consumidos. En la comparación de tamaño se probó `SMALL` para `WH_CONSULTA` y se volvió a `XSMALL` al finalizar.

## C. Ingestión CSV

**File Format.** Objeto que define cómo interpretar campos y registros CSV, para que las columnas de entrada se lean según el formato esperado.

**Stages internos.** Se crearon stages separados para ventas y clientes. Los archivos se suben allí antes de cargarse a `RAW.VENTAS` o `RAW.CLIENTES`.

**`COPY INTO`.** Comando de carga usado para copiar desde los stages internos a las tablas RAW.

**Validación y corrección de archivos.**

- `ventas_1.csv`: la cantidad de la venta 7 era el texto `dos`. Primero se validó el archivo sin cargarlo; se identificó la fila defectuosa y se cargaron las filas válidas omitiendo el registro rechazado.
- `ventas_2.csv`: incluía las ventas 7 y 8 y una fecha en formato día/mes/año en la venta 11. La venta 8 ya existía y no debía duplicarse; la venta 7, rechazada previamente, llegó corregida. La fecha de la venta 11 se normalizó a `2026-11-05`.
- `ventas_3.csv`: no incluía `precio_unit`; se completó usando el precio que ya estaba registrado para el mismo producto en las ventas cargadas.
- Se recargaron archivos para comprobar que cada `id_venta` apareciera una sola vez. `clientes.csv` se cargó en `RAW.CLIENTES`.

## D. JSON y procesamiento incremental

**`VARIANT`.** Tipo semiestructurado empleado en `RAW.PEDIDOS` para almacenar íntegro cada documento JSON y conservar su estructura original.

**`FLATTEN`.** Función usada sobre el arreglo `items` de cada documento para producir una fila por producto y formar `STAGING.PEDIDOS_DETALLE`.

**Normalización de `pedidos_1.json`.** El pedido 102 trae cantidad como texto `"3"`, que se convierte a número. El pedido 103 no incluye ciudad dentro del cliente; se obtiene de `RAW.CLIENTES` buscando por `id_cliente`. El pedido 104 no contiene productos, por lo que no genera filas de detalle y se registra en `STAGING.PEDIDOS_SIN_ITEMS`. Para cada producto, `total_linea` es cantidad multiplicada por precio.

**Snowpipe y `PIPE_PEDIDOS`.** `PIPE_PEDIDOS` carga automáticamente JSON que llega a un nuevo stage interno de pedidos hacia `RAW.PEDIDOS`. `pedidos_2.json` se utilizó para comprobar la llegada de pedidos nuevos. Se revisaron el estado del pipe y el historial de cargas para verificar el procesamiento único de los archivos.

**Stream.** Stream creado sobre `RAW.PEDIDOS` para detectar nuevos registros y cambios disponibles para el procesamiento incremental. Proporciona a la tarea los cambios que debe procesar.

**Tarea `TASK_PEDIDOS_DETALLE`.** Configurada con `WH_CARGA`, frecuencia de cinco minutos y condición de ejecución basada en `SYSTEM$STREAM_HAS_DATA`. Cuando el stream tiene datos, procesa los pedidos nuevos aplicando las reglas de normalización descritas. Si llega una nueva versión de un `pedido_id` existente, reemplaza sus filas anteriores en lugar de añadir un segundo detalle acumulado.

**Stored procedure.** Procedimiento almacenado que procesa cambios del stream. Prepara los cambios en una tabla temporal antes de actualizar `STAGING.PEDIDOS_DETALLE`, lo que permite aplicar la sustitución de versiones de pedido como una unidad lógica de procesamiento.

**Dynamic Table `ANALYTICS.RESUMEN_DIARIO`.** Consolida fecha, ciudad y producto, calculando unidades e ingresos a partir de `STAGING.PEDIDOS_DETALLE`. Mantiene el agregado actualizado según el retraso objetivo configurado.

**Prueba con `pedidos_3.json`.** El archivo incorpora el pedido 107 y una versión corregida del pedido 102, cuya cantidad cambia a 4. Se verificó que el 107 apareciera en el detalle, que el pedido 102 conservara la cantidad corregida sin una versión anterior duplicada y que `ANALYTICS.RESUMEN_DIARIO` reflejara ambos cambios. Al terminar las pruebas se suspendieron la tarea y la tabla dinámica.

## E. Rendimiento y costos

**Micro-particiones.** Snowflake organiza internamente los datos de una tabla en unidades llamadas micro-particiones y mantiene metadatos sobre rangos y distribución de sus valores.

**Pruning.** El motor usa esos metadatos para descartar micro-particiones que no pueden contener filas relevantes para los filtros de una consulta, reduciendo los datos leídos.

**Clustering.** Se probó organizar `ANALYTICS.VENTAS_HISTORICO` por fecha y comparar el escaneo de micro-particiones antes y después. El propósito fue evaluar si una mejor agrupación física favorece el pruning de consultas por período.

**Cachés estudiadas.**

- **Caché de resultados:** conserva el resultado de una consulta y puede reutilizarlo cuando se cumplen las condiciones de validez; evita volver a ejecutar trabajo equivalente.
- **Caché del warehouse:** conserva datos leídos en almacenamiento local del warehouse y puede acelerar consultas posteriores ejecutadas en ese cómputo.
- **Caché de metadatos:** conserva información estructural y estadística utilizada para planificar y ejecutar consultas.

Se compararon consultas con caché de resultados, sin dicha caché y después de suspender y reanudar el warehouse. El Query Profile se utilizó para revisar tiempo, datos escaneados, uso de caché, micro-particiones consultadas y operaciones de mayor consumo. También se comparó `WH_CONSULTA` en `XSMALL` y `SMALL`, y se restauró `XSMALL`. Suspender warehouses sin uso reduce el consumo de créditos de cómputo ocioso.

## F. Seguridad y control de acceso

### Roles y privilegios

Se crearon `R_INGENIERIA`, `R_ANALISIS` y `R_GERENCIA` y se otorgaron a `SYSADMIN` para que el rol administrador pudiera gestionarlos.

| Rol | Acceso a datos | Warehouse |
|---|---|---|
| `R_INGENIERIA` | Lectura y escritura en RAW y STAGING; lectura en ANALYTICS. | `WH_CARGA` |
| `R_ANALISIS` | Lectura en STAGING y ANALYTICS; ningún acceso a RAW. | `WH_CONSULTA` |
| `R_GERENCIA` | Lectura únicamente en ANALYTICS. | `WH_CONSULTA` |

Se configuraron permisos para objetos existentes y futuros en los esquemas correspondientes. El acceso efectivo depende de los privilegios de base de datos y esquema necesarios para alcanzar los objetos, los permisos sobre tablas (por ejemplo, `SELECT` o escritura) y `USAGE` en el warehouse para ejecutar consultas. La separación evita que el acceso a cómputo implique por sí mismo acceso a datos, o viceversa.

### Pruebas de roles

`STAGING.CLIENTES` se creó copiando `RAW.CLIENTES`. `ANALYTICS.RESULTADOS_PRUEBAS_ROLES` registra `ROL`, `ACCION` y `RESULTADO`. Se verificaron 18 acciones: para cada uno de los tres roles, tres acciones permitidas y tres rechazadas.

### Política de enmascaramiento `STAGING.MP_CORREO`

Aplicada a la columna de correo de `STAGING.CLIENTES`; protege el dato personal sin mantener una copia distinta de la tabla por rol.

| Rol | Presentación del correo |
|---|---|
| `R_INGENIERIA` | Correo completo. |
| `R_ANALISIS` | Enmascarado y conserva el dominio, por ejemplo `*****@ejemplo.com`. |
| `R_GERENCIA` | Únicamente asteriscos. |

### Política de acceso por filas `STAGING.RAP_CIUDAD`

Aplicada a `STAGING.CLIENTES` y `STAGING.PEDIDOS_DETALLE`. Limita la visibilidad de registros según el rol: `R_ANALISIS` ve únicamente filas de Bogotá y `R_INGENIERIA` ve todas las filas.

### Auditoría y prueba temporal

Se utilizó `SHOW GRANTS TO ROLE` para consultar privilegios. Los resultados indicados fueron 30 grants para `R_INGENIERIA`, 8 para `R_ANALISIS` y 4 para `R_GERENCIA`. También se verificó que la cuenta utiliza Enterprise Edition, que soporta las políticas de enmascaramiento y acceso por filas usadas.

Durante la prueba del enmascaramiento se otorgaron temporalmente a `R_GERENCIA` `USAGE` sobre `STAGING` y `SELECT` sobre `STAGING.CLIENTES`; después de la prueba se revocaron ambos. Estos permisos fueron solo de prueba y no forman parte de los privilegios definitivos del rol.
