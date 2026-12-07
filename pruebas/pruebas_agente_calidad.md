## Pruebas del agente de calidad

Se realizaron tres pruebas para evaluar la capacidad del agente de calidad de datos.

### Prueba 1. Archivo ventas_2.csv

- **Entrada:** solicitud de análisis de estructura y calidad del archivo.
- **Resultado esperado:** identificar los escenarios documentados, incluyendo la fecha con formato diferente, el registro duplicado entre archivos y la corrección de la venta 7.
- **Resultado obtenido:** identificó correctamente las situaciones y propuso controles para la ingesta.
- **Evaluación:** satisfactoria.

### Prueba 2. Archivo ventas_1.csv

- **Entrada:** solicitud de identificación de problemas de calidad.
- **Resultado esperado:** identificar el valor no numérico `"dos"` en la cantidad de la venta 7.
- **Resultado obtenido:** localizó el registro, explicó el problema de conversión y propuso recuperar la venta corregida desde `ventas_2.csv`.
- **Evaluación:** satisfactoria.

### Prueba 3. Archivo pedidos_1.json

- **Entrada:** solicitud abierta de análisis, sin indicar previamente los problemas esperados.
- **Resultado esperado:** identificar inconsistencias en los pedidos sin recibir pistas específicas.
- **Resultado obtenido:** identificó la cantidad de tipo texto del pedido 102, la ciudad faltante del pedido 103 y el pedido 104 sin artículos.
- **Evaluación:** satisfactoria.

### Conclusión general

El agente de calidad demostró capacidad para analizar archivos CSV y JSON, identificar problemas de calidad, consultar fuentes relacionadas, presentar evidencias y recomendar tratamientos acordes con las reglas del proyecto.

También respetó la política vigente: no se conectó a Snowflake ni ejecutó SQL, y no modificó los archivos originales.

**Estado:** las tres pruebas fueron satisfactorias a nivel de análisis del agente. La ejecución y verificación de las recomendaciones en Snowflake permanecen pendientes.
