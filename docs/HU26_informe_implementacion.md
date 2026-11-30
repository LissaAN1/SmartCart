# Sprint 3 · HU-26 · Canje de puntos por incentivos

Informe de implementación. Rama: `feat/hu26-canje-puntos`, creada desde `develop`. Rutas relativas a la raíz del proyecto.

> **Actualización posterior.** Los incentivos ya no solo se cambian en la tabla `incentivo`: el administrador los crea, edita y desactiva desde la app (extra HU-29, [docs/EXTRAS_informe_implementacion.md](EXTRAS_informe_implementacion.md)). El canje descuenta del saldo, no del nivel, y también suman al saldo los puntos de referidos (HU-33).

## 1. Objetivo

> Como colaborador, quiero canjear mis puntos por incentivos, para recibir una recompensa por mis reportes de precios verificados. (Sprint Backlog 3, HU-26, 1 punto, Could.)

## 2. Alcance implementado

| Criterio de aceptación | Estado | Cómo se cumple |
|---|---|---|
| El colaborador ve la lista de incentivos con su costo en puntos, que viene de la base de datos | Implementado | `IncentivosPage` lista `incentivos_disponibles()` por páginas; cada tarjeta muestra el nombre, la descripción y el costo. |
| Al canjear, el sistema descuenta los puntos | Implementado | `canjear_incentivo()` baja `perfil_colaborador.puntos_saldo` y anota un movimiento de `-costo` de tipo `canje` en `movimiento_puntos`. |
| Si el saldo es insuficiente, el canje se rechaza | Implementado | El botón queda deshabilitado con "Te faltan N pts"; el caso de uso y la función SQL lo vuelven a comprobar y devuelven "Te faltan N puntos para canjear este incentivo." |
| El colaborador puede consultar su historial de canjes | Implementado | `MisCanjesPage` lista `mis_canjes()` por páginas. Se abre con el icono del reloj de la pantalla de incentivos. |
| El botón "Canjear" de la tarjeta de puntos del Home abre la lista de incentivos | Implementado | Se conectó el botón del Home del colaborador y el de **Mis puntos**; al volver se relee el perfil porque el saldo cambió. |

Escenarios 1 (canje exitoso) y 2 (saldo insuficiente) tienen prueba automática y prueba SQL.

## 3. Supuestos que tomamos (el backlog no los define)

| Tema | Decisión | Por qué |
|---|---|---|
| Incentivos | Cuatro de ejemplo: bono de $5.000 (100 pts), domicilio gratis (150), bono de $10.000 (200) y bono de $25.000 (500) | El backlog no dice cuáles ni cuánto cuestan. Están en la tabla `incentivo` y se cambian sin tocar la app. |
| Entrega del incentivo | El canje queda registrado; entregar el bono o el domicilio no pasa por la app | No hay comercios aliados ni cupones reales (están fuera del alcance del proyecto). |
| Nivel | El canje no lo baja | El nivel sale de los puntos **acumulados** por reportes validados, no del saldo (HU-16). |
| Confirmación | Se pide confirmar antes de canjear | Evita canjes por un toque accidental; los puntos no se devuelven. |
| Atomicidad | `canjear_incentivo()` bloquea la fila del colaborador con `for update` | Dos canjes al mismo tiempo no pueden dejar el saldo en negativo. |
| Incentivos desactivados | Se ocultan con la columna `activo` | Permite retirar uno sin borrar los canjes que ya se hicieron con él. |

## 4. Archivos

### Creados

| Archivo | Qué hace |
|---|---|
| `docs/sql/sprint3_hu26.sql` | Tablas `incentivo` y `canje` con RLS, los incentivos de ejemplo y las funciones `incentivos_disponibles()`, `canjear_incentivo()` y `mis_canjes()`. Idempotente. |
| `docs/sql/pruebas_hu26_politicas.sql` | Pruebas de la lista, el canje, el saldo insuficiente, el saldo exacto y los permisos. Termina en `ROLLBACK` y devuelve una tabla con los resultados. |
| `lib/features/canje/` | Feature nueva: `Incentivo`, `Canje`, `ResultadoCanje`, `CanjeReglas`, contrato `CanjeRepository`, 3 casos de uso, `SupabaseCanjeDataSource`, `CanjeRepositoryImpl`, `CanjearBloc`, `IncentivosPage`, `MisCanjesPage`, `IncentivoCard` y `CanjeItem`. |
| `test/canje/canje_test.dart`, `test/support/fakes_canje.dart` | Pruebas de las reglas, los casos de uso, el Bloc y las dos pantallas, con un repositorio en memoria. |

### Modificados

| Archivo | Cambio |
|---|---|
| `lib/core/constants/supabase_tables.dart` | Nombres de las funciones y de las columnas del canje. |
| `lib/core/routes/app_routes.dart`, `lib/app_router.dart` | Rutas `incentivos` y `misCanjes` con sus Blocs. |
| `lib/core/di/injector.dart` | Registros nuevos: data source, repositorio, 3 casos de uso, `CanjearBloc` y las dos listas paginadas. |
| `lib/features/colaborador/presentation/pages/colaborador_home_screen.dart`, `lib/features/home/presentation/pages/role_shell.dart` | El botón "Canjear" del Home abre los incentivos. |
| `lib/features/puntos/presentation/pages/mis_puntos_page.dart` | El botón "Canjear" de **Mis puntos** abre los incentivos y, al volver, recarga. |
| `test/di/injector_test.dart` | Prueba de los registros nuevos. |

## 5. Arquitectura

Mismas capas que el resto del proyecto: la presentación pide casos de uso, los casos de uso hablan con el contrato `CanjeRepository` y solo `SupabaseCanjeDataSource` conoce Supabase. El dominio no importa Flutter ni Supabase. `CanjeReglas` es Dart puro. Todo se registra en `injector.dart` y solo `app_router.dart` pide dependencias con `sl<>`.

## 6. Cómo ponerla en marcha

1. Ejecutar `docs/sql/sprint3_hu26.sql` en Supabase → SQL Editor (después de `sprint3_hu15_hu16.sql`).
2. Ejecutar `docs/sql/pruebas_hu26_politicas.sql`: debe devolver una tabla con todas las filas en `OK`.
3. Entrar con un colaborador con puntos, tocar **Canjear** y probar los dos escenarios.

## 7. Pendiente

- **Verificación:** `flutter test` pasa las 1347 pruebas (con `--concurrency=1`) y `flutter analyze` no reporta errores.
- **Base de datos:** el SQL ya se ejecutó en Supabase y `pruebas_hu26_politicas.sql` dio sus 23 filas en `OK` (29 de noviembre de 2026).
- **Dispositivo:** la prueba en el dispositivo se hace con el [recorrido del Sprint 3](../README.md#recorrido-para-probar-el-sprint-3) del README.
