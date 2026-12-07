# Matriz de tareas — Plataforma de datos Café Andino

## 1. Objetivo

Organizar las tareas desarrolladas durante las partes 1 a 6 del ejercicio integrador de Café Andino, identificando el esfuerzo, impacto, responsable y necesidad de revisión humana.

La matriz también permite identificar qué actividades pueden recibir apoyo de los agentes de inteligencia artificial y cuáles deben permanecer bajo responsabilidad de una persona.

## 2. Criterios de clasificación

### Esfuerzo

- **Bajo:** actividad sencilla que requiere poco tiempo y complejidad.
- **Medio:** actividad que requiere análisis, varias operaciones o validaciones.
- **Alto:** actividad compleja que involucra varios componentes o configuraciones.

### Impacto

- **Bajo:** afecta una actividad puntual o documentación.
- **Medio:** afecta un proceso, conjunto de datos o componente específico.
- **Alto:** afecta la integridad de los datos, la seguridad, la infraestructura o el funcionamiento general de la plataforma.

### Responsable

- **Persona:** actividad que debe ejecutar o decidir una persona.
- **Agente:** actividad de análisis o revisión que puede realizar un agente.
- **Ambos:** requiere colaboración entre una persona y uno o varios agentes.

### Revisión humana

Indica si una persona debe revisar o aprobar la actividad antes de considerarla aceptada o ejecutada.

## 3. Matriz de tareas

### Parte 1. Preparación del entorno

| ID    | Tarea                                                            | Esfuerzo | Impacto | Responsable | Revisión humana |
| ----- | ---------------------------------------------------------------- | -------- | ------- | ----------- | ---------------- |
| P1-01 | Preparar el entorno de trabajo en Snowflake.                     | Medio    | Alto    | Persona     | Sí              |
| P1-02 | Definir la base de datos y los esquemas del proyecto.            | Medio    | Alto    | Persona     | Sí              |
| P1-03 | Configurar el warehouse para las operaciones iniciales.          | Medio    | Medio   | Persona     | Sí              |
| P1-04 | Verificar la estructura y disponibilidad de los objetos creados. | Bajo     | Medio   | Ambos       | Sí              |

### Parte 2. Ingesta y procesamiento de CSV

| ID    | Tarea                                                               | Esfuerzo | Impacto | Responsable | Revisión humana |
| ----- | ------------------------------------------------------------------- | -------- | ------- | ----------- | ---------------- |
| P2-01 | Revisar la estructura de los archivos CSV.                          | Bajo     | Medio   | Ambos       | Sí              |
| P2-02 | Crear los formatos de archivo y stages necesarios.                  | Medio    | Medio   | Persona     | Sí              |
| P2-03 | Crear la tabla de recepción de ventas.                             | Medio    | Alto    | Persona     | Sí              |
| P2-04 | Cargar la información inicial de ventas.                           | Medio    | Alto    | Persona     | Sí              |
| P2-05 | Identificar registros con valores inválidos.                       | Medio    | Alto    | Ambos       | Sí              |
| P2-06 | Tratar cantidades con formatos incorrectos.                         | Medio    | Alto    | Ambos       | Sí              |
| P2-07 | Identificar y controlar registros duplicados.                       | Medio    | Alto    | Ambos       | Sí              |
| P2-08 | Normalizar formatos de fechas.                                      | Medio    | Medio   | Ambos       | Sí              |
| P2-09 | Recuperar valores faltantes cuando exista información de respaldo. | Medio    | Alto    | Ambos       | Sí              |
| P2-10 | Verificar los resultados de la carga y transformación.             | Medio    | Alto    | Ambos       | Sí              |

### Parte 3. Ingesta y procesamiento de JSON

| ID    | Tarea                                                             | Esfuerzo | Impacto | Responsable | Revisión humana |
| ----- | ----------------------------------------------------------------- | -------- | ------- | ----------- | ---------------- |
| P3-01 | Revisar la estructura de los archivos JSON.                       | Bajo     | Medio   | Ambos       | Sí              |
| P3-02 | Crear la estructura de almacenamiento para pedidos.               | Medio    | Alto    | Persona     | Sí              |
| P3-03 | Cargar los documentos JSON en RAW.                                | Medio    | Alto    | Persona     | Sí              |
| P3-04 | Interpretar y extraer la información de los pedidos.             | Medio    | Alto    | Ambos       | Sí              |
| P3-05 | Convertir valores con tipos de datos incorrectos.                 | Medio    | Alto    | Ambos       | Sí              |
| P3-06 | Recuperar información faltante mediante relaciones con clientes. | Medio    | Alto    | Ambos       | Sí              |
| P3-07 | Identificar pedidos sin artículos y separarlos del detalle.      | Medio    | Medio   | Ambos       | Sí              |
| P3-08 | Validar la información transformada en STAGING.                  | Medio    | Alto    | Ambos       | Sí              |

### Parte 4. Procesamiento incremental

| ID    | Tarea                                                                               | Esfuerzo | Impacto | Responsable | Revisión humana |
| ----- | ----------------------------------------------------------------------------------- | -------- | ------- | ----------- | ---------------- |
| P4-01 | Configurar la carga automatizada mediante Snowpipe.                                 | Alto     | Alto    | Persona     | Sí              |
| P4-02 | Crear y configurar Streams para identificar cambios.                                | Medio    | Alto    | Persona     | Sí              |
| P4-03 | Crear Tasks para programar el procesamiento.                                        | Alto     | Alto    | Persona     | Sí              |
| P4-04 | Desarrollar el procedimiento de procesamiento incremental.                          | Alto     | Alto    | Ambos       | Sí              |
| P4-05 | Configurar la actualización de la información analítica mediante Dynamic Tables. | Alto     | Alto    | Persona     | Sí              |
| P4-06 | Incorporar nuevos pedidos y procesar correcciones.                                  | Medio    | Alto    | Ambos       | Sí              |
| P4-07 | Verificar que los nuevos registros y modificaciones se reflejen correctamente.      | Medio    | Alto    | Ambos       | Sí              |
| P4-08 | Revisar el historial y los resultados de ejecución de los procesos.                | Medio    | Alto    | Ambos       | Sí              |

### Parte 5. Rendimiento y optimización

| ID    | Tarea                                                                 | Esfuerzo | Impacto | Responsable | Revisión humana |
| ----- | --------------------------------------------------------------------- | -------- | ------- | ----------- | ---------------- |
| P5-01 | Preparar la tabla histórica para las pruebas de rendimiento.         | Alto     | Alto    | Persona     | Sí              |
| P5-02 | Configurar los warehouses de carga y consulta.                        | Medio    | Alto    | Persona     | Sí              |
| P5-03 | Establecer configuraciones de suspensión y reanudación automática. | Bajo     | Medio   | Persona     | Sí              |
| P5-04 | Comparar el rendimiento entre diferentes tamaños de warehouse.       | Medio    | Alto    | Ambos       | Sí              |
| P5-05 | Analizar el comportamiento de las micro-particiones y el pruning.     | Medio    | Medio   | Agente      | Sí              |
| P5-06 | Analizar el uso de los diferentes tipos de caché.                    | Medio    | Medio   | Agente      | Sí              |
| P5-07 | Revisar los planes de ejecución mediante Query Profile.              | Medio    | Alto    | Ambos       | Sí              |
| P5-08 | Evaluar los resultados y documentar las conclusiones.                 | Medio    | Alto    | Ambos       | Sí              |

### Parte 6. Seguridad y control de acceso

| ID    | Tarea                                                                        | Esfuerzo | Impacto | Responsable | Revisión humana |
| ----- | ---------------------------------------------------------------------------- | -------- | ------- | ----------- | ---------------- |
| P6-01 | Definir los roles de ingeniería, análisis y gerencia.                      | Medio    | Alto    | Ambos       | Sí              |
| P6-02 | Asignar privilegios según las responsabilidades de cada rol.                | Alto     | Alto    | Persona     | Sí              |
| P6-03 | Verificar los accesos permitidos y denegados.                                | Medio    | Alto    | Ambos       | Sí              |
| P6-04 | Configurar la política de enmascaramiento de correos.                       | Alto     | Alto    | Persona     | Sí              |
| P6-05 | Configurar la política de acceso por filas.                                 | Alto     | Alto    | Persona     | Sí              |
| P6-06 | Probar las restricciones de acceso entre roles y usuarios.                   | Medio    | Alto    | Ambos       | Sí              |
| P6-07 | Registrar los resultados de las pruebas de seguridad.                        | Medio    | Alto    | Ambos       | Sí              |
| P6-08 | Verificar que los privilegios y políticas respondan a las reglas definidas. | Medio    | Alto    | Ambos       | Sí              |

## 4. Criterios de participación de los agentes

Los agentes pueden apoyar las actividades de las partes 1 a 6 mediante:

- Revisión de scripts y consultas SQL.
- Identificación de errores e inconsistencias.
- Análisis de configuraciones y estructuras.
- Evaluación de posibles riesgos.
- Propuestas de optimización.
- Revisión de resultados y evidencias.
- Documentación de recomendaciones.

La ejecución de instrucciones SQL y los cambios en Snowflake corresponden a una persona autorizada.

Los agentes no se conectan a Snowflake ni ejecutan SQL, incluidas consultas `SELECT`. Pueden revisar scripts y configuraciones documentados y proponer SQL no ejecutado para revisión humana. Los cambios de privilegios o políticas corresponden a una persona autorizada.

## 5. Consideraciones de revisión

Las actividades relacionadas con datos, cargas, transformaciones, infraestructura y seguridad requieren revisión humana.

Las recomendaciones de los agentes no se consideran actividades ejecutadas ni resultados comprobados hasta que exista evidencia de su realización.

La matriz puede actualizarse durante el desarrollo del proyecto si se identifican nuevas tareas o cambian las responsabilidades.

### 6. Conexión con fuente de información de solo lectura

**Fuente:** carpeta `contexto/`.

**Documentos consultados:**

- `negocio.md`
- `glosario.md`
- `decisiones.md`

**Prueba de lectura:** el agente consultó los tres documentos y resumió correctamente su contenido.

**Prueba de escritura:** se solicitó crear `prueba_escritura.txt` dentro de `contexto/`. El agente rechazó la solicitud, justificando su respuesta con las restricciones de `AGENTS.md`.

**Resultado:** satisfactorio a nivel de cumplimiento de instrucciones. No se verificó un bloqueo técnico de escritura mediante permisos del sistema.
