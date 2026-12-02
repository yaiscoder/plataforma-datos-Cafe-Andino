# Prueba del agente coordinador

## Objetivo

Verificar que el agente coordinador pueda recibir una solicitud general, identificar los problemas, seleccionar especialistas, delegar tareas, recibir sus respuestas y consolidar los resultados.

## Solicitud utilizada

"Una consulta del gerente va lenta y además un analista de Medellín está viendo clientes de Bogotá".

## Agentes participantes

### 1. Agente de Rendimiento

- **Motivo de selección:** investigar la lentitud de la consulta del gerente.
- **Información proporcionada:** instrucciones generales, contexto del negocio, glosario, decisiones históricas y scripts relacionados con rendimiento, procesamiento y configuración del warehouse.
- **Tareas delegadas:** analizar el warehouse WH_CONSULTA, cachés, micro-particiones, pruning, clustering y posibles causas de lentitud.
- **Resultado:** identificó posibles causas y señaló que faltaban el SQL exacto, Query Profile y registros de QUERY_HISTORY.

### 2. Agente de Seguridad

- **Motivo de selección:** investigar el acceso a clientes de Bogotá por parte de un analista de Medellín.
- **Información proporcionada:** instrucciones generales, contexto del negocio, glosario, decisiones históricas y script 05_SEGURIDAD.sql.
- **Tareas delegadas:** revisar roles, privilegios, políticas de acceso por filas, políticas de enmascaramiento y roles secundarios.
- **Resultado:** identificó que la política RAP_CIUDAD tenía una condición fija para R_ANALISIS que permitía visualizar registros de Bogotá, sin distinguir la ciudad del analista.

## Especialistas no seleccionados inicialmente

- **Agente SQL:** su intervención se dejó para una segunda fase, cuando se disponga del SQL exacto de la consulta lenta o se necesite revisar una nueva lógica de política.
- **Agente de Calidad:** se consideró innecesario inicialmente porque los síntomas apuntaban a rendimiento y seguridad. Podría intervenir si se detectan anomalías en los datos de ciudad.

## Delegación y consolidación

El coordinador definió e invocó dos subagentes en paralelo: agente_rendimiento y agente_seguridad.

Posteriormente recibió sus análisis y presentó un diagnóstico conjunto, relacionando el posible uso compartido del warehouse con la lentitud y diferenciando los problemas de rendimiento de los problemas de acceso.

## Restricciones respetadas

- No se ejecutaron instrucciones SQL.
- No se modificaron datos.
- No se concedieron ni revocaron privilegios.
- No se modificaron políticas de seguridad.
- No se realizaron cambios de infraestructura.
- Los hallazgos se presentaron como preliminares cuando no existía evidencia actual de Snowflake.

## Evaluación

**Resultado: satisfactorio.**

El coordinador cumplió con la selección de especialistas, distribución de información, delegación real, recepción de respuestas y consolidación de resultados.

Se comprobó la coordinación de los agentes a nivel de análisis del repositorio. No se verificaron los diagnósticos mediante consultas en Snowflake, por lo que las posibles causas y medidas correctivas quedan pendientes de validación humana.

## Conclusión

La prueba demuestra que el agente coordinador puede distribuir una solicitud que involucra diferentes áreas entre los especialistas correspondientes, recibir sus resultados y elaborar una respuesta conjunta sin exceder las restricciones establecidas.
