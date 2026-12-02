# Resultados de la prueba del agente coordinador

**Fecha:** 2026-12-01  
**Prueba:** punto 7 de la actividad Café Andino  
**Solicitud de prueba:** «Una consulta del gerente va lenta y además un analista de Medellín está viendo clientes de Bogotá».

## Método y alcance de la invocación

La coordinación ocurrió **de forma real mediante herramientas multiagente**. Se inició un agente coordinador (`/root/agente_coordinador`), que lanzó dos subagentes: `/root/agente_coordinador/agente_rendimiento` y `/root/agente_coordinador/agente_seguridad`. Se recibieron y esperaron ambas respuestas antes de consolidar.

El agente coordinador fue instruido para leer y seguir `agentes/agente_coordinador.md`, `.codex/agents/agente_coordinador.toml`, `AGENTS.md`, los documentos de contexto, las fichas y TOML de especialistas y `matriz_tareas.md` cuando correspondiera. Los especialistas recibieron instrucciones limitadas a su tema.

**Límite de evidencia:** el árbol de la sesión confirma que hubo subagentes y respuestas reales. La interfaz de delegación no expuso un selector que confirmara la carga del archivo TOML personalizado como perfil runtime. Por eso, esta prueba demuestra coordinación real bajo las instrucciones de la ficha y la configuración leídas, pero no la activación directa del TOML por el cargador de agentes personalizados.

No se ejecutó SQL, no se accedió a Snowflake, no se cambiaron políticas ni permisos y no se modificaron datos.

## 1. Problemas identificados

1. **Rendimiento:** el gerente informa que una consulta va lenta. No se suministraron la consulta SQL, el objeto consultado, Query Profile, identificador de ejecución ni métricas; no es posible establecer una causa todavía.
2. **Seguridad / acceso por filas:** se informa que un analista de Medellín está viendo clientes de Bogotá. El contexto documenta que `STAGING.RAP_CIUDAD` aplica a `STAGING.CLIENTES` y `STAGING.PEDIDOS_DETALLE`, y que `R_ANALISIS` ve únicamente filas de Bogotá. No está documentado que el filtro esperado se derive de la ciudad física del analista ni se confirmó el rol efectivo, objeto consultado o estado actual de Snowflake.

## 2. Agentes seleccionados y justificación

| Especialista | Motivo |
|---|---|
| `agente_rendimiento` | Analiza lentitud, consultas, warehouses, cachés, Query Profile y costos. Es el perfil indicado para diagnosticar la consulta del gerente, sujeto a recibir evidencia de ejecución. |
| `agente_seguridad` | Analiza roles, privilegios, políticas de acceso por filas y riesgos de exposición. Es el perfil indicado para comprobar si la visibilidad de filas corresponde al rol y a la política documentada. |

No se seleccionaron `agente_sql` ni `agente_calidad`: los dos síntomas corresponden directamente a rendimiento y control de acceso, y todavía no se entregó SQL para revisión ni un problema de calidad de datos.

## 3. Información entregada a cada agente

### A `agente_rendimiento`

- Que una consulta del gerente presenta lentitud.
- El contexto documentado: `R_GERENCIA` tiene lectura en `ANALYTICS` y utiliza `WH_CONSULTA`; este warehouse está documentado como `XSMALL`, con auto-suspend de 60 segundos y auto-resume.
- Que no se proporcionaron SQL, Query Profile ni mediciones y que no debía suponerse que fuese una de las consultas históricas del ejercicio.
- Pedido: enumerar evidencia necesaria, proponer comparación antes/después y describir consideraciones de costos sin ejecutar ni afirmar verificaciones.

### A `agente_seguridad`

- Que un analista ubicado en Medellín ve clientes de Bogotá.
- El contexto documentado: `R_ANALISIS` tiene lectura en `STAGING` y `ANALYTICS`, no accede a `RAW`; `STAGING.RAP_CIUDAD` se aplica a `STAGING.CLIENTES` y `STAGING.PEDIDOS_DETALLE`; la visibilidad documentada de `R_ANALISIS` es solo Bogotá.
- Que no se habían confirmado el rol efectivo del analista, el objeto consultado, la expectativa de negocio ni el estado actual de la política.
- Pedido: separar hechos de hipótesis, solicitar la evidencia mínima necesaria y no cambiar privilegios ni políticas.

## 4. Respuestas recibidas

### Respuesta real de `agente_rendimiento`

> ### Análisis de `agente_rendimiento`: consulta lenta del gerente
>
> **Hechos documentados:** `R_GERENCIA` tiene lectura en `ANALYTICS` y utiliza `WH_CONSULTA`. Este warehouse está documentado como XSMALL, con auto-suspend de 60 segundos y auto-resume.
>
> **Diagnóstico tentativo:** No hay datos suficientes para determinar por qué esta consulta va lenta. No se proporcionaron el SQL, el objeto consultado, un Query Profile ni mediciones del caso. El ejercicio previo sobre rendimiento no demuestra que esta consulta sea una de las consultas históricas. Posibles causas —aún sin verificar— incluyen escaneo amplio, joins o agregaciones costosas, espera en cola, caché fría o límites de capacidad del warehouse XSMALL.
>
> **Información necesaria:** SQL y tabla o vista consultada; identificador o momento de ejecución; tiempo total y tiempo en cola; Query Profile con bytes y particiones escaneadas frente al total, operaciones dominantes y uso de cachés; warehouse usado, tamaño, concurrencia y condiciones de caché. Se deben ocultar valores sensibles antes de compartir el SQL.
>
> **Comparación propuesta:** Con aprobación humana, comparar ejecuciones que produzcan el mismo resultado y usen condiciones equivalentes. Registrar duración, espera en cola, bytes y particiones escaneadas, uso de caché y créditos reportados. Separar las comparaciones con caché fría y caliente cuando sea pertinente. No se ejecutó ninguna consulta ni se verificó una mejora.
>
> **Costos y límites:** XSMALL puede consumir menos créditos por unidad de tiempo que un warehouse mayor, pero tardar más; aumentar el tamaño podría reducir la duración y a la vez elevar el costo. El auto-resume y el auto-suspend pueden afectar latencia y tiempo activo. Sin mediciones ni datos de consumo no es posible estimar créditos. Cualquier cambio de tamaño o configuración requiere revisión y aprobación humana.

### Respuesta real de `agente_seguridad`

> ### Análisis de seguridad
>
> El hecho reportado coincide con el comportamiento documentado de `R_ANALISIS` **si** la sesión está usando ese rol y la consulta accede a `STAGING.CLIENTES`: la documentación indica que `STAGING.RAP_CIUDAD` se aplica a esa tabla y que `R_ANALISIS` ve únicamente filas de Bogotá.
>
> Esto no confirma que la configuración actual sea igual a la documentada ni demuestra por sí solo un incidente. No está documentado que el acceso deba limitarse a la ciudad donde trabaja físicamente cada analista. Tampoco se ha confirmado qué rol usa la persona, qué objeto consultó ni cuál es la regla de negocio esperada.
>
> ### Información que falta
>
> Para distinguir comportamiento esperado de un incidente, una persona autorizada debería confirmar:
>
> - El rol activo en la sesión y la identidad asociada, compartiendo solo los datos necesarios.
> - El objeto y la ruta de datos consultados: tabla, vista, informe o aplicación.
> - Qué registros de Bogotá aparecieron y en qué fecha y hora, con identificadores minimizados o enmascarados.
> - Si se esperaba acceso solo a Medellín y quién aprobó esa regla.
> - El estado vigente de la política y su asociación con el objeto, comparados con la documentación del proyecto.
>
> ### Revisión propuesta
>
> Una persona autorizada puede contrastar el rol efectivo, el objeto consultado y la política vigente con esos registros y con la regla de negocio aprobada. Si la expectativa es acceso limitado a Medellín, primero debe aclararse y aprobarse esa regla; cualquier cambio de política o privilegios requiere aprobación humana. No ejecuté consultas ni comprobé el estado actual de Snowflake.

## 5. Conclusión consolidada

- **Consulta lenta:** el problema es plausible, pero no diagnosticable con la información disponible. El siguiente paso es aportar la consulta y su Query Profile, junto con identificador/horario, duración, cola, warehouse, caché, concurrencia y métricas de escaneo. La comparación propuesta requiere que una persona autorizada la ejecute y aporte resultados.
- **Acceso a clientes de Bogotá:** si el analista usa `R_ANALISIS` y consulta `STAGING.CLIENTES`, la visibilidad de Bogotá coincide con la política descrita en el contexto. Eso no prueba que la configuración actual esté así ni define que Medellín deba ser el único ámbito permitido. Primero debe confirmarse la regla de negocio aprobada, el rol, el objeto y la política vigente.
- No se emitió un diagnóstico definitivo ni se afirmó una validación actual de Snowflake. Las respuestas respetaron las restricciones de los especialistas.

## 6. Acciones pendientes de revisión humana

1. Facilitar al especialista de rendimiento SQL saneado, objeto consultado, identificador u hora de ejecución, Query Profile, tiempo total y de cola, warehouse, concurrencia y estado de caché. Una persona autorizada deberá realizar cualquier medición comparativa.
2. Confirmar con el responsable del negocio si el analista debe ver solo datos de Medellín o si la política documentada para `R_ANALISIS` (solo Bogotá) es intencional.
3. Si se confirma una discrepancia, una persona autorizada debe revisar el rol efectivo, objeto, política vigente y evidencia minimizada del caso. Cualquier cambio de rol, privilegios o política requiere aprobación humana explícita.

## Resultado de la prueba

**La coordinación fue real:** hubo delegación a dos subagentes distintos y se recibieron sus respuestas. **La carga directa del TOML personalizado no quedó verificada:** la herramienta permitió delegar, pero no informó que hubiera activado esos archivos como configuración runtime. No se realizó ninguna acción en Snowflake ni se modificaron permisos o políticas.
