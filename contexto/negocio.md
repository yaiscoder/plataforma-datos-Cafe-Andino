# Café Andino: contexto del negocio y flujo de datos

## Descripción del negocio

Café Andino es una empresa ficticia del ejercicio con tres tiendas físicas (Bogotá, Medellín y Cali), una tienda online y un equipo comercial responsable del maestro de clientes. Las tiendas físicas reportan ventas en archivos CSV; la tienda online entrega pedidos y sus productos en archivos JSON. Los productos del ejercicio son café americano, croissant y capuchino.

La gerencia necesita organizar la información por capas, automatizar cargas sin duplicados y actualizar resúmenes diarios cuando llega información nueva. También requiere consultar un histórico grande con buen rendimiento y costos controlados, restringir el acceso según el perfil de usuario y proteger los correos de clientes. Los agentes deben apoyar la revisión y operación propuesta de la plataforma sin ejecutar acciones críticas autónomamente.

## Recorrido y capas

```mermaid
flowchart LR
  CSV[Tiendas físicas: ventas CSV] --> STV[Stage interno de ventas]
  CCSV[Equipo comercial: clientes.csv] --> STC[Stage interno de clientes]
  JSON[Tienda online: pedidos JSON] --> STP[Stage interno de pedidos]
  STV --> RAW[CAFE_ANDINO.RAW: datos de origen]
  STC --> RAW
  STP --> RAW
  RAW -->|limpieza, normalización, FLATTEN| STG[CAFE_ANDINO.STAGING: datos preparados]
  RAWC[RAW.CLIENTES] -->|ciudad por id_cliente| STG
  STG -->|agregación| AN[CAFE_ANDINO.ANALYTICS: análisis y reportes]
  ROLES[Roles y políticas] -->|controlan visibilidad| RAW
  ROLES --> STG
  ROLES --> AN
  STREAM[Stream + tarea incremental] --> STG
  STG --> DT[Resumen diario actualizado]
```

1. Las tres tiendas físicas generan archivos CSV con ventas.
2. La tienda online genera archivos JSON con pedidos y arreglos de productos.
3. El maestro de clientes llega en `clientes.csv`, mantenido por el equipo comercial.
4. Los archivos se colocan en stages internos de Snowflake y se ingieren mediante los mecanismos correspondientes: `COPY INTO` para las cargas por lotes y Snowpipe para la llegada continua de pedidos.
5. La capa **RAW** conserva la información recibida con datos de origen y trazabilidad de archivo y carga. En pedidos, conserva el documento JSON en su estructura original.
6. **STAGING** limpia y transforma los datos para prepararlos para el uso analítico. Convierte pedidos anidados en filas de producto, normaliza tipos, obtiene datos complementarios del maestro de clientes y registra pedidos sin productos por separado.
7. **ANALYTICS** ofrece datos consolidados para consultas y reportes, además de tablas destinadas a las pruebas de rendimiento y permisos.
8. Los usuarios consultan los objetos con los privilegios asignados a sus roles; las políticas de enmascaramiento y acceso por filas limitan los datos visibles según el perfil.
9. El stream detecta cambios disponibles en pedidos. La tarea procesa incrementalmente los cambios, reemplazando el detalle de un pedido cuando llega una versión nueva. La tabla dinámica mantiene el resumen por fecha, ciudad y producto conforme a su retraso objetivo.

## Relación con las necesidades

RAW permite conservar lo recibido y seguir su procedencia; STAGING proporciona datos consistentes para transformar y consultar; ANALYTICS sirve los resúmenes y el histórico de análisis. La carga incremental evita reprocesar innecesariamente todos los pedidos y el reemplazo por `pedido_id` evita sumar versiones duplicadas. Los warehouses separados permiten aislar las cargas de las consultas y suspender cómputo ocioso para controlar créditos. Los roles y políticas protegen los datos sensibles y limitan acceso por perfil. Las decisiones sobre datos, infraestructura, costos o seguridad deben pasar por revisión humana; los agentes no ejecutan SQL ni cambios directamente en Snowflake.
