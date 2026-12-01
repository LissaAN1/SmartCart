# Extras del prototipo

Informe de implementación. Rama: `feat/funcionalidades-prototipo`, creada desde `develop`. Rutas relativas a la raíz del proyecto.

## 1. Objetivo

El prototipo mostraba funcionalidades que ninguna historia de usuario cubría y que al principio dejamos fuera. Las construimos todas en una sola rama, con la misma estructura del resto del código: una carpeta por feature en `lib/features/` (dominio, datos y presentación), un script SQL idempotente con su prueba y pruebas automáticas.

## 2. Qué se construyó

No están en el Sprint Backlog 3. Les asignamos los identificadores **HU-29 a HU-36** (el backlog dice que una historia nueva toma el siguiente identificador libre y la HU-28 era la última): el chat es la HU-34, la propina la HU-35 y los Puntos Smart la HU-36, aunque comparten script. El estado de cada una está en el [README](../README.md#extras-del-sprint-3-hu-29-a-hu-36).

| HU | Extra | Feature | Script SQL | Prueba SQL |
|---|---|---|---|---|
| HU-29 | Incentivos configurables por el administrador | `gestion_incentivos` | `extras_incentivos_admin.sql` | `pruebas_extras_incentivos_admin.sql` |
| HU-30 | Quejas y reclamos | `quejas` | `extras_quejas.sql` | `pruebas_extras_quejas.sql` |
| HU-31 | Misiones del colaborador | `misiones` | `extras_misiones.sql` | `pruebas_extras_misiones.sql` |
| HU-32 | Ajustes de cuenta y del negocio, notificaciones y ayuda | `ajustes` | `extras_ajustes.sql` | `pruebas_extras_ajustes.sql` |
| HU-33 | Referir a un amigo | `referidos` | `extras_referidos.sql` | `pruebas_extras_referidos.sql` |
| HU-34, HU-35 y HU-36 | Chat de la entrega, propina y Puntos Smart del repartidor | `chat_entrega`, `propinas` y cambios en `entregas` | `extras_repartidor.sql` | `pruebas_extras_repartidor.sql` |

## 3. Cómo se llega a cada una

Para no mover las pestañas de cada perfil, las entradas están en pantallas que ya existían:

- **Perfil de cada rol:** la sección "Cuenta y soporte" (`SeccionSoporte`) agrupa Ajustes, Referir a un amigo (colaborador), Ayuda y soporte y Quejas y reclamos.
- **Home del administrador:** tarjetas de Moderación, Incentivos y Quejas.
- **Home del colaborador:** la sección Misiones.
- **Ruta en curso del repartidor:** el botón "Chat con el cliente".
- **Detalle de la orden del cliente:** "Chat con el repartidor" mientras hay entrega en curso y "Dejar propina al repartidor" cuando la orden fue entregada.

## 4. Reglas y supuestos

| Tema | Decisión |
|---|---|
| Misiones | Productos de comercios aprobados sin precio o con precio de más de 7 días. La recompensa es la de la HU-16 (`puntos_para_reporte()`), así que no hay reglas nuevas. No se guarda nada: se calculan al consultar |
| Referidos | 25 puntos para quien invita y 10 para el amigo, una sola vez por amigo, sin usar el propio código. Suman al saldo y no al nivel, que sigue contando solo reportes validados |
| Chat | Mensajes de 1 a 300 caracteres entre el cliente y el repartidor de la orden, mientras no esté cerrada. La tabla no se lee directo: todo pasa por funciones que validan quién llama. No es en tiempo real |
| Propina | De $500 a $50.000, una vez por orden y solo cuando está entregada. No hay pago en la app: se registra, se avisa al repartidor y se suma en su resumen de hoy |
| Puntos Smart | 15 por entrega confirmada con el código, guardados en `perfil_repartidor.puntos_smart`. Todavía no se canjean |
| Notificaciones | Un disparador en `notificacion` descarta los avisos de quien los desactivó; así tampoco se envía el push |
| Contraseña | Se cambia con Supabase Auth (`updateUser`), con las mismas reglas del registro |

## 5. Verificación

- `flutter analyze`: sin errores ni advertencias nuevas.
- `flutter test --concurrency=1`: 1535 pruebas, todas aprobadas.
- Pendiente de nuestra parte: ejecutar los scripts 37 a 48 en Supabase (cada uno con su prueba, que termina en `ROLLBACK`) y probar los extras en Android.

## 6. Revisión posterior

Antes de dar los extras por buenos los revisamos otra vez, con el código y los scripts, sin Supabase ni dispositivo. Lo que comprobamos y lo que encontramos:

| Qué | Resultado |
|---|---|
| `flutter analyze` y `flutter test --concurrency=1` | Sin problemas; las 1535 pruebas pasan (1539 con la prueba de preguntas frecuentes que agregamos al revisar) |
| Arquitectura | Las cuatro comprobaciones del README dan limpio: `Supabase.instance` solo en el inyector, `sl<...>` solo en el inyector y el router, ningún `domain/` importa Flutter ni Supabase y nada se construye fuera del inyector |
| Seguridad de la base | Todas las funciones son `security definer` con `search_path` fijo, sin permiso para `anon` y con el rol comprobado (`es_administrador()` o `es_colaborador()`); las tablas nuevas tienen RLS y sin escritura directa; el chat y la propina validan que quien llama sea el cliente o el repartidor de la orden |
| Coherencia con lo anterior | Los puntos de referidos no suman al nivel (`resumen_puntos()` solo cuenta los reportes validados); las misiones usan `puntos_para_reporte()`; `confirmar_entrega()` conserva el domicilio de la HU-20 |
| Pruebas existentes | Solo se les agregaron comprobaciones; no se quitó ninguna. Un `ensureVisible` pasó a `scrollUntilVisible` porque el perfil quedó más largo |

**Corregido al revisar:** las preguntas frecuentes generales mandaban al repartidor, al comercio y al administrador a "Perfil → Ajustes de cuenta", que esos perfiles no tienen, y al administrador a "Quejas y reclamos", que solo gestiona. Ahora cada perfil ve solo lo que puede hacer (`test/ajustes/preguntas_frecuentes_test.dart`).

**Pendiente o por decidir** (también en las limitaciones del README):

- Los scripts 37 a 48 ya se ejecutaron en Supabase con todas sus pruebas en `OK`, y los extras se probaron en Android (30 de noviembre de 2026).
- Referidos sin tope de invitados: una persona puede crear cuentas nuevas para ganar los 25 puntos.
- Apagar los avisos descarta todas las notificaciones del cliente, también los cambios de estado de sus órdenes.
- El repartidor y el administrador no pueden cambiar su contraseña ni sus datos, y el cambio de contraseña no pide la actual.
- Tocar una misión no lleva el producto al reporte: hay que elegir el establecimiento y buscarlo.
- `mis_quejas()`, `quejas_admin()`, `incentivos_admin()` y `mis_referidos()` pasan el límite de la página sin acotarlo, a diferencia de las demás listas (que lo limitan a 51); y `misiones_colaborador()` calcula "más de 7 días" con la fecha del servidor (UTC) y no con la de Colombia.
- Si el mensaje del chat se envía pero falla la recarga posterior, la app muestra "No pudimos enviar el mensaje".
