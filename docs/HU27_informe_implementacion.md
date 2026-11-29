# Sprint 3 · HU-27 · Moderación de reportes de precios

Informe de implementación. Rama: `feat/hu27-moderacion-reportes`, creada desde `develop`. Rutas relativas a la raíz del proyecto.

> **Actualización al cierre del Sprint 3 (30 de noviembre de 2026).** La pestaña **Reportes** del administrador también abre la bandeja de moderación (antes decía "Pantalla aún no disponible"). Ver el [recorrido del Sprint 3](../README.md#recorrido-para-probar-el-sprint-3).

## 1. Objetivo

> Como administrador, quiero revisar reportes de precios disputados o sospechosos, para mantener la calidad de la información de la plataforma. (Sprint Backlog 3, HU-27, 1 punto, Could.)

## 2. Alcance implementado

| Criterio de aceptación | Estado | Cómo se cumple |
|---|---|---|
| El administrador ve los reportes disputados o sospechosos | Implementado | `ModeracionPage` lista `reportes_a_moderar()`: los reportes de colaboradores que esperan confirmación (HU-15) y los de precio incorrecto de clientes (HU-13). |
| Puede validar o rechazar un reporte de colaborador y sancionar al colaborador si hay abuso; la sanción resta reputación | Implementado | `moderar_reporte()` con las acciones `validar`, `rechazar` y `sancionar`. Rechazar y sancionar piden el motivo. |
| Los reportes de precio incorrecto de los clientes aparecen en la misma bandeja y el administrador los marca como revisados | Implementado | Misma lista; `revisar_reporte_incorrecto()` los deja en estado `resuelto`. |
| La lista de reportes disputados se carga por páginas | Implementado | `PaginatedBloc` con `p_limite` y `p_desplazamiento`. |
| Si no hay reportes, se muestra "No hay información disponible" | Implementado | Mensaje de la lista vacía. |

Escenarios 1 (rechazar un reporte sospechoso) y 2 (sin información) tienen prueba automática y prueba SQL.

## 3. Cómo se aplica la reputación (HU-16)

| Acción | Efecto en el reporte | Efecto en la reputación |
|---|---|---|
| Validar | Pasa a validado, publica el precio con la fuente Comunidad y da los puntos | +1 (lo hace el trigger de la HU-15) |
| Rechazar | Pasa a rechazado con su motivo, marcado como falso | −5 (lo hace el trigger de la HU-15) |
| Sancionar | Pasa a rechazado con su motivo, sin marcarlo como falso | −10 |

Rechazar y sancionar son acciones separadas: así una sanción no resta dos veces. La reputación nunca baja de 0.

## 4. Supuestos que tomamos (el backlog no los define)

| Tema | Decisión | Por qué |
|---|---|---|
| Cuánto resta la sanción | 10 puntos de reputación (`ModeracionReglas.sancion` y `c_sancion` en SQL) | El backlog dice que "resta reputación" sin cifra. Es el doble de un reporte falso (5). |
| Qué es "revisado" | El reporte de precio incorrecto pasa a `resuelto` | Es el estado de la HU-13 que significa que ya se revisó. |
| Motivo | Entre 10 y 300 caracteres, igual que el rechazo de una solicitud (HU-24) | Reutiliza `AprobacionValidators` para que el mensaje sea el mismo. |
| Reportes de clientes | No cambian ningún precio | El backlog solo pide marcarlos como revisados. |
| Dónde se abre | El acceso rápido **Moderación** del Panel del administrador | Ya existía con el aviso "próximamente". |

## 5. Archivos

### Creados

| Archivo | Qué hace |
|---|---|
| `docs/sql/sprint3_hu27.sql` | `reportes_a_moderar()`, `moderar_reporte()` y `revisar_reporte_incorrecto()`, todas solo para el administrador. Idempotente. |
| `docs/sql/pruebas_hu27_politicas.sql` | Pruebas de la bandeja, cada decisión, la reputación, las reglas y los permisos. Termina en `ROLLBACK` y devuelve una tabla con los resultados. |
| `lib/features/moderacion/` | Feature nueva: `ReporteModeracion`, `TipoReporteModeracion`, `ModeracionReglas`, contrato `ModeracionRepository`, 3 casos de uso, `SupabaseModeracionDataSource`, `ModeracionRepositoryImpl`, `ModerarReporteBloc`, `ModeracionPage`, `ReporteModeracionCard` y el diálogo del motivo. |
| `test/moderacion/moderacion_test.dart`, `test/support/fakes_moderacion.dart` | Pruebas de las reglas, los casos de uso, el Bloc y la pantalla, con un repositorio en memoria. |

### Modificados

| Archivo | Cambio |
|---|---|
| `lib/core/constants/supabase_tables.dart` | Nombres de las funciones y de las columnas de la bandeja. |
| `lib/core/routes/app_routes.dart`, `lib/app_router.dart` | Ruta `adminModeracion` con sus Blocs. |
| `lib/core/di/injector.dart` | Registros nuevos: data source, repositorio, 3 casos de uso, `ModerarReporteBloc` y la lista paginada. |
| `lib/features/admin/presentation/pages/admin_home_screen.dart`, `lib/features/home/presentation/pages/role_shell.dart` | El acceso **Moderación** abre la bandeja; al volver se releen las cifras del panel. |
| `test/di/injector_test.dart` | Prueba de los registros nuevos. |

## 6. Arquitectura

Mismas capas que el resto del proyecto: la presentación pide casos de uso, los casos de uso hablan con el contrato `ModeracionRepository` y solo `SupabaseModeracionDataSource` conoce Supabase. El dominio no importa Flutter ni Supabase. Las reglas de reputación las aplica la base; `ModeracionReglas` es Dart puro. Todo se registra en `injector.dart` y solo `app_router.dart` pide dependencias con `sl<>`. El caso de uso comprueba que quien decide sea administrador para dar un mensaje claro; la garantía real está en la base.

## 7. Cómo ponerla en marcha

1. Ejecutar `docs/sql/sprint3_hu27.sql` en Supabase → SQL Editor (después de `sprint3_hu15_hu16.sql`).
2. Ejecutar `docs/sql/pruebas_hu27_politicas.sql`: debe devolver una tabla con todas las filas en `OK`.
3. Entrar como administrador, abrir **Moderación** y probar los dos escenarios.

## 8. Pendiente

- **Verificación:** `flutter test` pasa las 1352 pruebas (con `--concurrency=1`) y `flutter analyze` no reporta errores.
- **Base de datos:** el SQL ya se ejecutó en Supabase y `pruebas_hu27_politicas.sql` dio sus 26 filas en `OK` (29 de noviembre de 2026), incluidas la resta de 5 al rechazar y de 10 al sancionar.
- **Dispositivo:** la prueba en el dispositivo se hace con el [recorrido del Sprint 3](../README.md#recorrido-para-probar-el-sprint-3) del README.
