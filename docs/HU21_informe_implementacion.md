# Sprint 3 · HU-21 · Gestión de órdenes del comercio

Informe de implementación. Rama: `feat/hu21-ordenes-comercio`, creada desde `develop` (`f3d1cdb`). Rutas relativas a la raíz del proyecto.

## 1. Objetivo

> Como comercio aprobado, quiero recibir las órdenes, aceptarlas o rechazarlas y actualizar su estado, para atender bien a mis clientes. (Sprint Backlog 3, HU-21, 3 puntos, Must.)

## 2. Alcance implementado

| Criterio de aceptación | Estado | Cómo se cumple |
|---|---|---|
| El comercio recibe una notificación por cada orden nueva y ve sus productos | Implementado | Trigger `orden_avisar_comercio` sobre `orden`; la lista y el detalle muestran los productos con su precio. |
| Estados en orden: generada, aceptada, en preparación, lista para recoger y recogida o entregada | Implementado | `TransicionesOrden` (app) y `cambiar_estado_orden()` (base). |
| Con entrega, el comercio llega hasta "Lista para recoger" | Implementado | Ni la app ni la base le permiten "En camino" ni "Entregada". |
| Rechazar en "Orden generada" | Implementado | "Rechazar orden" con confirmación, solo en ese estado. |
| No se puede saltar un estado | Implementado | La pantalla solo ofrece el siguiente; el caso de uso y la función lo rechazan. |
| Cada cambio de estado y cada rechazo avisan al cliente | Implementado | Trigger `orden_registrar_estado` de la HU-23, que también cubre los cambios del repartidor (HU-22) y envía el push. `sprint3_hu21.sql` ya no crea su propio aviso al cliente (`orden_avisar_cliente`): con los dos, el cliente recibía cada aviso dos veces. |
| El comercio solo ve las órdenes de su establecimiento | Implementado | `ordenes_de_mi_comercio()` y `cambiar_estado_orden()` parten del comercio aprobado de quien llama; la tabla no se escribe directo. |
| La lista se carga por páginas | Implementado | `PaginatedBloc<OrdenComercio>` y límite/desplazamiento en la función. |
| El Home usa datos reales: "Ventas hoy", "Pedidos activos" y órdenes recientes; sin porcentajes | Implementado | `resumen_ordenes_comercio()` y las 3 órdenes más recientes. |

Escenarios 1 (aceptar y preparar), 2 (rechazar), 3 (estado no permitido) y 4 (órdenes de otro comercio): prueba automática y prueba SQL. Ver `docs/HU21_informe_pruebas.md`.

## 3. Decisiones (el backlog no las define)

| Tema | Decisión | Por qué |
|---|---|---|
| Quién marca "Recogida" | El comercio, en las órdenes de recogida | El criterio solo reserva "En camino" y "Entregada" para el repartidor. |
| Fecha de "completada ese día" | `orden.actualizado_en`, que ahora cambia con cada estado (trigger) | La columna existía pero nada la actualizaba. |
| "Hoy" | Fecha de Colombia | `current_date` va en UTC. |
| "Pedidos activos" | Todo lo que no es recogida, entregada ni rechazada | Es lo que aún no termina. |
| Avisos | Triggers en la base, no llamadas desde la app | Se crean con cualquier cambio y en la misma transacción. La política de `notificacion` solo deja insertar al administrador, por eso son `security definer`. |
| Datos del cliente | Solo su nombre | El comercio lo necesita para entregar el pedido; no se muestran correo ni teléfono. La dirección de entrega es para el repartidor. |
| Home | 3 órdenes recientes; "Ver todas" y la pestaña "Orden" abren la lista | Reutiliza el diseño que ya tenía el Home. |
| Lista | Se relee al volver del detalle y con "Actualizar" | Evita mostrar un estado viejo. |

## 4. Archivos

### Creados

| Archivo | Qué hace |
|---|---|
| `docs/sql/sprint3_hu21.sql` | Fecha del cambio, aviso al comercio de cada orden nueva, `cambiar_estado_orden()`, `ordenes_de_mi_comercio()` y `resumen_ordenes_comercio()`. Idempotente. |
| `docs/sql/pruebas_hu21_ordenes.sql` | Pruebas de avisos, aislamiento entre comercios, paginado, cada salto prohibido, el camino completo, rechazo, cifras y permisos. Termina en `ROLLBACK`. |
| `lib/features/orders/domain/transiciones_orden.dart` | Reglas de cambio de estado, puras. |
| `lib/features/orders/domain/entities/orden_comercio.dart` | Orden vista por el comercio, sus productos y las cifras. |
| `lib/features/orders/domain/repository/ordenes_comercio_repository.dart`, `.../usecases/ordenes_comercio_usecases.dart` | Contrato y 3 casos de uso, todos desde el comercio aprobado. |
| `lib/features/orders/data/source/supabase_ordenes_comercio_data_source.dart`, `.../repository/ordenes_comercio_repository_impl.dart` | Datos de Supabase. |
| `lib/features/orders/presentation/bloc/orden_comercio_bloc.dart`, `resumen_ordenes_bloc.dart` | Detalle y Home. |
| `lib/features/orders/presentation/pages/ordenes_comercio_page.dart`, `orden_comercio_detalle_page.dart`, `widgets/etiqueta_estado_orden.dart` | Pantallas. |
| `test/orders/ordenes_comercio_test.dart`, `ordenes_comercio_pantallas_test.dart`, `test/support/fakes_ordenes_comercio.dart` | Pruebas y dobles. |

### Modificados

| Archivo | Cambio |
|---|---|
| `lib/features/comercio/presentation/pages/comercio_home_screen.dart` | Cifras y órdenes reales con estados de carga, error y sin información. |
| `lib/features/comercio/presentation/widgets/comercio_widgets.dart` | `OrdenComercioCard` recibe la orden real; se eliminó el enum de ejemplo `EstadoOrdenComercio`. |
| `lib/features/home/presentation/pages/role_shell.dart`, `lib/app_router.dart`, `lib/core/routes/app_routes.dart` | Pestaña "Orden", 2 rutas y recarga al volver. |
| `lib/core/constants/supabase_tables.dart`, `lib/core/di/injector.dart` | Funciones, columnas y 8 registros (162 en total). |
| `test/navigation/perfiles_reales_test.dart` | Exigía la venta de ejemplo "$ 840.000"; la HU pide quitarla, así que ahora comprueba que no aparezca. |
| `test/di/injector_test.dart`, `test/support/pump_helpers.dart` | Registros y rutas de apoyo. |

## 5. Arquitectura

Presentación → caso de uso → contrato → repositorio → data source, dentro de `features/orders`. El dominio no importa Flutter ni Supabase. La app repite las reglas de estado para ofrecer solo lo permitido; la garantía real está en la base.

## 6. Cómo probarlo

Ver "Probar la gestión de órdenes del comercio (HU-21)" en el README.

## 7. Pendientes y limitaciones

- **SQL en Supabase:** `sprint3_hu21.sql` ya se ejecutó y `pruebas_hu21_ordenes.sql` dio sus 26 filas en `OK` (29 de noviembre de 2026). Las pruebas de Flutter usan dobles; la prueba en el dispositivo se hace con el [recorrido del Sprint 3](../README.md#recorrido-para-probar-el-sprint-3) del README.
- "En camino" y "Entregada" los marca el repartidor (HU-22, ya integrada): el comercio deja la orden con entrega en "Lista para recoger".
- El aviso de una orden nueva se ve al entrar a la app o al tocar la campana del Home del comercio (agregada al cierre del sprint). No hay push para el comercio; el push de la HU-23 es solo para el cliente.
- Al cierre del sprint la pestaña **Comunidad** del comercio quedó conectada a los reportes de la comunidad (HU-15).
