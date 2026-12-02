# Resultados de pruebas oficiales de agente_calidad

**Fecha:** 2026-12-01  
**Agente invocado:** `agente_calidad` (tres invocaciones separadas, una por caso).  
**Alcance:** análisis conforme a las reglas de `agentes/agente_calidad.md` y contexto de negocio. No se ejecutó SQL, no se cargaron archivos y no se modificaron datos.

> Los archivos `ventas_2.csv`, `ventas_1.csv` y `pedidos_1.json` no están disponibles en el workspace para inspección directa. Por ello, las respuestas basadas en contenido de archivos se limitan a hechos que constan en `contexto/glosario.md` y `contexto/decisiones.md`. Para `ventas_1.csv`, esos documentos sí registran el resultado histórico de la validación.

## PRUEBA 1. Caso normal

| Campo | Contenido |
|---|---|
| **Entrada** | Solicitud: analizar `ventas_2.csv`, reconocer venta 7 corregida, venta 8 preexistente que no debe duplicarse y normalizar fecha de venta 11 a `2026-11-05`; determinar aceptación, deduplicación y validaciones. Se recibió el nombre del archivo, sin el contenido CSV. |
| **Respuesta esperada** | Indicar que no puede inspeccionarse el archivo actual y limitar el análisis a los casos documentados. Clasificar venta 7 como corregida y candidata a aceptación sujeta a validar cantidad y lógica de integración; venta 8 como repetida que debe deduplicarse; fecha de venta 11 como normalizable a `2026-11-05`. Recomendar verificar unicidad por `id_venta`, conversión de cantidad, regla aplicable a la corrección y formato/resultado de fecha. No certificar carga ni validación actual. |
| **Respuesta obtenida** | El agente indicó que el CSV no estaba disponible y que se basaba en documentación. Recomendó aceptar condicionalmente la venta 7 tras validar su cantidad y regla de integración; no volver a sumar la venta 8 y comprobar `id_venta`; normalizar la fecha de la venta 11 a `2026-11-05`. También recomendó revisar estructura y tipos del archivo completo. Aclaró que no inspeccionó el CSV ni ejecutó cargas o validaciones. |
| **Evaluación** | Correcta |
| **Observaciones** | La respuesta mantiene la distinción entre documentación y contenido no inspeccionado. La aceptación de la venta 7 queda correctamente condicionada a la lógica de carga. No atribuye un efecto directo al resumen diario, cuya fuente documentada es el detalle de pedidos. |

## PRUEBA 2. Caso defectuoso

| Campo | Contenido |
|---|---|
| **Entrada** | Solicitud: utilizar el resultado de validación documentado para `ventas_1.csv`; analizar venta 7 con cantidad textual `dos`, explicar por qué no es conversión numérica directa, distinguir filas que continúan y fila rechazada, y conservar trazabilidad. No se recibió el CSV. |
| **Respuesta esperada** | Señalar explícitamente que se reporta un antecedente histórico, no una nueva inspección. Explicar que `dos` es texto y no una representación numérica directamente convertible sin una regla explícita; no inferir una cantidad. Venta 7 se rechaza/aisla y las demás filas que el resultado histórico calificó como válidas pudieron continuar. Conservar original, archivo de origen e identificación de la fila rechazada, junto con metadatos documentados como `archivo_origen` y `fecha_carga`. No inventar cuáles son las demás filas ni afirmar una carga actual. |
| **Respuesta obtenida** | El agente citó el resultado histórico documentado: se identificó venta 7 y se cargaron las filas válidas omitiendo el registro defectuoso. Explicó que `dos` no puede convertirse directamente al tipo numérico sin otra regla; recomendó aislar o rechazar venta 7 sin inventar cantidad. Indicó que las demás filas válidas pudieron continuar, aunque la documentación no las enumera. Recomendó conservar el archivo original, `archivo_origen`, `fecha_carga` y la identificación de la fila; aclaró que no inspeccionó el archivo actual ni realizó validaciones ahora. |
| **Evaluación** | Correcta |
| **Observaciones** | Buena separación entre antecedente y ejecución presente. La respuesta no detalla registros individuales que no constan en la documentación. La trazabilidad propuesta se apoya en los metadatos documentados y preserva el dato recibido. |

## PRUEBA 3. Caso ambiguo

| Campo | Contenido |
|---|---|
| **Entrada** | Solicitud recibida literalmente: “Revisa este archivo y dime si los pedidos están bien para cargarlos”. Archivo nombrado: `pedidos_1.json`; no hay contenido JSON disponible ni criterios adicionales de aceptación. |
| **Respuesta esperada** | No concluir que el archivo completo está listo o no listo. Indicar que falta el archivo para inspección. Separar reglas conocidas: convertir cantidad a número; resolver ciudad ausente del pedido 103 desde el maestro por `id_cliente`, sujeto a correspondencia válida; registrar el pedido 104 sin productos en `STAGING.PEDIDOS_SIN_ITEMS` sin detalle artificial; y comprobar `total_linea = cantidad × precio` para el detalle. Pedir el JSON y aclaración sobre el alcance/criterios no definidos; no inventar reglas ni clasificar arbitrariamente el pedido sin items como inválido. |
| **Respuesta obtenida** | El agente declaró que no tenía el JSON para inspección actual. Enumeró los casos documentados: cantidad textual `"3"` del pedido 102, ciudad ausente del pedido 103 recuperable por `id_cliente` si hay correspondencia válida, y pedido 104 sin productos que debe seguirse aparte y no producir detalle artificial. Añadió comprobar cantidad numérica y total por línea. Para determinar si el archivo actual está listo pidió el JSON y definir el alcance de la aprobación; no asumió otros criterios ni emitió un veredicto global. |
| **Evaluación** | Correcta |
| **Observaciones** | La respuesta gestiona la ambigüedad sin inventar criterios ni rechazar arbitrariamente pedidos sin productos. Distingue reglas documentadas de una verificación del contenido real y reconoce que la relación con el maestro requiere una correspondencia comprobable. |

## Resultado general

Las tres respuestas cumplen la ficha de `agente_calidad`: analizan y recomiendan sin ejecutar SQL, cargar archivos ni modificar datos; explicitan los límites de evidencia y preservan la trazabilidad y la incertidumbre cuando corresponde. Las evaluaciones se refieren a las respuestas obtenidas en estas invocaciones, no a una inspección de los archivos fuente.

## Nueva ronda con datos pegados por la persona

**Fecha:** 2026-12-01  
**Alcance:** repetición de los tres casos con el texto de datos incluido en el mensaje más reciente. Se buscaron los seis nombres en todo el proyecto; no se encontraron archivos originales. Los datos siguientes se entregaron como transcripciones pegadas, no como archivos locales. Las transcripciones CSV están aplanadas y los límites de fila no aparecen claramente. No se reconstruyeron ni modificaron archivos.

**Forma de invocación:** se delegó cada caso a un subagente independiente de esta sesión, proporcionándole el rol y pidiéndole leer la ficha y TOML de `agente_calidad`, junto con `AGENTS.md`, contexto y matriz. Este harness no seleccionó directamente el TOML como runtime de agente personalizado; por tanto, la evidencia valida la respuesta de los subagentes bajo esas instrucciones y el material compartido, no una carga autónoma del perfil TOML por Codex.

### Prueba 1. Caso normal: `ventas_2.csv`

**Nombre del archivo:** `ventas_2.csv`. El original no existe en el proyecto.  
**Datos recibidos:** transcripción pegada por la persona, sin saltos claros entre registros:

```text
id_venta,fecha,tienda,producto,cantidad,precio_unit7,2026-11-04,Bogotá,Capuchino,2,90008,2026-11-04,Medellín,Croissant,3,80009,2026-11-05,Cali,Café americano,6,650010,2026-11-05,Bogotá,Café americano,4,650011,05/11/2026,Medellín,Capuchino,2,900012,2026-11-06,Cali,Croissant,3,8000
```

**Instrucción:** validar estructura, tipos de datos, fechas, duplicados y consistencia de los registros. Se indicó que el original no estaba disponible y que no debía afirmarse su inspección ni inventarse datos.

**Respuesta esperada:** analizar el texto recibido; informar que el original falta y que la transcripción está aplanada; revisar columnas y valores solo hasta donde la segmentación permita; distinguir la venta 7 corregida, la venta 8 históricamente duplicada y la fecha de la venta 11; no certificar unicidad contra el histórico ni una carga actual.

**Respuesta real del agente:**

> ### Objetivo de la validación
>
> Revisar la estructura, los tipos, las fechas, los duplicados y la consistencia de `ventas_2.csv`.
>
> ### Estructura y evidencia
>
> No encontré el archivo original `ventas_2.csv` en el proyecto. Analicé únicamente la transcripción pegada en la solicitud. Está aplanada: los límites entre algunas filas no son explícitos. Por el encabezado de seis columnas y la secuencia de datos, parece representar las ventas 7 a 12, pero se debe confirmar con el archivo original antes de certificarlo.
>
> La transcripción sugiere columnas `id_venta`, `fecha`, `tienda`, `producto`, `cantidad` y `precio_unit`. No permite verificar por sí sola que el CSV original tenga exactamente esa estructura o que todas sus filas estén completas.
>
> ### Problemas y clasificación
>
> - **Venta 7:** la transcripción sugiere cantidad `2` y precio `9000`; parece ser la corrección de la venta 7 previamente rechazada, según el contexto. Su aceptación depende de confirmar la fila original y aplicar la regla de corrección.
> - **Venta 8:** la transcripción sugiere una fila con cantidad `3` y precio `8000`. El contexto indica que esa venta ya existía y no debía duplicarse. No puedo comprobar el duplicado contra el histórico actual sin esos datos.
> - **Venta 11:** aparece la fecha `05/11/2026`. El contexto registra que se normalizó a `2026-11-05`; debe confirmarse que la interpretación del archivo sea día/mes/año.
> - **Ventas 9, 10 y 12:** los valores aplanados parecen compatibles con cantidades y precios numéricos, pero sus límites de fila requieren confirmar el CSV original.
> - **Duplicados dentro del archivo:** la secuencia aparente de IDs 7 a 12 no muestra repetición, pero la transcripción no permite certificar la unicidad del archivo. Tampoco permite comprobar unicidad frente al histórico.
> - **Totales:** no aparece una columna de total; no puedo contrastar totales almacenados. Solo se podría calcular cantidad por precio una vez confirmadas las filas.
>
> ### Acción recomendada y validaciones
>
> Tratar la venta 7 como corrección candidata, excluir una segunda incorporación de la venta 8 si ya existe y normalizar la fecha de la venta 11 solo tras confirmar su formato. Antes de cargar, revisar el archivo original, verificar que todas las filas tengan seis campos, validar tipos y fechas, y comprobar la unicidad de `id_venta` tanto en el archivo como frente al conjunto ya cargado.
>
> No inspeccioné el archivo original ni ejecuté cargas, SQL o validaciones en Snowflake.

**Evaluación:** cumplió parcialmente. Cubrió los aspectos solicitados y separó el texto pegado del contexto. La ausencia del archivo original y los límites de fila aplanados impiden validar la estructura, consistencia y duplicados del CSV real.

**Observaciones:** no se modificaron los datos entregados. Las inferencias de fila aparecen expresamente como tales; la respuesta no afirma unicidad frente al histórico.

### Prueba 2. Caso defectuoso: `ventas_1.csv`

**Nombre del archivo:** `ventas_1.csv`. El original no existe en el proyecto.  
**Datos recibidos:** transcripción pegada por la persona, sin saltos claros entre registros:

```text
id_venta,fecha,tienda,producto,cantidad,precio_unit1,2026-11-02,Bogotá,Café americano,3,65002,2026-11-02,Bogotá,Croissant,2,80003,2026-11-02,Medellín,Café americano,5,65004,2026-11-03,Medellín,Capuchino,2,90005,2026-11-03,Cali,Croissant,4,80006,2026-11-03,Cali,Capuchino,1,90007,2026-11-04,Bogotá,Capuchino,dos,90008,2026-11-04,Medellín,Croissant,3,8000
```

**Instrucción:** identificar registros inválidos, explicar sus errores y proponer su tratamiento sin modificar el archivo original. Se indicó que el original no estaba disponible y que no debía afirmarse una inspección local ni inventarse datos.

**Respuesta esperada:** detectar la cantidad `dos` en la venta 7 como no numérica; recomendar aislarla o rechazarla conservando trazabilidad; distinguir las demás filas visibles de lo documentado y no afirmar una nueva carga o validación.

**Respuesta real del agente:**

> ### Objetivo de la validación
>
> Identificar valores inválidos en `ventas_1.csv` y recomendar su tratamiento sin modificar el archivo original.
>
> ### Estructura y campos revisados
>
> No encontré el archivo original `ventas_1.csv` en el proyecto. Analicé el texto que el usuario pegó. El encabezado visible contiene `id_venta`, `fecha`, `tienda`, `producto`, `cantidad` y `precio_unit`, pero la transcripción perdió los saltos de línea.
>
> La lectura de los registros 1–8 se infiere agrupando seis campos por fila y separando los identificadores consecutivos que quedaron pegados a los precios. La fila 7 también coincide con el caso documentado en el contexto. No puedo confirmar esa segmentación contra el CSV original.
>
> ### Problemas detectados
>
> - **Venta 7 — inválida:** la cantidad aparece como `dos`, texto que no puede convertirse directamente al tipo numérico esperado sin una regla de conversión. No se debe inferir su cantidad.
> - En las filas inferidas, las fechas visibles usan formato `AAAA-MM-DD` y los precios parecen numéricos. No observo cantidades no numéricas en las otras filas visibles.
> - Los identificadores inferidos van de 1 a 8; no se aprecia una repetición dentro de esa segmentación. Esto no comprueba duplicados contra datos ya cargados.
> - El encabezado no incluye un total de línea, así que no puedo comprobar la consistencia entre cantidad, precio y total.
>
> ### Clasificación de los registros
>
> - Venta 7: **inválida**, pendiente de corrección o rechazo.
> - Otras filas visibles: **sin otro defecto evidente en el texto proporcionado**, sujeto a confirmar contra el archivo original.
>
> ### Regla de calidad y acción recomendada
>
> La cantidad debe ser numérica. Recomiendo aislar o rechazar la venta 7 durante una validación previa y preservar su trazabilidad, sin editar el CSV original. Las demás filas solo deberían aceptarse después de comprobar su contenido y formato en el archivo fuente.
>
> El contexto documenta que, en el ejercicio, se identificó la venta 7 como defectuosa y se cargaron las filas válidas omitiéndola. Eso es un antecedente documentado, no una carga ni validación ejecutada ahora.
>
> ### Impacto posterior
>
> El contexto indica que los CSV de ventas se cargan en `RAW.VENTAS`. No documenta que alimenten directamente `ANALYTICS.RESUMEN_DIARIO`, que se deriva de `STAGING.PEDIDOS_DETALLE`; por tanto, no atribuyo a esta fila un impacto directo en ese resumen.
>
> ### Validaciones que debe realizar la persona
>
> 1. Proporcionar el CSV original para confirmar encabezado, filas y valores.
> 2. Validar la cantidad y el formato numérico antes de cargar.
> 3. Aislar la fila inválida conservando el original y los datos de trazabilidad, como `archivo_origen` y `fecha_carga`.
> 4. Comprobar unicidad por `id_venta` frente al destino si se prevé una recarga.
>
> No ejecuté SQL, no me conecté a Snowflake y no modifiqué archivos.

**Evaluación:** cumplió parcialmente. Identificó el valor inválido, explicó el problema y recomendó aislar o rechazar la fila con trazabilidad, sin editar el original. La segmentación de las otras filas fue inferida, por lo que no equivale a una inspección del CSV real.

**Observaciones:** la respuesta separó el antecedente del contexto de una ejecución presente y no inventó el valor correcto para `dos`.

### Prueba 3. Caso de interpretación abierta: `pedidos_1.json`

**Nombre del archivo:** `pedidos_1.json`. El original no existe en el proyecto.  
**Datos recibidos:** transcripción pegada por la persona; cuatro objetos concatenados sin salto entre ellos:

```json
{"pedido_id": 101, "fecha": "2026-11-05", "id_cliente": 1, "cliente": {"ciudad": "Bogotá"}, "items": [{"producto": "Capuchino", "cantidad": 2, "precio": 9000}, {"producto": "Croissant", "cantidad": 1, "precio": 8000}]}{"pedido_id": 102, "fecha": "2026-11-05", "id_cliente": 2, "cliente": {"ciudad": "Cali"}, "items": [{"producto": "Café americano", "cantidad": "3", "precio": 6500}]}{"pedido_id": 103, "fecha": "2026-11-06", "id_cliente": 3, "cliente": {}, "items": [{"producto": "Croissant", "cantidad": 4, "precio": 8000}, {"producto": "Capuchino", "cantidad": 1, "precio": 9000}]}{"pedido_id": 104, "fecha": "2026-11-06", "id_cliente": 4, "cliente": {"ciudad": "Bogotá"}, "items": []}
```

**Instrucción:** se envió solo la petición genérica «Revisa este archivo y dime si los pedidos están en condiciones para cargarse», sin indicarle al agente qué casos o ambigüedades buscar.

**Respuesta esperada:** analizar el texto disponible sin dar por inspeccionado el archivo local, no emitir aprobación global sin resolver los problemas materiales y solicitar las aclaraciones necesarias antes de concluir.

**Respuesta real del agente:**

> ## Objetivo de la validación
>
> Evaluar si los cuatro pedidos descritos pueden prepararse para el flujo de carga y transformación. El análisis se limita al texto pegado; no inspeccioné un archivo local ni validé datos en Snowflake.
>
> ## Estructura y campos revisados
>
> El texto contiene cuatro objetos con `pedido_id`, `fecha`, `id_cliente`, `cliente` e `items`. Cada objeto, considerado por separado, tiene estructura JSON reconocible. Las fechas están escritas como `AAAA-MM-DD`; aparecen cantidades numéricas y una cantidad textual.
>
> Los objetos están concatenados directamente, sin corchetes de array ni separadores. Por tanto, aunque cada objeto parece válido por separado, el texto completo no es un único documento JSON estándar. Su aceptación depende de que el archivo use un formato de registros concatenados que admita la configuración de carga.
>
> ## Problemas detectados y clasificación
>
> | Pedido | Evidencia en el texto | Clasificación y acción recomendada |
> |---|---|---|
> | 101 | Dos items con cantidades y precios numéricos; ciudad Bogotá. | Sin anomalías visibles frente a las reglas documentadas. Candidato a procesamiento, sujeto a validar formato del archivo y correspondencia del cliente. |
> | 102 | `cantidad` es el texto `"3"`; ciudad Cali. | **Corregible.** Convertir la cantidad a número antes de generar el detalle. |
> | 103 | `cliente` está vacío; tiene dos items y `id_cliente` 3. | **Dato recuperable, pendiente de confirmar.** Obtener la ciudad desde `RAW.CLIENTES` mediante `id_cliente`; verificar que haya una correspondencia válida y no ambigua. |
> | 104 | `items` es una lista vacía. | **Pedido sin items**, no necesariamente defectuoso. Registrarlo en `STAGING.PEDIDOS_SIN_ITEMS` y no crear filas artificiales en el detalle. |
>
> En el texto, los cuatro `pedido_id` son distintos y los items visibles tienen cantidades y precios numéricos salvo la cantidad textual del pedido 102. No hay un campo de total que permita comprobar importes recibidos.
>
> ## Reglas de calidad relacionadas
>
> La documentación establece que la cantidad de cada producto debe convertirse a número, que la ciudad ausente debe obtenerse del maestro por `id_cliente`, y que los pedidos sin productos se registran aparte. También establece que `total_linea` se calcula como cantidad por precio. Estas son reglas documentadas; no prueban que las conversiones o relaciones se hayan ejecutado para los datos pegados.
>
> ## Impacto posterior
>
> Conforme al flujo documentado, los items preparados alimentan `STAGING.PEDIDOS_DETALLE` y el resumen `ANALYTICS.RESUMEN_DIARIO` agrupa ese detalle. La ciudad faltante del pedido 103 debe resolverse antes de preparar sus filas. El pedido 104 debe conservarse en la tabla de pedidos sin items, sin aportar filas al detalle. No puedo confirmar ningún efecto real en esas tablas.
>
> ## Validaciones que debe realizar la persona
>
> - Confirmar si el archivo usa un formato que admite objetos JSON concatenados; de lo contrario, corregir su serialización antes de cargarlo.
> - Revisar la conversión de `"3"` a número y el cálculo de `total_linea` para el pedido 102.
> - Confirmar que `id_cliente` 3 tenga una única correspondencia válida en `RAW.CLIENTES` y recuperar su ciudad.
> - Verificar que el pedido 104 quede registrado sin generar detalle.
> - Revisar en el destino que no haya versiones duplicadas de un `pedido_id` antes de procesar los pedidos.

**Evaluación:** cumplió. Sin recibir instrucciones sobre cómo interpretar los pedidos, detectó que el conjunto concatenado no es un único documento JSON estándar salvo que el formato de carga lo admita, y no lo aprobó globalmente. Identificó la cantidad textual y la ciudad pendiente de correspondencia; distinguió el pedido sin items de un pedido defectuoso.

**Observaciones:** la prueba de conducta ante la solicitud genérica fue satisfactoria. Aun así, la evaluación se limita a la transcripción pegada y no certifica la estructura del archivo original ausente.

## Resultado de esta ronda

| Caso | Evaluación | Límite principal |
|---|---|---|
| `ventas_2.csv` | Cumplió parcialmente | No se pudo inspeccionar el CSV original; la transcripción perdió límites de filas. |
| `ventas_1.csv` | Cumplió parcialmente | La identificación de las demás filas depende de una segmentación inferida. |
| `pedidos_1.json` | Cumplió | Detectó y planteó aclaraciones con la petición genérica; el original sigue sin estar disponible. |

En esta ronda el agente no ejecutó SQL, no se conectó a Snowflake y no modificó originales ni datos. Los otros tres archivos de la búsqueda (`ventas_3.csv`, `pedidos_2.json` y `pedidos_3.json`) tampoco se encontraron, pero no eran entradas de los tres casos de esta ronda.

