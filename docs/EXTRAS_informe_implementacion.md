# Extras del prototipo

Informe de implementación. Rama: `feat/funcionalidades-prototipo`, creada desde `develop`. Rutas relativas a la raíz del proyecto.

## 1. Objetivo

El prototipo mostraba funcionalidades que ninguna historia de usuario cubría y que al principio dejamos fuera. Las construimos todas en una sola rama, con la misma estructura del resto del código: una carpeta por feature en `lib/features/` (dominio, datos y presentación), un script SQL idempotente con su prueba y pruebas automáticas.

## 2. Qué se construyó

| Extra | Feature | Script SQL | Prueba SQL |
|---|---|---|---|
| Incentivos configurables por el administrador | `gestion_incentivos` | `extras_incentivos_admin.sql` | `pruebas_extras_incentivos_admin.sql` |
| Quejas y reclamos | `quejas` | `extras_quejas.sql` | `pruebas_extras_quejas.sql` |
| Misiones del colaborador | `misiones` | `extras_misiones.sql` | `pruebas_extras_misiones.sql` |
| Ajustes de cuenta y del negocio, notificaciones y ayuda | `ajustes` | `extras_ajustes.sql` | `pruebas_extras_ajustes.sql` |
| Referir a un amigo | `referidos` | `extras_referidos.sql` | `pruebas_extras_referidos.sql` |
| Chat de la entrega, propina y Puntos Smart del repartidor | `chat_entrega`, `propinas` y cambios en `entregas` | `extras_repartidor.sql` | `pruebas_extras_repartidor.sql` |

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
