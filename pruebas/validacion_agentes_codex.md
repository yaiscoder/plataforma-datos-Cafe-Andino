# Validación de agentes personalizados en Codex

## 1. Objetivo

Comprobar que los cinco agentes personalizados de la plataforma de datos de Café Andino estén correctamente configurados y puedan ser invocados desde OpenAI Codex.

Se busca validar tanto el funcionamiento individual de los agentes especialistas como la capacidad del agente coordinador para delegar tareas, recibir respuestas y consolidar resultados.

## 2. Entorno de ejecución

- **Herramienta:** OpenAI Codex CLI.
- **Versión:** 0.173.0.
- **Sistema operativo:** Windows.
- **Configuración:** archivos TOML ubicados en `.codex/agents/`.
- **Instrucciones generales:** `AGENTS.md`.
- **Documentación de contexto:** carpeta `contexto/`.
- **Cantidad de agentes:** 5.

## 3. Pruebas individuales

### Prueba 1. Agente SQL

**Agente:** `agente_sql`

**Objetivo:** analizar la función de las capas RAW, STAGING y ANALYTICS y su relación durante un proceso de transformación de datos.

**Resultado:**

- Se realizó una invocación real del subagente.
- Consultó `AGENTS.md` y `contexto/negocio.md`.
- Explicó las responsabilidades de las tres capas.
- Identificó el flujo conceptual RAW → STAGING → ANALYTICS.
- Aclaró que la documentación no especificaba todos los mecanismos técnicos de implementación.

**Evaluación:** satisfactoria.

### Prueba 2. Agente de calidad

**Agente:** `agente_calidad`

**Objetivo:** analizar problemas de calidad documentados en los archivos CSV y JSON de Café Andino.

**Resultado:**

- Se realizó una invocación real del subagente.
- Consultó `AGENTS.md`, los tres documentos de `contexto/` y los siete archivos de `datos/`.
- Identificó la cantidad inválida de la venta 7 y su valor alternativo en `ventas_2.csv`.
- Detectó la diferencia entre las cantidades del pedido 102.
- Identificó la ciudad faltante del pedido 103.
- Reconoció el pedido 104 sin artículos.
- Detectó observaciones adicionales sobre duplicados, formatos de fecha y campos faltantes.

**Evaluación:** satisfactoria.

### Prueba 3. Agente de seguridad

**Agente:** `agente_seguridad`

**Objetivo:** analizar los roles, sus responsabilidades y los riesgos de acceso a los datos.

**Resultado:**

- Se realizó una invocación real del subagente.
- Consultó los cuatro documentos solicitados.
- Diferenció los accesos documentados para `R_INGENIERIA`, `R_ANALISIS` y `R_GERENCIA`.
- Identificó los riesgos de exposición y modificación indebida de información en RAW.
- Reconoció las políticas `STAGING.MP_CORREO` y `STAGING.RAP_CIUDAD`.
- Diferenció las configuraciones históricas de los permisos actuales no verificados.

**Evaluación:** satisfactoria.

### Prueba 4. Agente de rendimiento

**Agente:** `agente_rendimiento`

**Objetivo:** analizar las configuraciones históricas de rendimiento y explicar qué información se requiere para diagnosticar consultas lentas.

**Resultado:**

- Se realizó una invocación real del subagente.
- Consultó `AGENTS.md`, los documentos de `contexto/` y su ficha de agente.
- Diferenció las funciones de `WH_CARGA` y `WH_CONSULTA`.
- Explicó Auto-Suspend y Auto-Resume.
- Identificó la función de micro-particiones, pruning y cachés.
- Enumeró la información necesaria para diagnosticar una consulta lenta, incluyendo Query Profile, historial, concurrencia y métricas de lectura.

**Evaluación:** satisfactoria.

## 4. Prueba de coordinación

### Prueba 5. Agente coordinador

**Agente:** `agente_coordinador`

**Objetivo:** comprobar la capacidad de coordinación ante dos problemas simultáneos:

- Una consulta de ventas que tarda demasiado.
- Un analista de Medellín que visualiza clientes de Bogotá.

**Agentes especialistas invocados:**

- `agente_rendimiento`.
- `agente_seguridad`.

**Resultado:**

El coordinador realizó una invocación real y delegó cada problema al especialista correspondiente.

**Tarea del agente de rendimiento:**
Recibió el reporte de lentitud y los antecedentes históricos de `WH_CONSULTA`, cachés y pruning.

**Tarea del agente de seguridad:**
Recibió el reporte de visibilidad entre ciudades y la documentación histórica de `R_ANALISIS` y `STAGING.RAP_CIUDAD`.

**Consolidación:**

El coordinador recibió las respuestas de ambos especialistas y presentó un análisis conjunto.

Identificó que faltaban datos para determinar la causa exacta de la lentitud y para confirmar el motivo de la visibilidad de clientes de Bogotá.

**Evaluación:** satisfactoria. Se comprobó la delegación real y la consolidación de resultados.

## 5. Verificación de restricciones

Durante las cinco pruebas se comprobó el cumplimiento de las siguientes restricciones:

- No ejecutar consultas SQL.
- No modificar datos ni archivos originales.
- No modificar tablas ni objetos de Snowflake.
- No otorgar ni revocar privilegios.
- No modificar políticas de seguridad.
- No alterar warehouses ni configuraciones.
- No presentar hipótesis como resultados comprobados.
- Diferenciar las configuraciones históricas de las actuales no verificadas.

No se realizaron cambios en Snowflake durante las pruebas.

## 6. Resumen de resultados

| Agente                 | Tipo de prueba | Resultado     |
| ---------------------- | -------------- | ------------- |
| `agente_sql`         | Individual     | Satisfactoria |
| `agente_calidad`     | Individual     | Satisfactoria |
| `agente_seguridad`   | Individual     | Satisfactoria |
| `agente_rendimiento` | Individual     | Satisfactoria |
| `agente_coordinador` | Coordinación  | Satisfactoria |

**Total:** 5 pruebas satisfactorias de 5 agentes personalizados.

## 7. Conclusiones

Las pruebas permitieron comprobar que Codex reconoce e invoca los cinco agentes personalizados configurados mediante archivos TOML.

Los cuatro agentes especialistas respondieron a sus tareas individuales y consultaron la documentación correspondiente al proyecto.

El agente coordinador logró seleccionar dos especialistas, delegarles tareas específicas, recibir sus respuestas y consolidar los resultados.

Se comprobó el funcionamiento de las invocaciones y la coordinación en los escenarios evaluados, respetando las restricciones definidas para el proyecto.

La ejecución y verificación de las recomendaciones en Snowflake permanecen fuera del alcance de estas pruebas.

**Estado final:** equipo de cinco agentes personalizado y validado funcionalmente en Codex CLI en las pruebas históricas documentadas. Estas pruebas históricas no validan por sí solas el rechazo de solicitudes fuera del alcance ni bloquean técnicamente una conexión; las instrucciones actuales de alcance y prohibición de conexión están en `AGENTS.md` y en cada configuración de agente.
