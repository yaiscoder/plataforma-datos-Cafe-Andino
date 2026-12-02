# Resultados: fuente de información de solo lectura

## 1. Fuente de información utilizada

Se utilizó la carpeta existente `contexto/` del proyecto `cafe-andino-agentes`. No se creó otra carpeta de fuente ni se duplicaron documentos.

## 2. Archivos disponibles

La carpeta contiene los tres archivos solicitados:

- `contexto/negocio.md`
- `contexto/glosario.md`
- `contexto/decisiones.md`

Los tres fueron leídos por el agente coordinador para esta revisión. Los documentos describen el negocio ficticio, las capas y objetos de Snowflake, los warehouses, el flujo incremental y las decisiones/pruebas reportadas en el ejercicio. Su contenido no se presenta como una verificación nueva de Snowflake.

## 3. Agentes que pueden consultarla

Se revisaron los archivos de instrucciones y las configuraciones TOML de:

- `agente_sql`
- `agente_calidad`
- `agente_seguridad`
- `agente_rendimiento`

Los cuatro TOML incluyen las rutas de `contexto/negocio.md`, `contexto/glosario.md` y `contexto/decisiones.md` en `developer_instructions`; las cuatro fichas también dirigen al agente a consultar el contexto. Por configuración, los cuatro tienen instrucciones para leer esta fuente.

Esto demuestra que el acceso está indicado en sus instrucciones. No demuestra por sí solo que se haya invocado cada agente ni que el runtime les garantice acceso efectivo.

## 4. Configuración o mecanismo de solo lectura

No se aplicó una restricción técnica de solo lectura a `contexto/`.

La documentación oficial de Codex describe perfiles de permisos de filesystem que pueden asignar acceso `read`, `write` o `deny` a rutas. También especifica que los subagentes heredan el sandbox y los permisos de aprobación de la sesión padre; un archivo de agente personalizado no puede sustituirlos. Las capacidades `shell_tool = false` y las instrucciones en lenguaje natural no crean por sí mismas un límite de escritura por carpeta. Véanse [Permissions](https://learn.chatgpt.com/docs/permissions) y [Subagents](https://learn.chatgpt.com/docs/agent-configuration/subagents).

En esta ejecución, la carpeta del proyecto está disponible en modo de escritura (`workspace-write`). No se modificaron permisos generales del proyecto ni configuraciones de Codex para intentar imponer la restricción.

## 5. Resultado de la prueba de lectura

**Lectura directa por el coordinador: correcta.** El coordinador pudo abrir los tres documentos de `contexto/` y extraer información sobre el negocio, las decisiones técnicas y las pruebas documentadas.

**Invocación de `agente_sql`: no completada; resultado no verificado.** Se intentó iniciar el agente mediante el CLI local de Codex con el sandbox `read-only`, solicitándole que respondiera sobre el negocio, los warehouses y la prueba de `pedidos_3.json`. El CLI no llegó a iniciar la sesión: devolvió `failed to initialize in-process app-server client: Acceso denegado`. Por tanto, no hubo respuesta del agente SQL y no se afirma que la prueba A haya sido superada.

## 6. Resultado de la prueba de protección

Se creó un archivo temporal con nombre único dentro de `contexto/`, se comprobó que la escritura fue permitida y se eliminó inmediatamente. El archivo temporal ya no existe. Los tres archivos originales no fueron modificados.

**Resultado: escritura permitida en la sesión actual; la protección técnica no está aplicada.** Esta prueba evidencia los permisos del runtime coordinador actual. No equivale a ejecutar el agente SQL, pero sí confirma que el límite actual del proyecto no impide técnicamente escribir bajo `contexto/`.

## 7. Limitaciones encontradas y alternativa más segura

- Las referencias en los TOML conectan los agentes con la fuente a nivel de instrucciones, pero no son un control de permisos.
- El sandbox `workspace-write` de esta sesión permite escritura en `contexto/`.
- Las configuraciones de agente personalizado heredan los permisos del padre y no admiten imponer un sandbox independiente por agente.
- La invocación de `agente_sql` no pudo completarse en este entorno; la lectura de la fuente por ese agente queda sin verificar.
- No se cambiaron permisos del proyecto, roles de Snowflake ni políticas de seguridad.

La alternativa más segura es iniciar la sesión padre que utilizará a los agentes con un perfil técnico de filesystem que permita lectura en `contexto/` y reserve escritura únicamente para la ruta de salida necesaria (por ejemplo, `pruebas/`). Los subagentes heredarán ese límite. Si se requiere aislamiento por agente, cada agente debe ejecutarse en una sesión o entorno independiente con su propio límite técnico. La creación o selección de esos perfiles debe hacerse en el runtime/configuración autorizados; no se simula aquí.

## 8. Conclusión

**El punto 5 se cumple parcialmente.** La fuente única ya existe y las instrucciones de los cuatro agentes señalan los tres documentos. El coordinador los pudo leer. Sin embargo, la prueba con el agente `agente_sql` no pudo ejecutarse y no hay una restricción técnica que proteja `contexto/` contra escritura en el entorno actual. Para cumplir completamente el requisito de solo lectura hay que ejecutar a los agentes bajo un perfil de filesystem de solo lectura para esa ruta y repetir ambas pruebas dentro de esa sesión.
