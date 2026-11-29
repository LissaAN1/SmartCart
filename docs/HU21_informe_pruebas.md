# Sprint 3 · HU-21 · Informe de pruebas y criterios de calidad

Rama `feat/hu21-ordenes-comercio`. Rutas relativas a la raíz del proyecto.

## 1. Comandos ejecutados y resultados

| Comando | Resultado |
|---|---|
| `flutter analyze` | Sin problemas |
| `flutter test --concurrency=1` | 1252 aprobadas, 0 fallidas (1093 de `develop` + 159 nuevas) |

**Supabase (29 de noviembre de 2026):** el equipo ejecutó `docs/sql/sprint3_hu21.sql` y `docs/sql/pruebas_hu21_ordenes.sql`; las 26 filas (A1 a J1) dieron `OK`. La prueba en el dispositivo se hace con el [recorrido del Sprint 3](../README.md#recorrido-para-probar-el-sprint-3) del README.

## 2. Escenarios del backlog y su verificación

| Escenario | Prueba automática | Prueba SQL |
|---|---|---|
| 1. Aceptar y preparar | Caso de uso, Bloc y detalle (camino completo hasta recogida) | C1, G1 |
| 2. Rechazar una orden | Detalle (con confirmación y cancelación) | D1, D2, G2 |
| 3. Estado no permitido | Las 128 combinaciones de tipo, origen y destino; caso de uso; el detalle solo ofrece el siguiente | B1–B3, C2–C6 |
| 4. Órdenes de otro comercio | Mensaje de la base en el detalle | A2, E1, E2, H1, I1–I3, J1 |
| Totales del Home | Caso de uso y Home | F1, F2 |
| Aviso de orden nueva y paginado | Caso de uso (20 + 5) | A1, A4 |

## 3. Pruebas implementadas (159 nuevas)

| Archivo | Pruebas | Qué comprueba |
|---|---|---|
| `test/orders/ordenes_comercio_test.dart` | 141 | Cada transición permitida y no permitida (128), reglas del repartidor y del rechazo, lectura de la fila de la base, casos de uso (permisos, totales, páginas) y los dos Blocs (errores, doble toque, recarga) |
| `test/orders/ordenes_comercio_pantallas_test.dart` | 17 | Home (cifras reales, sin datos de ejemplo, vacío, error, recarga al volver, accesos), lista (vacía, error, detalle) y detalle (los tres escenarios en pantalla); 320 px en las tres |
| `test/di/injector_test.dart` | 1 | Repositorio real, casos de uso únicos y Blocs de fábrica |

Cambió una prueba existente por el requisito: `test/navigation/perfiles_reales_test.dart` exigía la venta de ejemplo "$ 840.000" en el Home del comercio.

### Pruebas SQL (`docs/sql/pruebas_hu21_ordenes.sql`, 26)

A1 aviso por orden nueva; A2–A4 aislamiento, productos y páginas; B1–B3 saltos prohibidos; C1 camino completo y fecha del cambio; C2–C6 rechazo tardío y estados del repartidor; D1–D2 rechazo; E1–E2 orden ajena y escritura directa; F1–F2 ventas y pedidos activos; G1–G2 avisos al cliente; H1 otro comercio; I1–I3 cuenta sin comercio; J1 sin sesión.

## 4. Criterios de calidad del proyecto aplicados

El criterio de referencia es la tabla "Informe de criterios de calidad" del `README.md`.

| Criterio | Cómo se cumple | Evidencia |
|---|---|---|
| Clean Architecture | Reglas, entidades y casos de uso en `orders/domain`; Supabase solo en el data source | `grep` del README sobre `domain/` sin resultados |
| Service Locator (GetIt) | 8 registros en `injector.dart` (162 en total) | `test/di`; las comprobaciones del README sin hallazgos |
| BLoC | `OrdenComercioBloc` y `ResumenOrdenesBloc`; protección contra el doble toque; avisos con `AvisoUi` | Pruebas de Bloc |
| Reutilización | `OrdenComercioCard`, `TarjetaMetrica`, `TarjetaSuave`, `BotonPrimario`, `PaginatedListView`, `EstadoOrden`, `GetComercioAprobadoUseCase`, tabla `notificacion` | Revisión del código |
| Convenciones | Funciones y columnas en `core/constants`; rutas en `core/routes` | `grep` de `.rpc('` sin resultados |
| Diseño | Colores de `TemaRol` y `ColoresEstado`; sin desbordes en 320 px | `grep` de `Color(0x` sin resultados; pruebas de 320 px |
| Navegación | Pestaña "Orden", "Ver todas", detalle y regreso con recarga | Pruebas de pantalla |
| Manejo de errores | Mensajes en español, reintento y confirmación al rechazar | Pruebas de Bloc y pantalla |
| Paginado | Lista con la base común | Pruebas de caso de uso y lista |
| Seguridad e integridad | Solo el comercio dueño; transiciones validadas en la base con bloqueo de fila; tabla sin escritura directa | `pruebas_hu21_ordenes.sql` (26 filas en `OK`) |
| Pruebas y análisis | 159 pruebas nuevas; `flutter analyze` sin problemas | Sección 1 |

## 5. Pendientes y limitaciones

Ver la sección 7 de [HU21_informe_implementacion.md](HU21_informe_implementacion.md).
