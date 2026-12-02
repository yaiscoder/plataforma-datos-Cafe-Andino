# Café Andino — Contexto del negocio

## 1. Descripción del negocio

Café Andino es una empresa ficticia utilizada como caso de estudio para el diseño y desarrollo de una plataforma de datos en Snowflake.

Su operación contempla actividades comerciales relacionadas con ventas, clientes, pedidos, productos, inventario y vendedores, en diferentes países de Latinoamérica.

La empresa necesita centralizar y organizar la información generada por sus operaciones para facilitar su procesamiento, análisis y utilización en la toma de decisiones.

## 2. Alcance de las operaciones

El proyecto contempla operaciones en los siguientes países:

- Colombia
- Perú
- Ecuador
- Bolivia
- Chile
- Brasil

Brasil se contempla como una operación histórica dentro del escenario del proyecto.

La información comercial se organiza considerando los diferentes países y canales de operación.

## 3. Información administrada

La plataforma trabaja principalmente con información relacionada con:

- **Ventas:** registros de transacciones, fechas, productos, cantidades y precios.
- **Clientes:** identificación y datos asociados a los compradores.
- **Pedidos:** órdenes comerciales y sus respectivos detalles.
- **Productos:** artículos comercializados por la empresa.
- **Inventario:** disponibilidad de productos y existencias.
- **Vendedores:** información relacionada con los responsables de las ventas.
- **Canales comerciales:** medios mediante los cuales se realizan las operaciones.

Los datos de estas áreas permiten construir información consolidada para analizar el comportamiento del negocio.

## 4. Objetivo de la plataforma de datos

El objetivo es construir una plataforma de datos en Snowflake que permita centralizar, almacenar, transformar y analizar la información comercial de Café Andino.

La plataforma busca:

1. Integrar información procedente de diferentes fuentes.
2. Mantener los datos organizados por etapas de procesamiento.
3. Aplicar reglas de limpieza y validación.
4. Gestionar registros nuevos, duplicados, corregidos e inválidos.
5. Procesar información incremental cuando se incorporan nuevos datos.
6. Generar información analítica para apoyar la toma de decisiones.
7. Controlar el acceso a los datos mediante roles y políticas de seguridad.
8. Optimizar las consultas y el uso de los recursos de Snowflake.

## 5. Problemas de negocio que se buscan resolver

La plataforma pretende facilitar la identificación y el análisis de situaciones como:

- Diferencias en las ventas entre países y canales comerciales.
- Productos o tiendas con riesgo de agotamiento de inventario.
- Promociones rechazadas por falta de existencias.
- Devoluciones y su comportamiento por categoría.
- Desempeño de vendedores.
- Efectos de temporadas y días festivos sobre las ventas.
- Problemas de calidad en las fuentes de información.
- Accesos inadecuados a información de clientes.
- Consultas con tiempos de ejecución elevados.

## 6. Uso de la información

La información procesada se destina a diferentes necesidades:

- **Ingeniería de datos:** integración, procesamiento y mantenimiento de los datos.
- **Análisis de datos:** consulta y exploración de información comercial.
- **Gestión empresarial:** revisión de indicadores y resultados para apoyar decisiones.

El acceso a la información debe responder a las responsabilidades de cada perfil y a las políticas de seguridad definidas para la plataforma.

## 7. Relación con el equipo de agentes de IA

El equipo de agentes de IA se plantea como un apoyo para analizar y resolver situaciones relacionadas con la plataforma de datos.

Cada agente tendrá una responsabilidad especializada:

- **Agente SQL:** revisión y propuesta de consultas SQL.
- **Agente de calidad:** identificación de errores e inconsistencias en los datos.
- **Agente de seguridad:** análisis de roles, privilegios y políticas de acceso.
- **Agente de rendimiento:** análisis de consultas y utilización de recursos.
- **Agente coordinador:** recepción de solicitudes, selección de especialistas y consolidación de resultados.

Los agentes utilizarán este contexto como referencia común para comprender el negocio y orientar sus recomendaciones.

## 8. Consideraciones

Café Andino es un escenario empresarial ficticio de carácter académico.

Las descripciones de este documento representan el alcance general del negocio. Los detalles técnicos específicos de la implementación, las tablas, los procesos y las configuraciones de Snowflake se documentan por separado.
