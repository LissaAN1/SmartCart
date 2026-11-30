# Sprint 3 · HU-22 · Entregas con repartidor

Informe de implementación. Rama: `feat/hu22-entregas-repartidor`, creada desde `develop` (necesita las órdenes de la HU-20 y el seguimiento de la HU-23). Rutas relativas a la raíz del proyecto. El diseño sigue las pantallas 7 ("Inicio"), 8 ("Ruta y recogida"), 9 ("Confirmar entrega") y 10 ("Entrega completada") del prototipo del repartidor en Visily.

## 1. Objetivo

> Como repartidor, quiero aceptar solicitudes de entrega y llevar los pedidos para cumplir las órdenes de los clientes. (Sprint Backlog 3, HU-22.)

Precondición del backlog: debe haber órdenes con entrega en estado "Lista para recoger" (las deja así el comercio en la HU-21).

## 2. Alcance implementado

| Criterio de aceptación | Estado | Cómo se cumple |
|---|---|---|
| El repartidor activa o desactiva su disponibilidad | Implementado | El interruptor del Home (HU-08) ya guardaba la disponibilidad; ahora, desconectado, no ve ni acepta pedidos ("Activa tu disponibilidad…"), y al activarse la lista se carga. La base lo exige también (`es_repartidor_disponible()`). |
| Ve las solicitudes de entrega disponibles y acepta una | Implementado | "Pedidos Disponibles" en el Home, con comercio, número, tarifa, origen, destino, distancia y tiempo estimado. **Aceptar Pedido** asigna la orden y abre "Ruta en curso". |
| Una solicitud solo la puede aceptar un repartidor | Implementado | `aceptar_entrega()` solo toma la orden si sigue sin repartidor (un `UPDATE … where id_repartidor is null`): si dos aceptan a la vez, el segundo recibe "Esta solicitud ya no está disponible" y la lista se recarga (escenario 2). |
| Ve los establecimientos y la ruta en el mapa | Implementado | "Ruta en curso" muestra el mapa (componente de la HU-19) con el comercio, el cliente y la línea del trayecto, la próxima parada con distancia y minutos, el estado del viaje y el detalle de las paradas con **Llamar**. |
| Al confirmar la recogida pasa a "En camino"; al confirmar la entrega queda entregada | Implementado | **Confirmar recogida** → `en_camino`. **Confirmar entrega** pide el código de 4 dígitos que el cliente ve en su Detalle de orden → `entregada` y "¡Entrega completada!" con la ganancia del viaje (escenario 3). El cliente recibe ambos avisos por el trigger de la HU-23 y luego confirma la recepción. |
| La lista de solicitudes se carga por páginas | Implementado | `PaginatedBloc<SolicitudEntrega>` + `solicitudes_entrega()` con límite y desplazamiento. |

Los tres escenarios tienen prueba automática en la app (`test/entregas/`) y en la base (`pruebas_hu22_politicas.sql`: B3, E1 y D2).

## 3. Decisiones (el backlog no las define)

| Tema | Decisión | Por qué |
|---|---|---|
| Domicilio (lo que gana el repartidor) | $3.000 de base + $800 por km entre comercio y cliente, redondeado a la centena (`tarifa_entrega()`). Desde el cierre del sprint lo fija la HU-20 al confirmar la compra: el cliente lo ve y lo acepta, queda en `orden.tarifa_entrega`, lo paga al recibir y el repartidor lo cobra. | Al principio era una tarifa estimada que nadie pagaba. Con el domicilio contraentrega la cifra que ve el repartidor es real y coincide con la que ve el cliente. La fórmula vive en una sola función SQL. |
| Entregas a la vez | Una por repartidor. | El flujo del diseño es una ruta en curso; evita que acapare pedidos. |
| Código de entrega | 4 dígitos al azar al aceptar, en la tabla `entrega_codigo` sin acceso directo. El cliente lo ve en su Detalle de orden ("Código para el repartidor"). | El diseño de "Confirmar entrega" pide un código; así nadie marca entregado sin el cliente. Va aparte de `orden` porque el repartidor puede leer su orden y no debe ver el código. |
| Quién avisa al cliente | Nadie nuevo: el trigger de la HU-23 avisa en cada cambio de estado ("va en camino", "fue entregada") y envía el push. | Evita duplicar avisos. |
| Minutos estimados | Distancia en línea recta a 20 km/h. | No hay servicio de rutas; es una estimación honesta y sin llaves. |
| Datos de ejemplo del Home | Se quitaron (ganancias, pedidos, "Tip de ganancias", "tarifa dinámica"). El resumen ahora es real: entregas, km y calificación de hoy. | Eran datos falsos. |
| Con la HU-21 | El comercio lleva la orden hasta "Lista para recoger"; el repartidor, de ahí en adelante, con funciones propias. | No se pisan. |

**Diferencia con el Sprint Backlog.** El criterio de aceptación dice que no se muestran ganancias ni tarifas porque SmartCart no define comisiones ni tarifas de entrega. Primero mostramos una tarifa estimada que seguía el prototipo, pero nadie la pagaba. Al cerrar el sprint decidimos definirla: el domicilio contraentrega de la fila de arriba. El repartidor ve "DOMICILIO" en cada pedido y "Cobrar al cliente" (productos más domicilio) en la ruta. Al terminar ve "Domicilio (tu ganancia)" y "Cobrado al cliente". Es un cambio de alcance consciente y lo dejamos documentado aquí y en el README.

**Fuera de alcance de la HU-22:** "Chat" con el cliente, "Editar" paradas, "+15 Puntos Smart" y "Propina del cliente" del prototipo (no son criterios de la HU-22). Después del cierre del sprint se construyeron como extras: el chat (HU-34), la propina (HU-35) y los Puntos Smart (HU-36); ver [docs/EXTRAS_informe_implementacion.md](EXTRAS_informe_implementacion.md). "Editar" paradas sigue sin hacerse.

## 4. Archivos

### Creados

| Archivo | Qué hace |
|---|---|
| `docs/sql/sprint3_hu22.sql` | Columnas de la entrega en `orden`, `entrega_codigo`, política del repartidor, `solicitudes_entrega()`, `aceptar_entrega()`, `entrega_en_curso()`, `confirmar_recogida_entrega()`, `confirmar_entrega()`, `resumen_repartidor_hoy()` y `codigo_entrega()`. Idempotente. |
| `docs/sql/pruebas_hu22_politicas.sql` | Pruebas en una transacción con `rollback`: disponibilidad, aceptar, uno solo acepta, una entrega a la vez, código, recoger, entregar, avisos al cliente, otro repartidor y sin sesión. |
| `lib/features/entregas/domain/` | Entidades (`SolicitudEntrega`, `EntregaEnCurso`, `EntregaFinalizada`, `ResumenRepartidor`), `EntregasReglas`, el contrato `EntregasRepository` y los casos de uso. |
| `lib/features/entregas/data/` | `SupabaseEntregasDataSource` y `EntregasRepositoryImpl`. |
| `lib/features/entregas/presentation/` | `PanelRepartidorBloc`, `RutaEntregaBloc`, `RepartidorBlocs`, `RutaEntregaPage` (con "¡Entrega completada!"), `ConfirmarEntregaPage` y los widgets. |
| `test/entregas/`, `test/support/fakes_entregas.dart` | Pruebas de reglas, casos de uso, Blocs y pantallas (incluye 320 px). |

### Modificados

| Archivo | Cambio |
|---|---|
| `lib/features/repartidor/presentation/pages/repartidor_home_screen.dart` | Resumen de hoy, entrega en curso y pedidos disponibles reales. |
| `lib/features/home/presentation/pages/role_shell.dart`, `lib/app_router.dart`, `lib/core/routes/app_routes.dart`, `lib/core/di/injector.dart` | Blocs del repartidor, pestaña **Ruta**, ruta `/repartidor/ruta` y registro de dependencias. |
| `lib/features/seguimiento/…` (HU-23) | El Detalle de orden del cliente muestra el código para el repartidor. |
| `lib/features/ubicacion/presentation/widgets/mapa_establecimientos.dart` | Parámetros opcionales para la línea del trayecto y el nombre del punto central. |
| `lib/core/constants/supabase_tables.dart` | Funciones y columnas de la HU-22. |
| `pubspec.yaml`, `android/app/src/main/AndroidManifest.xml` | `url_launcher` (ya venía como dependencia indirecta) y permiso para abrir el marcador. |
| `test/navigation/perfiles_reales_test.dart`, `test/di/injector_test.dart` | El Home ya no tiene la cifra de ejemplo "$ 38.400"; registro de la HU-22. |

## 5. Cómo ponerla en marcha

1. En Supabase → SQL Editor, ejecutar `docs/sql/sprint3_hu22.sql` (después de `sprint3_hu23.sql` y `sprint3_hu21.sql`). Antes debe estar `docs/sql/perfiles_reales.sql`, que crea `cambiar_disponibilidad()`: la usan el interruptor del Home y las pruebas B2 y B3 de `pruebas_hu22_politicas.sql`. Sin ella la prueba se detiene con "function public.cambiar_disponibilidad(boolean) does not exist" (nos pasó el 29 de noviembre de 2026).
2. Ejecutar `docs/sql/pruebas_hu22_politicas.sql`: todas las filas deben decir "OK". Necesita un comercio aprobado y tres usuarios que no sean dueños de un comercio. En nuestro Supabase, con `perfiles_reales.sql` ya ejecutado, dio las 18 filas (A1 a H1) en `OK` (29 de noviembre de 2026). Con el domicilio contraentrega se agregaron B2b (la solicitud muestra el domicilio aceptado) y B3b (aceptar no lo cambia): con `sprint3_hu20_hu25.sql`, `sprint3_hu23.sql` y este script vueltos a ejecutar, las 20 pruebas dieron `OK` (29 de noviembre de 2026).
3. `flutter pub get`.
4. Entrar con un repartidor aprobado y activar la disponibilidad.

### Probar con la HU-21
El comercio lleva la orden con entrega hasta **Lista para recoger** en su pestaña **Orden** (HU-21); desde ahí aparece en **Pedidos Disponibles** del repartidor. El cliente ve el código en **Mis órdenes → Detalle** cuando el repartidor la acepta.
