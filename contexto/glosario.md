# Café Andino — Glosario técnico

## 1. Arquitectura de datos

### RAW

Capa donde se almacenan los datos recibidos desde las fuentes originales, procurando conservar su estructura y contenido de origen.

### STAGING

Capa intermedia donde se realizan procesos de limpieza, normalización, validación y preparación de los datos antes de su utilización analítica.

### ANALYTICS

Capa destinada a almacenar información transformada y organizada para consultas, indicadores y análisis del negocio.

### ETL

Proceso de extracción, transformación y carga (Extract, Transform, Load). Los datos se extraen de las fuentes, se transforman y posteriormente se cargan en el destino.

### ELT

Proceso de extracción, carga y transformación (Extract, Load, Transform). Los datos se cargan primero en el entorno de destino y posteriormente se transforman.

## 2. Fuentes y calidad de datos

### CSV

Formato de archivo de texto que organiza información en filas y columnas, utilizando separadores para distinguir los campos.

### JSON

Formato de intercambio de información que permite representar datos mediante objetos, arreglos y pares de clave-valor.

### Calidad de datos

Conjunto de características que permiten determinar si los datos son correctos, completos, consistentes, válidos y adecuados para su utilización.

### Duplicado

Registro que representa información ya existente y que puede generar inconsistencias si se procesa nuevamente sin controles.

### Dato inválido

Valor que no cumple las reglas de formato, tipo de dato o validación establecidas.

### Normalización de datos

Proceso mediante el cual se unifican formatos y representaciones para facilitar el procesamiento y la comparación de información.

### Trazabilidad

Capacidad de identificar el origen de los datos, los procesos que han atravesado y los cambios realizados durante su procesamiento.

### Procesamiento incremental

Estrategia que permite procesar únicamente los datos nuevos o modificados, evitando reprocesar innecesariamente toda la información.

## 3. Componentes de Snowflake

### Base de datos (Database)

Contenedor lógico que agrupa esquemas y permite organizar los objetos de una solución de datos.

### Esquema (Schema)

Estructura dentro de una base de datos que permite organizar tablas, vistas, procedimientos y otros objetos.

### Tabla (Table)

Objeto utilizado para almacenar información organizada en filas y columnas.

### Vista (View)

Objeto que presenta información obtenida mediante una consulta SQL, sin almacenar necesariamente una copia independiente de los resultados.

### VARIANT

Tipo de dato de Snowflake que permite almacenar y consultar información semiestructurada, como documentos JSON.

### Stage

Ubicación utilizada para almacenar o referenciar archivos que se cargarán o procesarán en Snowflake.

### File Format

Objeto que define cómo interpretar archivos de entrada, por ejemplo, archivos CSV o JSON.

### Snowpipe

Servicio de Snowflake que permite automatizar la carga continua de archivos a medida que llegan a una ubicación de almacenamiento compatible.

### Stream

Objeto que permite identificar cambios realizados en una tabla, facilitando el procesamiento de información nueva o modificada.

### Task

Objeto que permite programar y ejecutar instrucciones SQL o procedimientos dentro de Snowflake.

### Stored Procedure

Procedimiento almacenado que contiene instrucciones ejecutables para realizar operaciones o procesos definidos.

### Dynamic Table

Tabla cuyo contenido se mantiene actualizado automáticamente a partir de una consulta SQL y de los cambios en sus fuentes, según el objetivo de actualización configurado.

## 4. Rendimiento y procesamiento

### Warehouse

Recurso de cómputo virtual de Snowflake utilizado para ejecutar consultas, cargas y otros procesos.

### Warehouse X-Small

Tamaño pequeño de warehouse que representa una configuración de capacidad de cómputo. Su elección depende de las necesidades de procesamiento.

### Auto-Suspend

Configuración que suspende automáticamente un warehouse después de un período de inactividad.

### Auto-Resume

Configuración que permite reactivar automáticamente un warehouse cuando se necesita ejecutar una operación.

### Micro-particiones

Unidades de almacenamiento internas de Snowflake que organizan los datos de las tablas y mantienen metadatos que ayudan a optimizar las consultas.

### Metadata

Información descriptiva sobre los datos. En Snowflake incluye información que permite conocer características de las micro-particiones y apoyar la optimización de consultas.

### Pruning

Proceso mediante el cual Snowflake evita leer micro-particiones que no contienen información relevante para una consulta.

### Cache

Mecanismo que permite reutilizar información previamente calculada o almacenada para mejorar el rendimiento.

### Result Cache

Almacena resultados de consultas que pueden reutilizarse cuando se cumplen las condiciones necesarias.

### Warehouse Cache

Conserva datos utilizados recientemente por el warehouse para acelerar consultas posteriores.

### Metadata Cache

Información de metadatos que Snowflake puede utilizar para responder determinadas consultas sin necesidad de leer todos los datos almacenados.

### Query Profile

Herramienta de Snowflake que permite analizar cómo se ejecutó una consulta, sus operaciones y los recursos utilizados.

### Query History

Historial que permite consultar información sobre las consultas ejecutadas, sus tiempos y estados.

## 5. Seguridad y control de acceso

### Role

Rol utilizado para agrupar privilegios y controlar las operaciones que puede realizar un usuario o una sesión.

### Privilege

Permiso específico que autoriza realizar una operación sobre un objeto de Snowflake.

### GRANT

Instrucción SQL utilizada para conceder privilegios o asignaciones de roles.

### REVOKE

Instrucción SQL utilizada para retirar privilegios o asignaciones de roles.

### RBAC (Role-Based Access Control)

Modelo de control de acceso basado en roles, en el que los permisos se asignan a roles y estos se conceden a los usuarios.

### Least Privilege

Principio de mínimo privilegio que establece que cada usuario o rol debe tener únicamente los permisos necesarios para realizar sus funciones.

### Masking Policy

Política que permite controlar cómo se muestran determinados datos sensibles según el contexto de acceso.

### Row Access Policy

Política que permite controlar qué filas de una tabla puede consultar un usuario según las condiciones definidas.

### Enterprise Edition

Edición de Snowflake que incluye capacidades adicionales de seguridad y gobierno de datos, entre ellas funcionalidades avanzadas de políticas.

## 6. Conceptos del equipo de agentes

### Agente de IA

Sistema basado en inteligencia artificial que recibe instrucciones, interpreta solicitudes y realiza tareas dentro de un alcance definido.

### Agente especialista

Agente diseñado para atender una responsabilidad específica, como calidad, seguridad, SQL o rendimiento.

### Agente coordinador

Agente responsable de recibir solicitudes generales, identificar los especialistas necesarios, delegar tareas y consolidar las respuestas.

### Delegación

Proceso mediante el cual un agente asigna una tarea a otro agente especializado.

### Autonomía

Nivel de independencia que tiene un agente para realizar determinadas acciones sin intervención humana.

### Aprobación humana

Autorización que debe proporcionar una persona antes de realizar una acción que requiere supervisión.

### Bitácora

Registro de las interacciones con los agentes, sus recomendaciones, las decisiones humanas y la verificación de los resultados.

### Evidencia

Información comprobable que permite demostrar que una acción, resultado o configuración realmente existe o se ejecutó.

### Alucinación

Respuesta generada por un modelo de IA que presenta información incorrecta, inventada o no respaldada por las fuentes disponibles.

## 7. Convenciones del proyecto

- Los nombres RAW, STAGING y ANALYTICS representan las tres capas principales de organización de los datos.
- Los agentes deben utilizar los nombres reales de los objetos definidos en los scripts y la documentación.
- Una recomendación de un agente no representa por sí sola una modificación ejecutada en Snowflake.
- Las operaciones que afectan datos, permisos, políticas o recursos requieren los controles de aprobación establecidos en el proyecto.
- Las configuraciones y resultados deben diferenciarse entre información documentada, información verificada y aspectos pendientes de comprobación.
