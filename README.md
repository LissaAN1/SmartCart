# SmartCart

> Compara menos, decide mejor y compra de forma inteligente.

Este es nuestro proyecto del curso **Aplicaciones Móviles** (Universidad Icesi, 2026-2). Es una app móvil hecha con **Flutter** y **Supabase**. Lo desarrollamos en tres sprints, entre el 13 de octubre y el 30 de noviembre de 2026. Este README cuenta qué construimos y en qué estado quedó cada historia de usuario. También explica cómo instalar el proyecto y da un recorrido para probar los sprints 2 y 3 en un teléfono Android.

**Contenido**

1. [¿Qué es SmartCart?](#qué-es-smartcart)
2. [Funcionalidades principales](#funcionalidades-principales)
3. [Roles](#roles)
4. [Tecnologías](#tecnologías)
5. [Arquitectura y estructura](#arquitectura-y-estructura)
6. [Instalación y ejecución](#instalación-y-ejecución)
7. [Configuración de Supabase](#configuración-de-supabase)
8. [Cuentas de prueba](#cuentas-de-prueba)
9. [Lo que construimos en los tres sprints](#lo-que-construimos-en-los-tres-sprints)
10. [Estado final de las historias de usuario](#estado-final-de-las-historias-de-usuario)
11. [Cómo navegar la app](#cómo-navegar-la-app)
12. [Recorrido para probar el Sprint 2](#recorrido-para-probar-el-sprint-2)
13. [Recorrido para probar el Sprint 3](#recorrido-para-probar-el-sprint-3)
14. [Pruebas y validaciones](#pruebas-y-validaciones)
15. [Informe de criterios de calidad](#informe-de-criterios-de-calidad)
16. [Limitaciones conocidas y pendientes](#limitaciones-conocidas-y-pendientes)
17. [Extras del prototipo](#extras-del-prototipo)
18. [Trabajo futuro: fuentes de precios legales](#trabajo-futuro-fuentes-de-precios-legales)
19. [Pendientes de probar en Android](#pendientes-de-probar-en-android)
20. [Equipo](#equipo)

## ¿Qué es SmartCart?

SmartCart sirve para comprar en supermercados de forma más inteligente. El cliente arma su carrito y SmartCart lo compara entre comercios teniendo en cuenta el precio, la disponibilidad, las promociones, la calificación y la distancia. No busca solo el producto más barato: busca la **combinación de compra que más le conviene**. Con esa combinación el cliente genera sus órdenes. Después, el comercio las prepara, el repartidor las entrega y el cliente les hace seguimiento.

### Problema que resuelve

- Para comparar precios hay que revisar varios supermercados, apps o páginas.
- El mejor precio de un producto no siempre es la mejor opción para toda la compra.
- Los precios publicados en internet suelen estar desactualizados, sobre todo los de las tiendas de barrio y los fruver.
- Los comercios pequeños tienen poca visibilidad frente a las cadenas.

### Objetivo del proyecto

Queríamos que una persona pudiera pasar de buscar productos a recibir su compra sin salir de la app. Para eso la app compara el carrito completo entre comercios, genera las órdenes y deja que los comercios, los repartidores y la comunidad participen en el proceso. Cada sprint tuvo su propio objetivo:

| Sprint | Fechas | Objetivo |
|---|---|---|
| 1 | 13 oct – 1 nov | Que cualquier persona cree su cuenta con un perfil, inicie sesión y llegue al resumen de ese perfil (los cinco perfiles) |
| 2 | 2 – 17 nov | Que los comercios independientes se registren, los aprueben y publiquen su catálogo; que el cliente busque productos y vea cada precio con su fuente y su confianza; y que los colaboradores reporten precios con foto |
| 3 | 18 – 30 nov | Que el cliente compare su carrito completo entre comercios y genere órdenes; que comercios y repartidores completen la entrega; que los reportes de la comunidad se validen y den puntos; y que el panel del administrador muestre estadísticas reales |

### Alternativas de compra

| Criterio | Qué hace |
|---|---|
| Ahorro | Compra cada producto donde sea más barato |
| Calidad/precio | Combina el precio con la calificación del comercio |
| Comodidad | Concentra la compra en el menor número de establecimientos |

### Fuentes de información

| Fuente | Descripción | Estado en el proyecto |
|---|---|---|
| Comercios registrados | Administran sus propios productos, precios y promociones | Implementada (HU-10 y HU-11) |
| Comunidad colaboradora | Personas que visitan tiendas, reportan precios y ganan puntos | Implementada (HU-14, HU-15 y HU-16) |
| Cadenas | Catálogo y precios por API o integración autorizada | No implementada: las cadenas no tienen una API pública de precios (ver [trabajo futuro](#trabajo-futuro-fuentes-de-precios-legales)) |

Cada precio se muestra con su fuente, la fecha en que se actualizó y su nivel de confianza.

## Funcionalidades principales

| Perfil | Qué puede hacer en la app |
|---|---|
| Todos | Registrarse eligiendo un perfil, iniciar y cerrar sesión, recuperar la sesión guardada y ver el resumen de su perfil |
| Cliente | Buscar productos por nombre, marca o código de barras; ver el precio en cada comercio con su fuente, fecha y confianza; reportar un precio incorrecto; ver las ofertas reales cerca de él, por categoría; armar el carrito y guardar favoritos; configurar su ubicación y su radio en un mapa; comparar el carrito completo con tres criterios; confirmar la compra con recogida o entrega (con el domicilio contraentrega a la vista); seguir sus órdenes; confirmar la recogida o la recepción, y calificar al comercio y al repartidor; dejar propina al repartidor y chatear con él durante la entrega; editar sus datos, cambiar su contraseña y apagar o encender sus avisos; consultar la ayuda y enviar quejas (extras HU-30, HU-32, HU-34 y HU-35) |
| Colaborador | Activar el modo desde el perfil del cliente, reportar precios con foto estando en el local, ver el estado y el motivo de cada reporte, confirmar los reportes dudosos de otros, ganar puntos, subir de nivel, ver su reputación y canjear puntos por incentivos; ver sus misiones, invitar amigos con su código para ganar puntos y editar sus datos y su contraseña (extras HU-31, HU-32 y HU-33) |
| Comercio | Registrar su establecimiento, gestionar el catálogo (también con CSV), poner precios, disponibilidad y promociones, confirmar o corregir los reportes de la comunidad y gestionar sus órdenes, con las ventas y los pedidos del día en el Home; editar el nombre, la dirección y el horario de su negocio (extra HU-32) |
| Repartidor | Registrarse, activar su disponibilidad, aceptar solicitudes de entrega, ver la ruta en el mapa y confirmar la recogida y la entrega con el código del cliente; chatear con el cliente, recibir propinas y ganar 15 Puntos Smart por entrega (extras HU-34, HU-35 y HU-36) |
| Administrador | Aprobar o rechazar comercios y repartidores, ver las estadísticas reales de la plataforma y moderar los reportes de precios disputados o sospechosos; configurar los incentivos que se canjean y gestionar las quejas de los usuarios (extras HU-29 y HU-30) |

## Roles

| Rol | Qué hace |
|---|---|
| Cliente | Arma el carrito, compara alternativas, genera órdenes (recogida o entrega), les hace seguimiento y califica |
| Colaborador | Reporta y confirma precios en tiendas; gana puntos, niveles y reputación, y los canjea |
| Comercio | Registra su establecimiento, sus productos, precios y promociones; gestiona sus órdenes |
| Repartidor | Acepta solicitudes de entrega, recoge y entrega pedidos |
| Administrador | Aprueba comercios y repartidores, supervisa la plataforma y modera los reportes |

Una misma cuenta puede tener los perfiles Cliente y Colaborador.

**El administrador lo creamos nosotros.** Nadie puede registrarse como administrador desde la app. En el registro esa opción aparece deshabilitada y la política de seguridad de Supabase rechaza ese rol aunque alguien intente enviarlo. Esa cuenta la insertamos a mano en la base de datos (ver [Cómo asignamos un administrador](#configuración-de-supabase)).

## Tecnologías

| Tecnología | Uso |
|---|---|
| Flutter / Dart | App multiplataforma (Android, iOS, Web y Windows en este repositorio) |
| Supabase (PostgreSQL, GoTrue, Storage y Edge Functions) | Base de datos con RLS, autenticación, fotos y la función que envía los push |
| supabase_flutter | Cliente de Supabase |
| flutter_bloc | Gestión de estado con BLoC |
| get_it | Localizador de servicios (Service Locator) para la inyección de dependencias |
| file_picker | Selector de archivos para el CSV del catálogo (HU-10) y la foto del producto (HU-11) |
| geolocator | GPS: el colaborador en el local (HU-14), la ubicación del comercio y la del cliente (HU-19) |
| image_picker, permission_handler | Foto de la etiqueta con la cámara y sus permisos (HU-14) |
| mobile_scanner | Escáner de códigos de barras: reporte de precio (HU-14) y búsqueda (HU-12); solo Android, iOS y web |
| flutter_map, latlong2 | Mapa de OpenStreetMap (sin llave) con el radio y los comercios cercanos (HU-19), y la ruta del repartidor (HU-22) |
| geocoding | Convierte la dirección escrita por el cliente en coordenadas (HU-19); solo Android e iOS |
| firebase_core, firebase_messaging | Notificaciones push cuando cambia el estado de una orden (HU-23) |
| url_launcher | Abrir el marcador del teléfono desde la ruta del repartidor (HU-22) |
| flutter_dotenv | Variables de entorno desde `.env` |

## Arquitectura y estructura

Organizamos el código por **feature** y, dentro de cada una, por capas de **Clean Architecture** (presentación, dominio y datos). Seguimos las mismas reglas de los laboratorios 5 y 6:

- **Presentación** (pantallas y Blocs): el Bloc hace una sola llamada a un caso de uso y convierte el resultado en estado. Ninguna pantalla toca Supabase.
- **Dominio**: los casos de uso deciden el orden de las operaciones y trabajan contra contratos (por ejemplo, `AuthRepository` y `ProfileRepository`). Las reglas de negocio (confianza, alternativas, transiciones de las órdenes, puntos y niveles, moderación) son Dart puro y no importan Flutter, Supabase ni la capa de datos.
- **Datos**: solo los `Supabase*DataSource` usan el SDK. Traducen los errores de Supabase a mensajes en español.
- **Dependencias**: cada clase recibe lo que necesita por el constructor. Quien arma todo es `core/di/injector.dart` (GetIt), el único archivo que conoce las clases concretas; `app_router.dart` es el único que pide dependencias con `sl<...>()`.
- **Base de datos**: las reglas que no deben depender de que la app se porte bien están en la base. Ahí van las políticas RLS por rol, la revisión de los reportes, los puntos, las transiciones de estado de las órdenes, la asignación de una entrega a un solo repartidor y el canje atómico de puntos. Todo eso vive en funciones y triggers de PostgreSQL.

```text
lib/
├── main.dart                      carga .env, inicia Supabase y registra las dependencias
├── app.dart                       MaterialApp (ruta inicial y router)
├── app_router.dart                resuelve cada ruta y pide cada Bloc al localizador
├── components/                    widgets compartidos de login y registro
├── core/
│   ├── constants/                 tablas, columnas y funciones de Supabase, rutas de imágenes
│   ├── di/injector.dart           localizador de servicios (GetIt)
│   ├── domain/                    los 5 perfiles y el estado de aprobación (sin Flutter ni Supabase)
│   ├── pagination/                base de paginado (PageRequest, PagedResult, PaginatedBloc)
│   ├── routes/                    nombres de ruta y atajos de navegación
│   ├── ui/                        PaginatedListView, avisos y el kit visual por perfil (TemaRol, botones, tarjetas)
│   └── utils/
└── features/
    ├── auth/ login/ register/ session/   Sprint 1: registro, inicio de sesión y sesión
    ├── onboarding/ profile_selection/    bienvenida y "Selecciona tu perfil"
    ├── home/                      RolShell: Home y Perfil del perfil activo
    ├── admin | cliente | colaborador | comercio | repartidor   pantallas de cada perfil
    ├── catalog/                   HU-10: catálogo del comercio
    ├── prices/                    HU-11: precios, disponibilidad, promociones e historial
    ├── busqueda/                  HU-12: búsqueda del cliente y escáner
    ├── confianza/                 HU-13: confianza del precio y reporte de precio incorrecto
    ├── reportes/                  HU-14: reporte de precio; HU-15: validación y confirmación
    ├── puntos/                    HU-16: puntos, nivel, reputación e historial
    ├── canje/                     HU-26: incentivos y canje de puntos
    ├── ubicacion/                 HU-14: GPS y distancia; HU-19: ubicación y radio del cliente y el mapa
    ├── aprobaciones/              HU-24: solicitudes pendientes y decisión del administrador
    ├── notificaciones/            HU-24: avisos dentro de la app (los reutilizan HU-15, HU-21, HU-22 y HU-23)
    ├── cart/ favoritos/ explorar/ HU-17: carrito, favoritos y exploración
    ├── comparacion/               HU-18: precios del carrito y alternativas según el criterio
    ├── orders/                    HU-20: confirmar la compra; HU-21: órdenes del comercio
    ├── entregas/                  HU-22: solicitudes, ruta y entrega del repartidor; HU-36: Puntos Smart por entrega
    ├── seguimiento/               HU-23: seguimiento de las órdenes y notificaciones push
    ├── calificaciones/            HU-25: calificar al comercio y al repartidor
    ├── estadisticas/              HU-28: cifras reales del panel del administrador
    ├── ofertas/                   cierre: promociones reales del Home y la pestaña Ofertas del cliente
    ├── moderacion/                HU-27: bandeja de reportes del administrador
    ├── gestion_incentivos/        HU-29: el administrador configura los incentivos canjeables
    ├── quejas/                    HU-30: quejas y reclamos de los usuarios y su gestión por el administrador
    ├── misiones/                  HU-31: productos que necesitan un reporte de precio, con su recompensa en puntos
    ├── ajustes/                   HU-32: ajustes de cuenta y del negocio, avisos y ayuda
    ├── referidos/                 HU-33: el colaborador invita amigos con su código y gana puntos
    ├── chat_entrega/              HU-34: chat entre el cliente y el repartidor de una entrega
    └── propinas/                  HU-35: propina que el cliente deja al repartidor
```

Además, `docs/sql/` tiene los scripts de la base, `supabase/functions/enviar-push/` tiene la Edge Function de los push (HU-23) y `docs/` tiene los informes de implementación y de pruebas de cada historia. La carpeta `lib/features/notifications/` está vacía; los avisos viven en `notificaciones/`.

### Flujo de autenticación

1. Pantallas 1 y 2 de bienvenida → **Selección de perfil**. La selección se abre encima de la bienvenida, por eso tiene flecha para volver.
2. El perfil elegido abre el **Login** (una sola pantalla; cambian el color, el ícono y el lema). Desde ahí, "Regístrate aquí" abre el **Registro** común, que preselecciona ese perfil.
3. Tras autenticarse, `SignInUseCase` comprueba en `usuario_rol` que la cuenta tenga el perfil elegido; si no, cierra la sesión y lo explica.
4. Se entra al **Home** del perfil (`RolShell`). *Cerrar sesión* en el Perfil llama a `SignOutUseCase`, borra el historial de pantallas y vuelve a la primera pantalla de la app.
5. Supabase guarda la sesión en el dispositivo. Al abrir la app, `SessionBloc` la recupera.

## Instalación y ejecución

### Requisitos previos

- **Flutter 3.44.8 / Dart 3.12.2**: son las versiones con las que desarrollamos y comprobamos el proyecto. El `pubspec.yaml` exige Dart `>=3.4.0 <4.0.0`.
- Git y un proyecto de Supabase (ver [Configuración de Supabase](#configuración-de-supabase)).
- Según la plataforma:
  - **Android** (la plataforma en la que se prueba la app): Android Studio con el SDK y las licencias aceptadas (`flutter doctor --android-licenses`). El proyecto usa el SDK 36; por eso `permission_handler` se queda en la versión 12.
  - **Windows**: Visual Studio con la carga de trabajo "Desarrollo para el escritorio con C++" y el *Modo de desarrollador* activado (los plugins necesitan enlaces simbólicos). En Windows no hay cámara, escáner, geocodificador ni push.
  - **Linux**: `clang cmake ninja-build pkg-config libgtk-3-dev`.
  - **Web**: Chrome.

Se puede comprobar el entorno con `flutter doctor`.

### Variables de entorno

La app lee `SUPABASE_URL` y `SUPABASE_ANON_KEY` de un archivo `.env` en la raíz (declarado como asset en el `pubspec.yaml` y cargado en `main.dart`). El `.env` está en `.gitignore`; la plantilla es `.env.example`.

**Windows (PowerShell)**

```powershell
Copy-Item .env.example .env
notepad .env
```

**Linux**

```bash
cp .env.example .env
nano .env
```

Hay que reemplazar los valores con los del proyecto propio (en el panel de Supabase: *Project Settings → API*):

```text
SUPABASE_URL=https://TU-PROYECTO.supabase.co
SUPABASE_ANON_KEY=TU_LLAVE_PUBLICA_ANON
```

> Usamos solo la llave pública (`anon` / *publishable*). **Nunca** hay que poner la `service_role`: el `.env` se empaqueta dentro de la app y cualquiera que la descomprima puede leerlo. La llave pública no protege los datos; lo hacen las políticas RLS.

### Dependencias y ejecución

```powershell
flutter pub get
```

(el mismo comando en Linux). Si cambiamos de rama o de versión de Flutter y algo no resuelve, usamos `flutter clean` y luego `flutter pub get`.

**Windows (PowerShell)**

```powershell
flutter devices            # lista dispositivos y emuladores
flutter run -d <id>        # Android: emulador o teléfono con depuración USB
flutter run -d windows     # escritorio
flutter run -d chrome      # navegador
```

**Linux**

El repositorio no trae la carpeta `linux/`. Se genera una vez (no toca `lib/` ni los demás archivos):

```bash
flutter create --platforms=linux .
flutter run -d linux       # escritorio
flutter run -d <id>        # Android
```

Para generar un APK de depuración: `flutter build apk --debug` (queda en `build/app/outputs/flutter-apk/`).

## Configuración de Supabase

El repositorio **no incluye** un `schema.sql` completo ni migraciones. Las tablas base del Sprint 1 las creamos desde el panel de Supabase y las de los sprints 2 y 3 están en los scripts de `docs/sql/`. La autenticación usa estas tablas y columnas (las verificamos contra `information_schema` de nuestro proyecto):

| Tabla | Columnas que usa la app |
|---|---|
| `usuario` | `id_usuario` (= `auth.users.id`), `nombre`, `correo`, `telefono`, `calificacion_promedio`, `total_calificaciones` |
| `rol` | `id_rol`, `codigo` (`cliente`, `colaborador`, `comercio`, `repartidor`, `administrador`) |
| `usuario_rol` | `id_usuario`, `id_rol` |
| `perfil_colaborador` | `id_usuario`, `puntos_saldo` (0), `nivel` (1), `reputacion` (0) |

**Qué necesita el proyecto para que el registro y el login funcionen**

1. *Authentication → Providers → Email* habilitado y **"Confirm email" desactivado**. Con la confirmación activa, Supabase crea la cuenta sin sesión y las políticas no dejan guardar el perfil; la app lo detecta y lo avisa.
2. La tabla `rol` con las cinco filas y los códigos de la tabla anterior.
3. Políticas RLS (las que ya tiene nuestro proyecto): `usuario` (insert/select/update propios), `usuario_rol` (select propio e insert propio **excluyendo** el rol `administrador`), `rol` (select para todos) y `perfil_colaborador` (insert propio con valores iniciales 0/1/0).
4. Las columnas `NOT NULL` de `usuario` que la app no envía (`estado`, `total_calificaciones`, `fecha_registro`) y `usuario_rol.fecha_asignacion` deben tener un valor por defecto. Para comprobarlo, en el *SQL Editor*:

```sql
select table_name, column_name, column_default
from information_schema.columns
where table_schema = 'public'
  and table_name in ('usuario', 'usuario_rol')
  and is_nullable = 'NO'
order by table_name, ordinal_position;
```

Si alguna sale con `column_default` vacío, el registro falla con un error de "no nulo" (se ve en la consola de depuración con el nombre `smartcart.auth`).

**Cómo asignamos un administrador.** La app no puede hacerlo (la política lo impide y la pantalla de registro lo deshabilita). Lo insertamos a mano desde el *SQL Editor* de Supabase, por ejemplo:

```sql
insert into usuario_rol (id_usuario, id_rol)
select '<uuid-del-usuario>', id_rol from rol where codigo = 'administrador';
```

Para ver quién tiene qué perfil usamos esta consulta:

```sql
select u.correo, u.nombre,
       coalesce(string_agg(r.codigo, ', '), '(sin perfil)') as perfiles
from usuario u
left join usuario_rol ur on ur.id_usuario = u.id_usuario
left join rol r on r.id_rol = ur.id_rol
group by u.correo, u.nombre
order by u.correo;
```

### Scripts de la base (sprints 2 y 3)

Los scripts están en `docs/sql/` y son idempotentes (se pueden volver a ejecutar). Se ejecutan en el *SQL Editor* de Supabase **en este orden**. Los `pruebas_*` son opcionales: comprueban las políticas y las funciones, devuelven una tabla de resultados y terminan en `ROLLBACK`, así que no dejan datos. La última columna dice qué resultado registramos en nuestro proyecto de Supabase.

| Orden | Script | Qué crea | Resultado en nuestro Supabase |
|---|---|---|---|
| 1 | `sprint2_hu06_07_08.sql` | `perfil_repartidor` y `comercio` con sus políticas | Ejecutado |
| 2 | `sprint2_hu24.sql` | `es_administrador()`, `notificacion` y `decidir_solicitud()` | Ejecutado |
| 2a | `perfiles_reales.sql` | `cambiar_disponibilidad()`: el repartidor aprobado activa o apaga su disponibilidad (HU-08). La usan la app y `pruebas_hu22_politicas.sql` | Ejecutado |
| 3 | `sprint2_hu10.sql` | `categoria` (con seis categorías), `producto`, `es_comercio_aprobado_propio()` y las políticas de producto | Ejecutado |
| 4 | `pruebas_hu10_politicas.sql` | Pruebas de las políticas de producto | 10 en `OK` |
| 5 | `sprint2_hu11.sql` | `precio_producto`, `historial_precio` y `promocion` con sus triggers y políticas; `producto.stock`, `producto.foto_url`, `resumen_catalogo()` y el bucket `productos` | Ejecutado |
| 6 | `pruebas_hu11_politicas.sql` | Pruebas de las políticas y los triggers de precios | 16 en `OK` |
| 7 | `sprint2_hu12.sql` | `buscar_productos()` y `precios_de_producto()` | Ejecutado |
| 8 | `pruebas_hu12_busqueda.sql` | Pruebas de la búsqueda | 10 en `OK` |
| 9 | `sprint2_hu14.sql` | Coordenadas en `comercio`, `comercios_cercanos()`, `reporte_precio` con `enviar_reporte_precio()`, `establecimiento_sugerido` y el bucket `reportes` | Ejecutado |
| 10 | `pruebas_hu14_politicas.sql` | Pruebas de las políticas y funciones del reporte | 28 en `OK` |
| 11 | `sprint2_hu17.sql` | `es_cliente()`, `carrito_item`, `favorito_producto`, `favorito_comercio`, `agregar_al_carrito()`, `mi_carrito()`, `mis_favoritos_*()` y `explorar_*()` | Ejecutado |
| 12 | `pruebas_hu17_politicas.sql` | Pruebas del carrito y los favoritos | 34 en `OK` |
| 13 | `sprint2_hu13.sql` | `reporte_precio_incorrecto` y `reportar_precio_incorrecto()` | Ejecutado |
| 14 | `pruebas_hu13_politicas.sql` | Pruebas de la fuente, la fecha y los reportes de precio incorrecto | 18 en `OK` |
| 15 | `sprint3_hu19.sql` | `ubicacion_cliente` (con RLS), `guardar_ubicacion_cliente()` y `comercios_en_radio()` | Ejecutado |
| 16 | `pruebas_hu19_politicas.sql` | Pruebas de la ubicación, el radio y los permisos | 16 en `OK` |
| 17 | `sprint3_hu18.sql` | `ofertas_del_carrito()` y la fecha de Colombia en `ofertas_publicadas()` | Ejecutado |
| 18 | `pruebas_hu18_ofertas.sql` | Pruebas de las ofertas del carrito, las promociones y los permisos | 10 en `OK` |
| 19 | `sprint3_hu15_hu16.sql` | Revisión de reportes, confirmaciones, `movimiento_puntos`, niveles, reputación, `resumen_puntos()` y `mis_movimientos_puntos()` | Ejecutado |
| 20 | `pruebas_hu15_hu16_politicas.sql` | Pruebas de la revisión, los puntos, la reputación, el nivel y los permisos | 42 en `OK` |
| 21 | `sprint3_hu20_hu25.sql` | `compra`, `orden`, `orden_item` y `calificacion` con RLS; `previsualizar_compra()`, `confirmar_compra()`, `mis_ordenes()`, `calificar_orden()` y el domicilio contraentrega (`tarifa_entrega()` y `orden.tarifa_entrega`) | Ejecutado |
| 22 | `pruebas_hu20_hu25_politicas.sql` | Pruebas de las órdenes, el domicilio, las calificaciones y los permisos | 52 en `OK` |
| 23 | `sprint3_hu28.sql` | `estadisticas_panel()`, solo para el administrador | Ejecutado |
| 24 | `pruebas_hu28_estadisticas.sql` | Pruebas de las cifras y los permisos | 11 en `OK` |
| 25 | `sprint3_hu23.sql` | `orden_estado` (historial de estados), aviso al cliente en cada cambio, `confirmar_recepcion()`, `ordenes_cliente()` y `detalle_orden()` (con el domicilio) y los dispositivos para push | Ejecutado |
| 26 | `pruebas_hu23_politicas.sql` | Pruebas del seguimiento, los avisos y el domicilio | 16 en `OK` |
| 27 | `sprint3_hu21.sql` | `cambiar_estado_orden()`, `ordenes_de_mi_comercio()`, `resumen_ordenes_comercio()` y el aviso al comercio de cada orden nueva | Ejecutado |
| 28 | `pruebas_hu21_ordenes.sql` | Pruebas de las transiciones, los avisos, las cifras y los permisos | 26 en `OK` |
| 29 | `sprint3_hu22.sql` | Solicitudes de entrega, aceptar (solo uno), recoger, entregar con el código del cliente y resumen de hoy; el repartidor ve el domicilio que el cliente aceptó | Ejecutado |
| 30 | `pruebas_hu22_politicas.sql` | Pruebas de las entregas, el domicilio y los permisos | 20 en `OK` |
| 31 | `sprint3_hu26.sql` | `incentivo` y `canje` con RLS, los incentivos de ejemplo, `incentivos_disponibles()`, `canjear_incentivo()` y `mis_canjes()` | Ejecutado |
| 32 | `pruebas_hu26_politicas.sql` | Pruebas del canje, el saldo insuficiente y los permisos | 23 en `OK` |
| 33 | `sprint3_hu27.sql` | `reportes_a_moderar()`, `moderar_reporte()` y `revisar_reporte_incorrecto()`, solo para el administrador | Ejecutado |
| 34 | `pruebas_hu27_politicas.sql` | Pruebas de la bandeja, las decisiones, la reputación y los permisos | 26 en `OK` |
| 35 | `sprint3_ofertas_home.sql` | `ofertas_cerca()`: las promociones vigentes para el Home y la pestaña **Ofertas** del cliente (por categoría y dentro de su radio) | Ejecutado |
| 36 | `pruebas_ofertas_home.sql` | 9 pruebas de las ofertas: vigencia, descuento, categoría, radio, paginado y permisos | 9 en `OK` |
| 37 | `extras_incentivos_admin.sql` | **HU-29.** `incentivos_admin()` y `guardar_incentivo()`: el administrador crea, edita y desactiva los incentivos | Ejecutado |
| 38 | `pruebas_extras_incentivos_admin.sql` | **HU-29.** Pruebas de la configuración de incentivos, sus reglas y los permisos (termina en `ROLLBACK`) | 15 en `OK` |
| 39 | `extras_quejas.sql` | **HU-30.** `queja` con RLS, `crear_queja()`, `mis_quejas()`, `quejas_admin()` y `gestionar_queja()`; al resolver, el autor recibe un aviso | Ejecutado |
| 40 | `pruebas_extras_quejas.sql` | **HU-30.** Pruebas de las quejas: envío, reglas, estados, aviso al autor y permisos (termina en `ROLLBACK`) | 20 en `OK` |
| 41 | `extras_misiones.sql` | **HU-31.** `misiones_colaborador()`: los productos sin precio o con precio de más de 7 días, con la recompensa de la HU-16 | Ejecutado |
| 42 | `pruebas_extras_misiones.sql` | **HU-31.** Pruebas de las misiones: motivos, recompensas, orden, paginado y permisos (termina en `ROLLBACK`) | 7 en `OK` |
| 43 | `extras_ajustes.sql` | **HU-32.** `actualizar_mi_perfil()`, `actualizar_mi_comercio()` y los avisos activables (`usuario.avisos_activos`) | Ejecutado |
| 44 | `pruebas_extras_ajustes.sql` | **HU-32.** Pruebas de los ajustes: datos personales, negocio, avisos y permisos (termina en `ROLLBACK`) | 16 en `OK` |
| 45 | `extras_referidos.sql` | **HU-33.** Referir a un amigo: código del colaborador, `usar_codigo_referido()` (25 y 10 puntos) y `mis_referidos()` | Ejecutado |
| 46 | `pruebas_extras_referidos.sql` | **HU-33.** Pruebas de los referidos: código, puntos, una sola vez, propio código y permisos (termina en `ROLLBACK`) | 17 en `OK` |
| 47 | `extras_repartidor.sql` | **HU-34, HU-35 y HU-36.** Chat de la entrega, propina del cliente y 15 Puntos Smart por entrega (vuelve a crear `confirmar_entrega()` y `resumen_repartidor_hoy()`) | Ejecutado |
| 48 | `pruebas_extras_repartidor.sql` | **HU-34, HU-35 y HU-36.** Pruebas del chat, la propina y los puntos: participantes, reglas y permisos (termina en `ROLLBACK`) | 37 en `OK` |

Hay dependencias entre pasos: el 21 necesita el 19 y el 15; el 23 necesita el 21; el 25 necesita el 21; el 27 necesita el 25 (el aviso al cliente de cada cambio de estado es el de la HU-23); el 29 necesita el 25 y el 27; el 31 necesita el 19; el 33 necesita el 13 y el 19, y el 35 necesita el 15 y el 17. Los extras: el 37 necesita el 31; el 39, el 2; el 41, el 19; el 43, el 1 y el 2; el 45, el 19 y el 2, y el 47, el 25, el 29 y el 2. `extras_referidos.sql` cambia la restricción de `movimiento_puntos.tipo` y `extras_repartidor.sql` vuelve a crear `confirmar_entrega()`: si algún día se vuelve a ejecutar `sprint3_hu15_hu16.sql` o `sprint3_hu22.sql`, hay que ejecutar esos dos después. Los demás archivos de `docs/sql/` (`pruebas_hu24_politicas.sql`, `verificar_esquema.sql` y `sprint2_hu24_ajuste.sql`) son de apoyo a las historias anteriores. El paso 2a no es de apoyo: sin él el interruptor de disponibilidad del repartidor falla y `pruebas_hu22_politicas.sql` se detiene con "function public.cambiar_disponibilidad(boolean) does not exist".

Después de ejecutar el paso 19 conviene volver a correr el 10: la HU-15 ajustó las pruebas A3 y A3b, porque desde entonces el reporte se revisa al recibirlo.

### Notificaciones push (opcional)

**Estado en nuestro proyecto (30 de noviembre de 2026):** ya configuramos las tres cosas de abajo (la app en Firebase, la llave de la cuenta de servicio y la función con su webhook en Supabase). **Comprobamos en un teléfono real que el push llega.** El `google-services.json` **no está en el repositorio**: quien clone el proyecto tiene que pedírselo al equipo o crear su propio proyecto de Firebase; sin él la app compila y funciona, pero sin push.

Los avisos de las órdenes funcionan **dentro de la app** solo con la base de datos. El push del teléfono (HU-23) necesita además tres cosas que no vienen en el repositorio, porque son credenciales de cada equipo:

1. **La app en Firebase.** En https://console.firebase.google.com se crea un proyecto y se le agrega una app Android con el paquete `com.example.smartcart`. El `google-services.json` que se descarga va en `android/app/google-services.json`. El proyecto ya trae el plugin de Google Services y lo activa solo si ese archivo existe: sin él la app compila igual.
2. **La llave de la cuenta de servicio.** En Firebase, *Configuración del proyecto → Cuentas de servicio → Generar nueva clave privada*. Ese JSON no se sube al repositorio ni se comparte.
3. **La Edge Function y el webhook en Supabase.**
   - Desplegar `supabase/functions/enviar-push/index.ts` como la función `enviar-push`, con *Verify JWT* desactivado. Se puede hacer desde *Edge Functions → Deploy a new function → Via Editor*.
   - Crear los secretos `FIREBASE_SERVICE_ACCOUNT` (el JSON del punto 2) y `WEBHOOK_SECRET` (un texto que inventamos).
   - Crear en *Database → Webhooks* un webhook de **Insert** en la tabla `notificacion` hacia `enviar-push`, con el encabezado `x-webhook-secret` igual a `WEBHOOK_SECRET`.

`google-services.json` y las llaves de cuentas de servicio están en el `.gitignore`. Más detalles en [docs/HU23_informe_implementacion.md](docs/HU23_informe_implementacion.md#5-cómo-ponerla-en-marcha). Sin Firebase la app funciona igual: solo no llega el push.

## Cuentas de prueba

Estas son las cuentas que tenemos creadas en nuestro proyecto de Supabase, una por perfil, para probar de inmediato:

| Correo | Nombre | Perfil | Contraseña |
|---|---|---|---|
| admin@gmail.com | Administrador SmartCart | Administrador | Adri7979 |
| adri@gmail.com | Adri | Cliente | Adri7979 |
| loira@gmail.com | Loira | Cliente | Loira123 |
| lina@gmail.com | Lina | Repartidor | Adri7979 |
| paila@gmail.com | La Paila | Comercio | Adri7979 |
| gringo@gmail.com | El Gringo | Comercio (Jamundí) | Adri7979 |
| sazon@gmail.com | La Sazón De La Negra | Comercio (Jamundí) | Adri7979 |
| catalina@gmail.com | Catalina | Colaborador | Adri7979 |

La Paila, El Gringo y La Sazón De La Negra son los tres comercios de la [demostración de la comparación](docs/ejemplos/README.md). El perfil **Colaborador** se prueba con `catalina@gmail.com`. Como un mismo correo puede ser Cliente y Colaborador, también sirve registrar una cuenta nueva y activarle el modo (ver [HU-06](#probar-el-modo-colaborador-hu-06)). Para los flujos que necesitan **dos comercios**, **dos colaboradores** o **dos repartidores**, se registran cuentas nuevas desde la app con el perfil correspondiente y el administrador las aprueba (HU-07, HU-08 y HU-24).

## Lo que construimos en los tres sprints

**Sprint 1: la base.** Empezamos por lo que todo lo demás iba a necesitar. Creamos el proyecto en Flutter, lo conectamos con Supabase y diseñamos las tablas de usuarios, roles y perfiles. Armamos una sola pantalla de login y una de registro que cambian de color, ícono y lema según el perfil elegido, y conseguimos que los cinco perfiles pudieran crear su cuenta, entrar y ver el resumen de su perfil. El profesor nos pidió revisar el sprint con una lista de criterios de calidad. Con esa revisión reorganizamos el código en Clean Architecture, introdujimos GetIt como único punto donde se arman las dependencias, pasamos login, registro y sesión a BLoC y sacamos a widgets compartidos lo que se repetía. Ese orden fue el que nos permitió crecer en los sprints siguientes sin que el proyecto se volviera un enredo.

**Sprint 2: comercios, catálogo y comunidad.** En este sprint SmartCart empezó a tener datos reales. Implementamos el registro del comercio y del repartidor y la aprobación por parte del administrador, con notificaciones dentro de la app para avisar la decisión. El comercio aprobado ya podía gestionar su catálogo, incluso cargándolo desde un CSV, y poner precios, disponibilidad, promociones y fotos. Del lado del cliente construimos la búsqueda por nombre, marca o código de barras con la cámara, el detalle de cada precio con su fuente, su fecha y un nivel de confianza que calculamos nosotros, el carrito y los favoritos. También abrimos la puerta a la comunidad: el modo Colaborador y el reporte de precios con foto, que solo se puede enviar estando a menos de 150 m del local. Aquí aprendimos a llevar la seguridad a la base de datos. Cada historia trae su script SQL con políticas RLS y su script de pruebas, y una de esas pruebas nos reveló una política heredada que dejaba a un comercio cambiar su propio estado de aprobación.

**Sprint 3: el flujo de compra completo.** Este sprint fue el que le dio sentido a todo lo anterior. Primero hicimos que el carrito mostrara precios y totales y lo comparara completo entre comercios con tres criterios (ahorro, calidad/precio y comodidad), reconociendo el mismo producto por código de barras o por nombre y marca. Le agregamos la ubicación del cliente, su radio de búsqueda y un mapa con los comercios cercanos. Sobre la alternativa elegida construimos la confirmación de la compra: el cliente elige recogida o entrega y se genera una orden por cada comercio. Para que la entrega tuviera un costo real definimos el domicilio contraentrega: el cliente lo ve y lo acepta antes de confirmar, queda guardado en la orden, lo paga al recibir y es lo que gana el repartidor. Después conectamos a los demás perfiles. El comercio recibe la orden, la acepta o la rechaza y la hace avanzar sin saltarse estados. El repartidor con disponibilidad activa la toma (solo uno puede hacerlo), ve la ruta y confirma la entrega con un código de 4 dígitos que tiene el cliente. El cliente sigue cada cambio de estado con una línea de tiempo y avisos, confirma la recogida o la recepción y califica al comercio y al repartidor. En paralelo cerramos la cadena de la comunidad: los reportes de precio se revisan solos al llegar, los dudosos esperan la confirmación de otro colaborador o del comercio, los validados publican el precio con la fuente "Comunidad", dan puntos y suben el nivel, y los puntos se pueden canjear por incentivos. Para el administrador reemplazamos las cifras inventadas del panel por estadísticas calculadas en la base y le dimos una bandeja para moderar los reportes disputados o sospechosos.

**Lo que nos llevamos.** Al cerrar el proyecto quitamos los últimos datos de ejemplo: las ofertas del Home del cliente pasaron a ser promociones reales de los comercios, filtradas por categoría, y conectamos las pestañas y la campana de avisos que todavía decían "próximamente" a las pantallas que ya existían. Como el prototipo tenía más pantallas que historias, al final construimos ocho extras que no estaban en el Sprint Backlog (HU-29 a HU-36): los incentivos que configura el administrador, las quejas, las misiones del colaborador, los ajustes y la ayuda, los referidos, y el chat, la propina y los Puntos Smart del repartidor. Los separamos de las doce historias comprometidas porque su estado es distinto: tienen pruebas automáticas, pero su SQL y su prueba en Android siguen pendientes. Lo único del prototipo que dejamos sin construir son las cadenas registradas y las integraciones del administrador, que dependen de una fuente de datos que no existe. Mantuvimos la misma forma de trabajar en todas las historias: una rama por HU, reglas de negocio en Dart puro con sus pruebas, las reglas críticas repetidas en la base de datos y un informe por historia en `docs/`. Terminamos con más de 1.500 pruebas automáticas y 48 scripts SQL. Lo que no alcanzamos lo dejamos escrito en las [limitaciones](#limitaciones-conocidas-y-pendientes), sin maquillarlo.

## Estado final de las historias de usuario

Clasificamos cada historia comparando lo que nos comprometimos a hacer en el Sprint Backlog con lo que hace el código. Usamos estas categorías:

- **Completada y verificada:** cumple sus criterios, tiene pruebas automáticas y su SQL se ejecutó en Supabase con las pruebas en `OK`.
- **Implementada, con validaciones pendientes:** el código y las pruebas automáticas están, pero falta ejecutar o comprobar algo en Supabase o en un servicio externo.
- **Implementada con diferencias respecto a la planificación:** funciona, pero algo se hizo distinto de lo que dice el backlog.

### Sprint 1

| HU | Título | Estado |
|---|---|---|
| HU-01 | Configuración inicial del proyecto | Completada y verificada |
| HU-02 | Implementación de la base de datos | Completada y verificada (tablas de usuarios, roles y perfiles con RLS) |
| HU-03 | Componentes de interfaz y navegación base | Completada y verificada |
| HU-04 | Registro de usuario con rol | Completada y verificada (los cinco perfiles; administrador deshabilitado) |
| HU-05 | Inicio y cierre de sesión | Completada y verificada |
| HU-09 | Resumen de perfil por rol | Completada y verificada |

### Sprint 2

| HU | Título | Estado | Evidencia |
|---|---|---|---|
| HU-06 | Onboarding del colaborador | Completada y verificada | Modo Colaborador desde el perfil del cliente |
| HU-07 | Registro de comercio | Completada y verificada | Formulario y pantalla de estado |
| HU-08 | Registro de repartidor | Completada y verificada | Pantalla de estado hasta que lo aprueben |
| HU-24 | Aprobación de comercios y repartidores | Completada y verificada | [docs/CAMBIOS_SPRINT2_HU24.md](docs/CAMBIOS_SPRINT2_HU24.md) |
| HU-10 | Gestión del catálogo del comercio | Completada y verificada | 10 pruebas de políticas en `OK` y prueba manual del equipo. [Implementación](docs/HU10_informe_implementacion.md) · [Pruebas](docs/HU10_informe_pruebas.md) |
| HU-11 | Precios, disponibilidad y promociones | Completada y verificada | 16 pruebas en `OK` y verificada en Android. [Implementación](docs/HU11_informe_implementacion.md) |
| HU-12 | Búsqueda de productos | Completada y verificada | 10 pruebas en `OK` y verificada en Android. [Implementación](docs/HU12_informe_implementacion.md) |
| HU-13 | Detalle del precio con fuente, fecha y confianza | Completada y verificada | 18 pruebas en `OK` y verificada en Android. [Implementación](docs/HU13_informe_implementacion.md) · [Pruebas](docs/HU13_informe_pruebas.md) |
| HU-14 | Reporte de precio por el colaborador | Completada y verificada | 28 pruebas en `OK` y verificada en Android. [Implementación](docs/HU14_informe_implementacion.md) · [Pruebas](docs/HU14_informe_pruebas.md) |
| HU-17 | Carrito de compras y favoritos | Completada y verificada | 34 pruebas en `OK` y verificada en Android. [Implementación](docs/HU17_informe_implementacion.md) · [Pruebas](docs/HU17_informe_pruebas.md) |

Con estas diez historias entregamos el Sprint 2 (versión v1.1.0, 806 pruebas automáticas).

### Sprint 3

El Sprint Backlog 3 comprometió 12 historias y 37 puntos. Estas son las doce:

| HU | Título | Prioridad | Estado | Evidencia y observaciones |
|---|---|---|---|---|
| HU-18 | Alternativas de carrito según el criterio | Must | Completada y verificada | Los seis escenarios con pruebas automáticas; 10 pruebas SQL en `OK`. Calidad/precio usa las calificaciones de la HU-25. **Probada en Android** (30 de noviembre de 2026) con la demostración de tres comercios de [docs/ejemplos](docs/ejemplos/README.md): los tres criterios dieron los resultados esperados. Falta probar las ofertas del Home (paso 3b). [Implementación](docs/HU18_informe_implementacion.md) · [Pruebas](docs/HU18_informe_pruebas.md) |
| HU-19 | Ubicación, radio de búsqueda y mapa | Must | Completada y verificada | Los tres escenarios con pruebas automáticas; 16 pruebas SQL en `OK`. **Probada en Android** (30 de noviembre de 2026). [Implementación](docs/HU19_informe_implementacion.md) · [Pruebas](docs/HU19_informe_pruebas.md) |
| HU-20 | Confirmación del carrito y generación de órdenes | Must | Completada y verificada | Los cuatro escenarios con pruebas automáticas; con el domicilio contraentrega (ver la HU-22), 52 pruebas SQL en `OK` (con la HU-25). [Implementación](docs/HU20_HU25_informe_implementacion.md) |
| HU-21 | Gestión de órdenes del comercio | Must | Completada y verificada | Transiciones, rechazo, avisos y Home real con pruebas automáticas; 26 pruebas SQL en `OK` (transiciones, rechazo, un aviso por cambio, ventas de hoy y permisos). [Implementación](docs/HU21_informe_implementacion.md) · [Pruebas](docs/HU21_informe_pruebas.md) |
| HU-28 | Estadísticas reales del panel del administrador | Must | Completada y verificada | Sin cifras fijas ni "Estado del sistema"; 11 pruebas SQL en `OK`. **Probada en Android** (30 de noviembre de 2026). [Implementación](docs/HU28_informe_implementacion.md) · [Pruebas](docs/HU28_informe_pruebas.md) |
| HU-22 | Solicitud y entrega por el repartidor | Should | Implementada con diferencias respecto a la planificación | Disponibilidad, asignación a un solo repartidor, ruta en el mapa, recogida y entrega con código; 18 pruebas SQL en `OK`. **Diferencia justificada:** el backlog no muestra ganancias porque SmartCart no definía cómo se pagan las entregas. Nosotros lo definimos: domicilio contraentrega ($3.000 + $800 por km), que el cliente acepta al confirmar (HU-20), paga al recibir y el repartidor cobra. Con el domicilio, 20 pruebas SQL en `OK`. [Implementación](docs/HU22_informe_implementacion.md) |
| HU-23 | Seguimiento y notificaciones de órdenes | Should | Implementada, con validaciones pendientes | Lista y detalle con línea de tiempo, el domicilio y el total a pagar, confirmar recogida o recepción y avisos dentro de la app; 16 pruebas SQL en `OK`. El push ya se comprobó en un teléfono real (30 de noviembre de 2026); falta probar el resto del flujo en Android (fila 7 de los pendientes). [Implementación](docs/HU23_informe_implementacion.md) |
| HU-15 | Validación y estado de los reportes | Should | Completada y verificada | Revisión por ubicación, evidencia y coherencia (30 %), confirmación de otro colaborador o del comercio, precio con fuente Comunidad; 42 pruebas SQL en `OK` (con la HU-16). [Implementación](docs/HU15_HU16_informe_implementacion.md) |
| HU-16 | Puntos, niveles y reputación | Should | Completada y verificada | Puntos solo al validar, niveles Nuevo, Frecuente y Experto, reputación e historial paginado; el Home ya no muestra misiones de ejemplo; las mismas 42 pruebas SQL en `OK`. [Implementación](docs/HU15_HU16_informe_implementacion.md) |
| HU-25 | Calificaciones de comercios y repartidores | Could | Completada y verificada | Una calificación por orden, de 1 a 5, promedio en `usuario`, visible en el perfil del comercio y en las alternativas; pruebas SQL en `OK` (las mismas de la HU-20). [Implementación](docs/HU20_HU25_informe_implementacion.md) |
| HU-26 | Canje de puntos por incentivos | Could | Completada y verificada | Catálogo desde la base, canje atómico, saldo insuficiente e historial; 23 pruebas SQL en `OK`. [Implementación](docs/HU26_informe_implementacion.md) |
| HU-27 | Moderación de reportes de precios | Could | Completada y verificada | Bandeja paginada con reportes de colaboradores y de clientes; validar, rechazar, sancionar y marcar como revisado; 26 pruebas SQL en `OK`. [Implementación](docs/HU27_informe_implementacion.md) |

Ninguna historia del Sprint 3 quedó sin implementar ni a medias. Todas las pruebas SQL del Sprint 3 dieron sus filas en `OK` el 29 de noviembre de 2026, también las de la HU-20, la HU-22 y la HU-23 después de agregar el domicilio contraentrega. Los servicios externos están listos: Firebase está configurado y el push de la HU-23 se comprobó en un teléfono real.

**Fuera de las historias, al cerrar el sprint** hicimos dos ajustes para que la app no mostrara contenido falso:
- **Ofertas reales en el Home del cliente.** "Ofertas cerca de ti", la pestaña **Ofertas** y las categorías del Home salen de `ofertas_cerca()` (pasos 35 y 36). Son las promociones vigentes de los comercios aprobados (HU-11), dentro del radio del cliente si guardó su ubicación (HU-19), con el botón de agregar al carrito (HU-17) y el detalle de precios (HU-13). El script ya se ejecutó y sus 9 pruebas dieron `OK` (29 de noviembre de 2026).
- **Sin botones que no funcionan.** Quitamos del prototipo las pestañas y las opciones que ninguna historia cubría y, después, construimos como extras las que valía la pena conservar (ver la tabla de abajo). Solo quedan sin hacer las cadenas registradas y las integraciones del administrador, que dependen de una fuente de datos que no existe (ver [Trabajo futuro](#trabajo-futuro-fuentes-de-precios-legales)).

### Extras del Sprint 3 (HU-29 a HU-36)

Después de cerrar las doce historias construimos las funcionalidades del prototipo que habíamos dejado fuera. **No estaban en el Sprint Backlog 3**: no cuentan en sus 12 historias ni en sus 37 puntos y no tienen estimación. Las tratamos como historias de todas formas y les asignamos los identificadores **HU-29 a HU-36**, porque el backlog dice que una historia nueva toma el siguiente identificador libre y la HU-28 era la última. Cada una tiene su carpeta en `lib/features/`, su script SQL con pruebas y sus pruebas automáticas. Cómo funciona cada una está en [Extras del prototipo](#extras-del-prototipo) y en [docs/EXTRAS_informe_implementacion.md](docs/EXTRAS_informe_implementacion.md).

| HU | Título | Perfil | Estado | Evidencia y observaciones |
|---|---|---|---|---|
| HU-29 | Incentivos configurables por el administrador | Administrador | Implementada, con validaciones pendientes | Crear, editar y desactivar incentivos; sin borrarlos. Pruebas automáticas en `test/gestion_incentivos/`. Pasos 37 y 38 ejecutados (15 pruebas en `OK`); falta Android |
| HU-30 | Quejas y reclamos | Cliente, colaborador, comercio y repartidor envían; el administrador gestiona | Implementada, con validaciones pendientes | Enviar, ver el estado, poner en revisión y responder con aviso al autor. Pruebas automáticas en `test/quejas/`. Pasos 39 y 40 ejecutados (20 pruebas en `OK`); falta Android |
| HU-31 | Misiones del colaborador | Colaborador | Implementada, con validaciones pendientes | Productos sin precio o con precio de más de 7 días, con la recompensa de la HU-16. Pruebas automáticas en `test/misiones/`. Pasos 41 y 42 ejecutados (7 pruebas en `OK`); falta Android |
| HU-32 | Ajustes de cuenta y del negocio, avisos y ayuda | Cliente, colaborador y comercio; la ayuda, todos | Implementada, con validaciones pendientes | Datos personales, contraseña, negocio, avisos activables y preguntas frecuentes por perfil. Pruebas automáticas en `test/ajustes/`. Pasos 43 y 44 ejecutados (16 pruebas en `OK`); falta Android |
| HU-33 | Referir a un amigo | Colaborador | Implementada, con validaciones pendientes | Código propio, 25 y 10 puntos una sola vez por amigo. Pruebas automáticas en `test/referidos/`. Pasos 45 y 46 ejecutados (17 pruebas en `OK`); falta Android |
| HU-34 | Chat de la entrega | Cliente y repartidor | Implementada, con validaciones pendientes | Mensajes de hasta 300 caracteres mientras la entrega está en curso; solo los ven los dos de esa orden. Pruebas automáticas en `test/chat_entrega/`. Pasos 47 y 48 ejecutados (37 pruebas en `OK`); falta Android |
| HU-35 | Propina al repartidor | Cliente | Implementada, con validaciones pendientes | Una propina por orden entregada, de $500 a $50.000, con aviso al repartidor. Pruebas automáticas en `test/propinas/`. Pasos 47 y 48 ejecutados (37 pruebas en `OK`); falta Android |
| HU-36 | Puntos Smart del repartidor | Repartidor | Implementada, con validaciones pendientes | 15 puntos por entrega confirmada con el código, en `perfil_repartidor.puntos_smart`; todavía no se canjean. Pruebas automáticas en `test/entregas/`. Pasos 47 y 48 ejecutados (37 pruebas en `OK`); falta Android |

## Cómo navegar la app

### Iniciar sesión

1. Al abrir la app vemos dos pantallas de bienvenida. En la segunda, el botón siguiente nos lleva a **Selecciona tu perfil**.
2. Tocamos el perfil con el que queremos entrar. Se abre el login de ese perfil (cambian el color, el ícono y el lema).
3. Escribimos correo y contraseña y entramos al **Home** del perfil. Desde la barra inferior abrimos **Perfil**, que es la pantalla de resumen: muestra el nombre y el correo reales de la cuenta.
4. Si la cuenta no tiene el perfil que elegimos, la app cierra la sesión y nos lo explica. Elegir un perfil en pantalla nunca da permisos por sí solo.

### Registrarse

1. En el login de cualquier perfil tocamos **Regístrate aquí**.
2. Llenamos nombre, correo, teléfono (opcional) y contraseña, y elegimos el perfil. El que venimos de elegir ya aparece seleccionado. Administrador está deshabilitado.
3. Al terminar entramos directo al Home del perfil elegido. Si elegimos Colaborador, la app también crea su fila inicial de puntos, nivel y reputación.

### Cerrar sesión y cambiar de perfil

- En **Perfil**, el botón **Cerrar sesión** pide confirmación y nos devuelve a la primera pantalla de la app. Desde ahí podemos volver a entrar con otro perfil. Los recorridos de abajo cambian varias veces de cuenta: siempre es **Perfil → Cerrar sesión → Selecciona tu perfil → el perfil siguiente**.
- Las pantallas de bienvenida (la segunda), la selección de perfil, el login y el registro tienen flecha para volver a la anterior.
- Si Supabase tiene una sesión guardada en el dispositivo, al abrir la app se recupera: con un solo perfil entramos directo a su Home y con varios entramos al que se toque si la cuenta lo tiene.
- Los avisos sin leer (decisiones del administrador, reportes validados, órdenes nuevas, cambios de estado) aparecen en un diálogo al entrar al Home. La **campana** del Home del cliente, del colaborador y del comercio los vuelve a revisar sin salir de la app; si no hay nada nuevo dice "No tienes avisos nuevos.".

## Recorrido para probar el Sprint 2

Las diez historias del sprint se pueden probar **en este orden**, porque cada una deja listos los datos de la siguiente: primero se registran y se aprueban los negocios, el comercio publica su catálogo y sus precios, el cliente los busca y arma su carrito, y por último la comunidad reporta precios. Cada historia tiene abajo su sección con los pasos y el resultado esperado. Todo se prueba en **Android** (teléfono o emulador) con las [cuentas de prueba](#cuentas-de-prueba).

| Orden | Historia | Con qué cuenta | Sección |
|---|---|---|---|
| 1 | HU-07 · Registro del comercio | Una cuenta nueva con perfil Comercio | [Probar el registro del comercio](#probar-el-registro-del-comercio-hu-07) |
| 2 | HU-08 · Registro del repartidor | Una cuenta nueva con perfil Repartidor | [Probar el registro del repartidor](#probar-el-registro-del-repartidor-hu-08) |
| 3 | HU-24 · Aprobación de comercios y repartidores | `admin@gmail.com` | [Probar la aprobación](#probar-la-aprobación-de-comercios-y-repartidores-hu-24) |
| 4 | HU-10 · Catálogo del comercio | `paila@gmail.com` (o el comercio recién aprobado) | [Probar el catálogo](#probar-el-catálogo-del-comercio-hu-10) |
| 5 | HU-11 · Precios, disponibilidad y promociones | El mismo comercio | [Probar precios](#probar-precios-disponibilidad-y-promociones-hu-11) |
| 6 | HU-12 · Búsqueda de productos | `adri@gmail.com` (Cliente) | [Probar la búsqueda](#probar-la-búsqueda-de-productos-hu-12) |
| 7 | HU-13 · Detalle del precio con fuente, fecha y confianza | `adri@gmail.com` | [Probar el detalle del precio](#probar-el-detalle-del-precio-hu-13) |
| 8 | HU-17 · Carrito de compras y favoritos | `adri@gmail.com` | [Probar el carrito y los favoritos](#probar-el-carrito-y-los-favoritos-hu-17) |
| 9 | HU-06 · Modo Colaborador | Una cuenta Cliente que aún no lo tenga | [Probar el modo Colaborador](#probar-el-modo-colaborador-hu-06) |
| 10 | HU-14 · Reporte de precio por el colaborador | `catalina@gmail.com` (Colaborador) | [Probar el reporte de precios](#probar-el-reporte-de-precios-hu-14) |

**Antes de empezar:**

1. Ejecutar en Supabase los scripts de la [tabla de scripts](#scripts-de-la-base-sprints-2-y-3) en orden: 1, 2, 2a, 3, 5, 7, 9, 11 y 13 (los `pruebas_*` son opcionales).
2. Completar el `.env`, correr `flutter pub get` y lanzar la app en Android: `flutter run -d <id del dispositivo>`. Dar los permisos de cámara y ubicación cuando los pida (el escáner y la ubicación no funcionan en Windows).
3. Para que la búsqueda (HU-12) y el detalle (HU-13) tengan qué mostrar hace falta al menos un comercio **aprobado** con productos **con precio** (secciones HU-10 y HU-11). Si dos comercios tienen el mismo producto (mismo código de barras) se ve la comparación entre tiendas.

### Probar el registro del comercio (HU-07)

1. En **Selecciona tu perfil** tocamos **Comercio** → **Regístrate aquí**, llenamos nombre, correo (uno nuevo), teléfono y contraseña, y creamos la cuenta.
2. Se abre el formulario **Registra tu comercio**: nombre del establecimiento, teléfono, dirección, ciudad y barrio, **Apertura**, **Cierre** y tipo de servicio. Opcionalmente **Usar mi ubicación actual** (la necesitan la HU-14 y la HU-19; también se puede guardar después desde el Home). Los campos se validan antes de enviar.
3. Tocamos **Registrar**.

**Resultado esperado:** la pantalla **Mi comercio** dice "Tu registro está en revisión", muestra los datos enviados y tiene el botón **Actualizar estado**. Mientras esté pendiente no se puede abrir el catálogo. En el SQL Editor: `select nombre, estado from public.comercio;` muestra el comercio como `pendiente`.

### Probar el registro del repartidor (HU-08)

1. En **Selecciona tu perfil** tocamos **Repartidor** → **Regístrate aquí**, llenamos los datos (correo nuevo) y creamos la cuenta.

**Resultado esperado:** entramos a **Mi registro**: "Tu registro será revisado por el administrador", con nuestro nombre, correo y teléfono, y el botón **Actualizar estado**. Hasta que lo aprueben no puede activar su disponibilidad. En la base: `select * from public.perfil_repartidor;` lo muestra como `pendiente`.

### Probar la aprobación de comercios y repartidores (HU-24)

Necesita las dos solicitudes de las secciones anteriores. Entramos con `admin@gmail.com`.

| Escenario | Cómo probarlo | Resultado esperado |
|---|---|---|
| 1. Ver las solicitudes pendientes | En el **Panel de control** tocar la pestaña **Aprobar** (o el acceso **Aprobaciones**) | **Solicitudes pendientes** con las pestañas **Comercios** y **Repartidores**, cargadas por páginas de 20 |
| 2. Aprobar | En **Comercios**, abrir el comercio → **Aprobar** → confirmar | "… fue aprobado. Se le notificó la decisión." y el comercio sale de la lista. Al entrar con esa cuenta aparece **"Tu comercio fue aprobado"** y su panel |
| 3. Rechazar con motivo | En **Repartidores**, abrir el repartidor → **Rechazar**. Probar sin escribir el motivo y luego con uno (de 10 a 300 caracteres) | Sin motivo no deja continuar. Con motivo: "… fue rechazado. Se le notificó el motivo." Al entrar con esa cuenta aparece **"Tu registro no fue aprobado"** con el **motivo** |

Solo el administrador puede decidir: una cuenta con otro perfil no ve estas pantallas (y la base rechaza el cambio de estado aunque se intente por fuera de la app). La decisión le llega a la persona como aviso cuando entra al Home.

### Probar el catálogo del comercio (HU-10)

1. Entramos con una cuenta de **Comercio aprobada** (por ejemplo la de la tabla de cuentas de prueba). Un comercio pendiente solo ve la pantalla de estado y no puede abrir el catálogo.
2. Abrimos el catálogo desde la pestaña **Catálogo**, el botón **+** o **Ir al Catálogo** del Home. Con **+** creamos un producto; al tocar uno de la lista lo editamos o eliminamos.
3. Para la carga por archivo tocamos el ícono de subir archivo de la barra del catálogo y elegimos un CSV. Dejamos dos de ejemplo en `docs/ejemplos/` (se abren en Excel; usan punto y coma como separador):

| Archivo | Qué contiene | Resultado esperado |
|---|---|---|
| `productos_validos.csv` | 45 productos de las seis categorías, sin errores. Como son más de 20 sirve para ver el paginado de la lista | "Se cargaron 45 productos." y ninguna fila fallida |
| `productos_con_errores.csv` | 11 filas con filas válidas y con errores (nombre corto, categoría inexistente, código inválido, código repetido, sin nombre, sin categoría, marca muy larga) | Cargado solo: 4 productos y 7 filas fallidas (3, 4, 5, 6, 8, 9 y 11). Cargado después del anterior: 3 productos y 8 filas fallidas, porque la fila 2 ya existe |

Para repetir la prueba desde cero hay que eliminar antes los productos cargados: un código de barras no se repite dentro del mismo comercio. El formato del CSV es `nombre;marca;codigo_barras;categoria` (`nombre` y `categoria` obligatorias; coma o punto y coma; máximo 500 filas). La prueba automática `test/catalog/csv_ejemplos_test.dart` comprueba que estos dos archivos den esos resultados.

### Probar precios, disponibilidad y promociones (HU-11)

1. Ejecutamos `docs/sql/sprint2_hu11.sql` en Supabase (pasos 5 y 6 de la tabla de scripts). Crea también el bucket `productos` de Storage para las fotos.
2. Con un **Comercio aprobado** abrimos el **Catálogo**: buscador, chips de categorías, resumen (total de productos, valor del stock y productos con stock bajo) y cada producto con su foto, precio, stock y si está **ACTIVO** o **INACTIVO** (disponible o agotado).
   - Si al guardar aparece "La base de datos no está actualizada", falta ejecutar la versión más reciente de `sprint2_hu11.sql` (por ejemplo, la columna `producto.stock`).
3. Al tocar un producto se abre **Editar Producto**: foto (botón de cámara), código, tienda, gráfica del historial de los últimos 4 meses, precio actual con su variación, stock, interruptor **Disponible/Agotado** y promoción. **Guardar Cambios** guarda el producto, la foto, el precio y la disponibilidad en un solo paso (para marcar agotado hace falta escribir el precio); el precio queda con la fecha, la hora y la fuente "Comercio". Si la promoción ya terminó, aparece como "Vencida" y rige el precio normal.

### Probar la búsqueda de productos (HU-12)

1. Ejecutamos `docs/sql/sprint2_hu12.sql` en Supabase (pasos 7 y 8 de la tabla de scripts) y corremos `flutter pub get` (se agregó `mobile_scanner`).
2. Entramos como **Cliente** y tocamos la lupa o escribimos en el buscador del Home. Cada resultado muestra el rango de precios ("$ 4.200 – $ 5.000") y en cuántos establecimientos está; si no hay coincidencias aparece "No encontramos productos".
3. Al tocar un resultado vemos el precio en cada tienda (el más barato primero, con promoción y fuente). Con **Escanear código de barras** abrimos la cámara; en el emulador, "Escribir el código" hace lo mismo.

### Probar el detalle del precio (HU-13)

1. Ejecutamos `docs/sql/sprint2_hu13.sql` en Supabase (paso 13 de la tabla de scripts; necesita los de HU-12 y HU-17) y `docs/sql/pruebas_hu13_politicas.sql` (paso 14: todas las filas deben decir `OK`).
2. Entramos como **Cliente**, buscamos un producto (lupa del Home) y tocamos un resultado. Cada establecimiento muestra:
   - **Fuente:** "Comercio" o "Comunidad" (lo que reportan los colaboradores y se valida en la HU-15).
   - **Fecha y hora** de la última actualización, con "hoy", "ayer" o "hace N días".
   - **Nivel de confianza** (alta, media o baja) y, si el precio tiene más de 7 días, la etiqueta **Desactualizado**.
3. Para ver los **tres escenarios** del backlog:

| Escenario | Cómo probarlo | Resultado esperado |
|---|---|---|
| 1. Precio reciente de un comercio | Con un Comercio aprobado, guardamos o cambiamos el precio de un producto y lo abrimos como Cliente | "Fuente: Comercio", la fecha de hoy y **Confianza alta** |
| 2. Precio desactualizado | En Supabase → SQL Editor: `update public.precio_producto set actualizado_en = now() - interval '10 days' where id_producto = '<id del producto>';` (el trigger de la tabla fija la fecha en cada cambio, así que primero hay que apagarlo: `alter table public.precio_producto disable trigger precio_producto_fecha;`, y volver a encenderlo con `enable trigger` al terminar). Volver a abrir el detalle | **Desactualizado** y **Confianza baja** |
| 3. Reportar un precio incorrecto | Tocar **Reportar precio incorrecto** en un establecimiento, escribir (o no) el motivo y **Enviar reporte** | "Gracias, enviamos tu reporte para revisarlo", el botón pasa a "Reporte enviado" y en Supabase queda una fila `pendiente` en `reporte_precio_incorrecto` (la revisa el administrador en la HU-27) |

4. Si el detalle se abrió desde la búsqueda del Home, cada establecimiento tiene también el corazón de favoritos y el botón de agregar al carrito (HU-17).

### Probar el carrito y los favoritos (HU-17)

Se prueba con una cuenta de **Cliente** (por ejemplo `adri@gmail.com`) y necesita al menos un comercio **aprobado con productos con precio** (HU-10 y HU-11; sirven los CSV de `docs/ejemplos/`).

1. **Dejar lista la base.** Ejecutar `docs/sql/sprint2_hu17.sql` (paso 11 de la tabla de scripts).
2. **Abrir la exploración.** En el Home del cliente, tocar **Comenzar ahora**. Es una lista con dos pestañas, **Productos** y **Comercios**, con buscador por nombre. La lupa y el buscador del Home abren la búsqueda de la HU-12, cuyo detalle también tiene los botones de carrito y favoritos.
3. **Recorrer los tres escenarios del backlog:**

| Escenario | Cómo probarlo | Resultado esperado |
|---|---|---|
| 1. Agregar un producto | En **Productos**, tocar el ícono del carrito de un producto | "…" se agregó al carrito; en el carrito queda con cantidad **1**, y la pestaña **Carrito** muestra el número de productos. Agregarlo otra vez le suma 1 (no duplica la línea) |
| 2. Cambiar la cantidad | Pestaña **Carrito**: botones **−** y **+**, y el bote de basura para quitar | La cantidad y el resumen ("2 productos · 5 unidades") se actualizan al instante. Con 1 unidad no se puede bajar más; a las 99 no se puede subir |
| 3. Favoritos | Tocar el corazón de un producto o, en la pestaña **Comercios**, de un comercio | "Guardado en tus favoritos"; el corazón queda lleno. En **Perfil → Mis favoritos** aparecen en dos pestañas. Tocarlo otra vez lo quita |

4. **Comprobar que se guarda.** Cerrar la app por completo y volver a abrirla con la misma cuenta: el carrito y los favoritos siguen ahí.
5. **Ver lo guardado.** En el SQL Editor: `select * from public.carrito_item;`, `select * from public.favorito_producto;` y `select * from public.favorito_comercio;`.

Desde la HU-18 el carrito también muestra el precio de cada producto, su subtotal y el total (ver el [recorrido del Sprint 3](#recorrido-para-probar-el-sprint-3)).

### Probar el modo Colaborador (HU-06)

Se prueba con una cuenta **Cliente que todavía no tenga el modo activo** (si su **Perfil** muestra puntos, nivel y reputación en vez de "Activar modo Colaborador", ya lo tiene: registrar otra cuenta Cliente). `catalina@gmail.com` ya lo tiene activado.

1. Entramos como **Cliente** → pestaña **Perfil** → **Activar modo Colaborador**.
2. Se abre el onboarding **Modo Colaborador** con "Así funciona reportar un precio" (tres pasos). Tocamos **Continuar**.
3. En **Condiciones de uso** intentamos **Activar** sin marcar la casilla: pide aceptarlas. Marcamos "Acepto las condiciones de uso del modo Colaborador" y tocamos **Activar**.

**Resultado esperado:** volvemos al **Perfil**, que ahora muestra los **puntos, el nivel y la reputación** en vez del botón de activar. Para usar el modo: **Cerrar sesión** → **Selecciona tu perfil** → **Colaborador** → entrar con la misma cuenta; se abre el Home del colaborador. Es una sola cuenta con los dos perfiles.

### Probar el reporte de precios (HU-14)

El reporte exige estar a menos de **150 m** del establecimiento, así que hay que preparar un comercio con ubicación. Se prueba en Android (teléfono o emulador); el escáner no funciona en Windows.

1. **Dejar lista la base.** Ejecutar `docs/sql/sprint2_hu14.sql` (paso 9 de la tabla de scripts).
2. **Ubicar el comercio.** Entrar con una cuenta de **Comercio aprobada** estando en el lugar donde se va a probar. En el Home aparece el aviso "Falta la ubicación de tu comercio"; tocar **Guardar ubicación** y aceptar el permiso. Un comercio nuevo también puede tomarla en el formulario de registro. Sin coordenadas el comercio no sale como lugar de reporte.
3. **Tener productos.** El comercio necesita productos en su catálogo (HU-10; sirven los CSV de `docs/ejemplos/`).
4. **Entrar como colaborador.** Con `catalina@gmail.com` (o cualquier cuenta con el modo **Colaborador** activo; ver [HU-06](#probar-el-modo-colaborador-hu-06)), tocar **Reportar precio**, **Escanear** o la pestaña **Reportar Precio**.
5. **Recorrer el flujo:** elegir el establecimiento (aparece con su distancia) → **la cámara del escáner se abre sola**: apuntar al código de barras del producto y, si está en el establecimiento, se pasa directo al formulario → precio, promoción opcional, agotado y **foto de la etiqueta** → **Enviar reporte**. Si se cancela el escáner o el código no está, se queda en la lista para buscar por nombre o marca (en Windows no hay escáner y empieza ahí).
6. **Ver el historial.** En el Home del colaborador, "Mis últimos reportes" muestra los 3 más recientes y **Historial** abre la lista completa. Desde la HU-15 cada reporte se revisa al enviarlo: queda **Verificado**, **Rechazado** (con su motivo) o **Pendiente** si espera confirmación (ver el [recorrido del Sprint 3](#recorrido-para-probar-el-sprint-3)).

Para ver los **tres escenarios del backlog**:

| Escenario | Cómo provocarlo | Resultado esperado |
|---|---|---|
| 1. Reporte exitoso | Los pasos de arriba, en el lugar donde se guardó la ubicación | "Reporte enviado" |
| 2. Fuera del establecimiento | Mover la ubicación del comercio con la consulta de abajo (o cambiar la ubicación del emulador en *Extended controls → Location*) y enviar | "Debes estar en el establecimiento para reportar el precio. Estás a N m." |
| 3. Sin foto | Llenar el precio y enviar sin tomar la foto | "La foto de la etiqueta es obligatoria." |

```sql
-- Mueve el comercio a otro lugar (para provocar el escenario 2). Cambiar el nombre.
update public.comercio set latitud = latitud + 0.01 where nombre = 'La Paila';
```

Para ver lo guardado, en el SQL Editor: `select * from public.reporte_precio order by creado_en desc;` y, en **Storage → reportes**, la foto en la carpeta del colaborador.

## Recorrido para probar el Sprint 3

Este recorrido prueba las doce historias del Sprint 3 en Android, en un orden en el que cada historia deja listos los datos de la siguiente. Hay dos cadenas. La primera es la del **flujo de compra**: ubicación, comparación, compra, órdenes del comercio, entrega, seguimiento y calificación. La segunda es la de la **comunidad**: validación, puntos, canje y moderación. El panel del administrador (HU-28) se mira al principio y al final para ver cómo cambian sus cifras.

| Orden | Historia de usuario | Perfil utilizado | Qué vamos a comprobar |
|---|---|---|---|
| 0 | Preparación | Comercio, Repartidor y Administrador | Scripts SQL, dos comercios aprobados con ubicación y productos en común, y un repartidor aprobado |
| 1 | HU-28 · Estadísticas reales del panel | Administrador | Las cifras salen de la base y reflejan las aprobaciones |
| 2 | HU-19 · Ubicación, radio y mapa | Cliente | Permiso de ubicación, dirección escrita, radio y comercios en el mapa |
| 3 | HU-18 · Alternativas de carrito | Cliente | Precios del carrito y los tres criterios, distancia máxima, producto sin disponibilidad y carrito vacío |
| 3b | Ofertas del Home (cierre del sprint) | Cliente | Promociones reales, filtro por categoría, radio y agregar al carrito |
| 4 | HU-20 · Confirmación y generación de órdenes | Cliente | Recogida o entrega, una orden por comercio, entrega sin ubicación y carrito vacío |
| 5 | HU-21 · Gestión de órdenes del comercio | Comercio | Aviso de orden nueva, aceptar, preparar, rechazar, no saltar estados y Home real |
| 6 | HU-22 · Solicitud y entrega por el repartidor | Repartidor | Disponibilidad, aceptar (solo uno), ruta, recogida y entrega con código |
| 7 | HU-23 · Seguimiento y notificaciones | Cliente | Lista y detalle de órdenes, avisos al cambiar el estado y confirmar recogida o recepción |
| 8 | HU-25 · Calificaciones | Cliente y Comercio | Calificar una vez por orden y ver el promedio |
| 9 | HU-15 · Validación de reportes | Colaborador y Comercio | Reporte validado, rechazado y pendiente de confirmación |
| 10 | HU-16 · Puntos, niveles y reputación | Colaborador | Puntos solo al validar, nivel, reputación e historial |
| 11 | HU-26 · Canje de puntos | Colaborador | Canje con saldo suficiente e insuficiente e historial de canjes |
| 12 | HU-27 · Moderación de reportes | Administrador | Bandeja de reportes, rechazar con resta de reputación y "No hay información disponible" |
| 13 | HU-28 · Panel al cierre | Administrador | Las órdenes y los reportes del recorrido aparecen en las cifras |
| 14 | HU-29 · Incentivos configurables | Administrador | Crear, editar y desactivar un incentivo y verlo en el canje |
| 15 | HU-31 · Misiones del colaborador | Colaborador | Productos sin precio o con precio viejo, con su recompensa |
| 16 | HU-33 · Referir a un amigo | Dos colaboradores | Código, 25 y 10 puntos, y una sola vez por amigo |
| 17 | HU-34 · Chat de la entrega | Repartidor y cliente | Mensajes entre los dos durante la entrega (dentro del paso 6) |
| 18 | HU-36 · Puntos Smart del repartidor | Repartidor | +15 por entrega confirmada (al terminar el paso 6) |
| 19 | HU-35 · Propina al repartidor | Cliente y repartidor | Una propina por orden entregada y su aviso |
| 20 | HU-30 · Quejas y reclamos | Cualquier perfil y administrador | Enviar, poner en revisión y responder con aviso |
| 21 | HU-32 · Ajustes de cuenta, avisos y ayuda | Cliente, colaborador y comercio | Datos, contraseña, avisos, negocio y preguntas frecuentes |

**Las filas 14 a 21 son los extras del sprint** (HU-29 a HU-36), que no estaban en el Sprint Backlog. Se prueban después de las doce historias, con una excepción: el chat, los Puntos Smart y la propina dependen de una entrega real, así que se prueban **dentro del flujo de los pasos 6 y 7** (cada paso lo indica). Antes hay que ejecutar en Supabase los scripts 37 a 48.

### Paso 0. Preparación (una sola vez)

**Base de datos.** Ejecutar en Supabase todos los scripts de la [tabla de scripts](#scripts-de-la-base-sprints-2-y-3) del 1 al 36, en orden y sin saltarse el 2a. Los del Sprint 3 son los pasos 15 a 36. Los pasos 37 a 48 son de los extras (HU-29 a HU-36) y solo hacen falta para los pasos 14 a 21 del recorrido. Recomendamos correr también los `pruebas_*` y comprobar que todas sus filas digan `OK`: así sabemos que la base quedó bien antes de usar la app.

**App.** Completar el `.env`, correr `flutter pub get` y lanzar la app en un teléfono o emulador Android: `flutter run -d <id del dispositivo>`. El dispositivo necesita internet (el mapa descarga las calles de OpenStreetMap) y, para la HU-19, la ubicación activada. La app pide estos permisos durante el recorrido:

| Permiso | Para qué | Cuándo lo pide |
|---|---|---|
| Ubicación | Ubicación del cliente (HU-19), del comercio y del colaborador en el local (HU-14 y HU-15) | Al abrir el mapa, al guardar la ubicación del comercio y al reportar |
| Cámara | Escáner y foto de la etiqueta (HU-14 y HU-15) | Al reportar un precio |
| Notificaciones | Push de las órdenes (HU-23) | Al entrar como cliente, solo si Firebase está configurado |

En el emulador la ubicación se cambia en *Extended controls → Location*. El geocodificador (buscar una dirección) puede fallar en emuladores sin Google Play: en ese caso conviene usar un teléfono.

**Datos.** El flujo de compra necesita estos datos. Así se preparan con funcionalidades del Sprint 2:

1. **Dos comercios aprobados con ubicación.** Uno puede ser `paila@gmail.com`. El segundo se registra desde la app (**Comercio → Regístrate aquí**, ver HU-07), con **Usar mi ubicación actual** y tipo de servicio **Ambos**. Después lo aprueba `admin@gmail.com` (HU-24). Si un comercio no tiene ubicación, en su Home aparece "Falta la ubicación de tu comercio" con **Guardar ubicación**. Para probar la entrega a domicilio, al menos un comercio debe ofrecer **entrega** o **ambos**. Se puede revisar con `select nombre, estado, tipo_servicio, latitud, longitud from public.comercio;`.
2. **Productos en común con precios distintos.** La forma más rápida es la demostración de [docs/ejemplos/README.md](docs/ejemplos/README.md), con **tres comercios**:
   - Cargar en el catálogo de cada uno (HU-10) `productos_validos.csv`, `productos_comercio_b.csv` y `productos_comercio_c.csv`.
   - Ejecutar `docs/ejemplos/precios_comparacion.sql` con los nombres de los tres comercios. La carga por CSV no trae precios: este script los pone, junto con tres promociones para las ofertas del Home.
   - Con su carrito de cinco productos, cada criterio da un resultado distinto: Mayor ahorro $ 47.100 en 3 comercios, Calidad/precio $ 50.100 en 2 y Comodidad $ 52.000 en 1.

   También se puede hacer a mano: cargar el mismo CSV en dos comercios y cambiar los precios en Editar Producto (HU-11). Los productos con el mismo código de barras, o con el mismo nombre y marca, cuentan como el mismo producto.
3. **Un repartidor aprobado.** `lina@gmail.com` es repartidora. Si en su cuenta aparece la pantalla **Mi registro** en vez del Panel del Mensajero, el administrador debe aprobarla (HU-24).

### 1. HU-28 · Estadísticas reales del panel del administrador

- **Preparación:** pasos 23 y 24 ejecutados. Conviene tener una solicitud pendiente: por ejemplo, el segundo comercio del paso 0 antes de aprobarlo.
- **Cuenta:** `admin@gmail.com` (perfil Administrador).
- **Ruta:** el **Panel de control** es el Home del administrador.

1. Mirar las tarjetas: usuarios registrados por rol, comercios por estado, repartidores aprobados y en línea, solicitudes y reportes pendientes, pedidos de hoy y órdenes por estado.
2. Comparar con la base, por ejemplo `select estado, count(*) from public.comercio group by estado;`.
3. Tocar **Aprobaciones** (o la pestaña **Aprobar**), aprobar el comercio pendiente y volver al panel.

| Escenario | Resultado esperado |
|---|---|
| 1. Cifras de la base | Cada cifra coincide con el conteo de su tabla; no aparecen 12.480 usuarios, 1.326 pedidos, "+4 % esta semana" ni el bloque "Estado del sistema" |
| 2. Las cifras se actualizan | Al volver de Aprobaciones baja "Pendientes" y sube "Aprobados" |
| 3. Sin órdenes | Si todavía no hay órdenes, esa sección dice "No hay información disponible" |
| 4. Usuario sin permiso | Lo comprueban las pruebas E1 y E2 de `pruebas_hu28_estadisticas.sql`: la base rechaza a quien no es administrador |

Mientras carga se ve un indicador de carga; si la consulta falla aparece el mensaje con **Reintentar**. Cerrar sesión.

### 2. HU-19 · Ubicación, radio de búsqueda y mapa

- **Preparación:** pasos 15 y 16 ejecutados y los comercios con ubicación del paso 0.
- **Cuenta:** `adri@gmail.com` (perfil Cliente).
- **Ruta:** ícono de ubicación del Home del cliente, o **Perfil → Mi ubicación**.

| Escenario | Qué hacer | Resultado esperado |
|---|---|---|
| 1. Ubicación automática | Abrir el mapa y aceptar el permiso de ubicación | El mapa se centra en el teléfono con un círculo de 5 km; los comercios aprobados dentro aparecen marcados y en la lista **Comercios cercanos** con su distancia |
| 2. Sin permiso | Negar el permiso o apagar la ubicación del teléfono y volver a abrir el mapa | "Escribe tu dirección". Al buscar, por ejemplo, "Calle 5 # 38-20, Cali", el mapa se centra en esa dirección ("Guardamos tu dirección.") |
| 3. Cambio del radio | En **RADIO DE BÚSQUEDA**, tocar "10 km" o "20 km" | El círculo crece y aparecen los comercios que quedan dentro |

Al cerrar y volver a abrir la app, el mapa recupera la misma ubicación y el mismo radio (`select * from public.ubicacion_cliente;`). **Importante para lo que sigue:** dejar guardada una ubicación cercana a los comercios, porque la usan la distancia de la HU-18 y el destino de la entrega de la HU-20.

### 3. HU-18 · Alternativas de carrito según el criterio

- **Preparación:** pasos 17 y 18 ejecutados; la ubicación del paso anterior.
- **Cuenta:** la misma del cliente.
- **Ruta:** pestaña **Carrito** → **Comparar carrito**, o **Comparar** junto al buscador del Home.

1. Agregar al carrito varios productos que estén en los dos comercios, desde la búsqueda (lupa del Home → producto → botón de carrito) o desde **Comenzar ahora**.
2. Abrir **Carrito**: cada producto muestra su precio vigente (el de la promoción si está vigente), su subtotal y abajo el **Total estimado** en pesos.
3. Tocar **Comparar carrito**. En **QUÉ QUIERES PRIORIZAR** elegir el criterio y en **DISTANCIA MÁXIMA**, si se quiere, un límite.

| Escenario | Qué hacer | Resultado esperado |
|---|---|---|
| 1. Ahorro | Criterio **Mayor ahorro** | Cada producto en el comercio donde es más barato; total estimado y el ahorro frente al carrito actual (nunca negativo) |
| 2. Comodidad | Criterio **Comodidad** | El menor número de comercios (si hay empate, el más barato), con cuántos son y la distancia total |
| 3. Calidad/precio | Criterio **Calidad/precio** | Combina precio y calificación; en el detalle cada comercio muestra su calificación o "Sin calificaciones" (las calificaciones llegan en el paso 8) |
| 4. Distancia máxima | Elegir **1 km** o **2 km** en **DISTANCIA MÁXIMA** | Los comercios más lejanos (o sin ubicación) no entran en ninguna alternativa |
| 5. Producto sin disponibilidad | Como comercio, marcar **Agotado** (HU-11) un producto del carrito en todos los comercios que lo tienen, y volver a comparar | "No encontramos disponible: …" y alternativas con el resto |
| 6. Carrito vacío | Vaciar el carrito y tocar **Comparar** | "Tu carrito está vacío" y el botón **Explorar productos** |

**Ver detalle ›** muestra el mapa con los comercios de la alternativa y el **DESGLOSE POR COMERCIO**: cada producto con su precio, su fuente, su fecha y su confianza (HU-13). Sin ubicación guardada, la distancia aparece como no disponible y la app ofrece **Configurar ubicación**. Para el paso siguiente, volver a llenar el carrito con productos de **los dos comercios**.

### 3b. Ofertas del Home del cliente (cierre del sprint)

- **Preparación:** pasos 35 y 36 ejecutados. Al menos un producto con **promoción vigente**: como comercio, en **Catálogo → el producto → Editar Producto**, crear una promoción con un precio menor y fechas que incluyan hoy (HU-11).
- **Cuenta:** el cliente.
- **Ruta:** Home del cliente → sección **OFERTAS CERCA DE TI**, y la pestaña **Ofertas** (o **Ver todas ›**).

| Qué hacer | Resultado esperado |
|---|---|
| Abrir el Home | Las promociones reales, primero las de mayor descuento: comercio, precio de la promoción, precio normal tachado y "-N%". Si el cliente guardó su ubicación (paso 2), solo las de comercios dentro de su radio |
| Tocar una categoría (por ejemplo **Lácteos**) | El título cambia a "OFERTAS DE LÁCTEOS" y solo quedan las de esa categoría; tocarla otra vez vuelve a todas. Sin ofertas: "No hay ofertas de Lácteos cerca de ti por ahora." |
| **Agregar** en una oferta | "… se agregó al carrito" y el número de la pestaña **Carrito** sube |
| Tocar una oferta | Se abre el detalle de precios del producto en cada comercio (HU-13) |
| Pestaña **Ofertas** | La lista completa, por páginas, con filtro **Todas** y las seis categorías y la distancia de cada comercio |


### 4. HU-20 · Confirmación del carrito y generación de órdenes

- **Preparación:** pasos 19 a 22 ejecutados; el carrito con productos de los dos comercios.
- **Cuenta:** la misma del cliente.
- **Ruta:** **Comparar carrito** → **Ver detalle ›** → **Elegir esta alternativa**, o directamente **Confirmar compra** en el carrito (compra el carrito tal cual).

1. En **¿Cómo recibes esta compra?** elegir, por comercio, **Recogida en tienda** o **Entrega a domicilio**. Con entrega aparece "Domicilio $ … · lo pagas al recibir", calculado desde la ubicación guardada: $3.000 más $800 por kilómetro hasta el comercio. El total pasa a "Productos $ … + domicilio $ …".
2. Confirmar. En **Compra confirmada**, la orden con entrega muestra los productos, el domicilio y el total a pagar al recibir.

| Escenario | Qué hacer | Resultado esperado |
|---|---|---|
| 1. Varios comercios | Confirmar con productos de los dos comercios | **Compra confirmada**, "Se generaron 2 órdenes", cada una en "Orden generada" con su **Lista de compra** por establecimiento; los productos salen del carrito |
| 2. Entrega no disponible | Con un comercio cuyo servicio es solo recogida | Solo aparece **Recogida en tienda**: "Este comercio solo ofrece recogida en tienda." |
| 3. Entrega sin ubicación | Elegir **Entrega a domicilio** con una cuenta sin ubicación guardada (por ejemplo `loira@gmail.com`, si no la ha configurado) | "Configura tu ubicación antes de pedir entrega a domicilio." y "El domicilio se calcula cuando guardes tu ubicación.", con **Configurar ubicación**; no deja confirmar hasta tenerla. Al volver del mapa aparece el domicilio |
| 4. Carrito vacío | Intentar confirmar sin productos | "Tu carrito está vacío. Agrega productos para confirmar la compra." y no se generan órdenes |

**Para que el resto del recorrido funcione sin interrupciones** conviene dejar creadas tres órdenes: una de **recogida** (para las HU-21, HU-23 y HU-25), una con **entrega** en un comercio que la ofrezca (para la HU-22) y una más para **rechazarla** en la HU-21. Cada cliente solo ve sus compras: lo comprueba `pruebas_hu20_hu25_politicas.sql`. Cerrar sesión.

### 5. HU-21 · Gestión de órdenes del comercio

- **Preparación:** paso 25 (HU-23) y pasos 27 y 28 ejecutados; las órdenes del paso anterior.
- **Cuenta:** el comercio de las órdenes (por ejemplo `paila@gmail.com`).
- **Ruta:** pestaña **Orden** (lista paginada) o las órdenes recientes del Home → abrir una orden.

1. Al entrar aparece el aviso **Nueva orden** por cada orden nueva (también con la campana del Home).
2. El Home muestra **Ventas hoy** (órdenes completadas hoy), **Pedidos activos** y las órdenes recientes reales, sin porcentajes de ejemplo.

| Escenario | Qué hacer | Resultado esperado |
|---|---|---|
| 1. Aceptar y preparar | En la orden de recogida: **Aceptar orden** → **Marcar en preparación** → **Marcar lista para recoger** | El estado cambia en cada paso y el cliente recibe un aviso por cada cambio |
| 2. Rechazar | En la orden de sobra, recién generada: **Rechazar orden** → confirmar ("Avisaremos al cliente. No se puede deshacer.") | Queda **Rechazada** y el cliente recibe el aviso |
| 3. Estado no permitido | Revisar las acciones de una orden generada | Solo se ofrece el estado siguiente; no se puede saltar a "Lista para recoger" (la base también lo rechaza: pruebas B1 a B3 de `pruebas_hu21_ordenes.sql`) |
| 4. Órdenes de otro comercio | Entrar con el segundo comercio | Solo ve sus propias órdenes |

En la orden **con entrega**, el comercio la lleva hasta **Lista para recoger**; desde ahí los estados son del repartidor. La orden de recogida queda en **Lista para recoger** para que el cliente la recoja en el paso 7. Cerrar sesión.

### 6. HU-22 · Solicitud y entrega por el repartidor

- **Preparación:** pasos 2a, 29 y 30 ejecutados (el 2a crea la función con la que el repartidor activa su disponibilidad); la orden con entrega en **Lista para recoger**.
- **Cuenta:** `lina@gmail.com` (perfil Repartidor, aprobado).
- **Ruta:** el **Panel del Mensajero** es su Home; la pestaña **Ruta** abre la entrega en curso.

| Escenario | Qué hacer | Resultado esperado |
|---|---|---|
| 4. Sin disponibilidad | Con la disponibilidad apagada, mirar **Pedidos Disponibles** | "Activa tu disponibilidad para ver los pedidos cerca." y ninguna solicitud |
| 1. Aceptar una solicitud | Activar la disponibilidad, revisar el **DOMICILIO** de la tarjeta (el mismo que aceptó el cliente) y tocar **Aceptar Pedido** | Se abre **Ruta en curso** con el comercio y el cliente en el mapa (o "Sin ubicación en el mapa" si falta alguno) y "Cobrar al cliente $ …" (productos más domicilio) |
| 2. Solicitud ya tomada | Con un segundo repartidor aprobado, intentar aceptar la misma solicitud | "Esta solicitud ya no está disponible." |
| 3. Confirmar la entrega | **Confirmar recogida** (pasa a "En camino" y avisa al cliente) → **Confirmar entrega** → escribir el código de 4 dígitos que el cliente ve en su orden | Con el código correcto: "¡Entrega completada!" con la ganancia del viaje (el domicilio) y el resumen: **Productos**, **Domicilio (tu ganancia)** y **Cobrado al cliente**. La orden queda **Entregada** y el cliente recibe el aviso |

**Cómo obtener el código sin interrumpir el flujo.** El código lo ve el cliente en **Historial → la orden → CÓDIGO PARA EL REPARTIDOR**. Lo más cómodo es tener dos teléfonos o emuladores: uno con el cliente y otro con el repartidor. Con un solo dispositivo, antes de entrar como repartidor se entra como cliente, se anota el código y se cierra sesión. **Resumen de hoy** cuenta las entregas confirmadas hoy. Un repartidor lleva una entrega a la vez: mientras tenga una en curso no ve otras. Cerrar sesión.

### 7. HU-23 · Seguimiento y notificaciones de órdenes

- **Preparación:** pasos 25 y 26 ejecutados. Para el push, además, Firebase configurado ([ver arriba](#notificaciones-push-opcional)).
- **Cuenta:** el cliente del paso 4.
- **Ruta:** pestaña **Historial** del cliente, o **Perfil → Historial de compras** → tocar una orden.

| Escenario | Qué hacer | Resultado esperado |
|---|---|---|
| 1. Notificación de cambio de estado | Entrar después de que el comercio marcó la orden **Lista para recoger** (paso 5), o tocar la **campana** del Home | Aparece el aviso "¡Tu orden #… está lista para recoger!". Con Firebase configurado llega además el push, y al tocarlo se abre **Mis órdenes** |
| 2. Confirmar la recepción | En la orden con entrega (ya **Entregada** en el paso 6), tocar **Confirmar recepción** | "¡Listo! Cerramos tu orden. Gracias por tu compra." y la orden pasa a **HISTORIAL** |
| — Confirmar la recogida | En la orden de recogida (**Lista para recoger**), **Ver código de recogida** muestra el código `SC-<número>`; tocar **Confirmar recogida** | La orden queda **Recogida** y pasa al historial |
| 3. Sin órdenes | Entrar con una cuenta Cliente sin compras | "Aún no tienes órdenes" |

**Mis órdenes** tiene las pestañas **En curso** e **Historial**, cada orden con su estado y su barra de progreso, cargadas por páginas. El detalle tiene la línea de tiempo con la hora de cada estado y el resumen de productos; en una entrega, también "Domicilio (se paga al recibir)" y el total con el domicilio incluido. Sin Firebase todo funciona igual con los avisos dentro de la app: lo único que no llega es el push del sistema.

### 8. HU-25 · Calificaciones de comercios y repartidores

- **Preparación:** las órdenes **Recogida** y **Entregada** de los pasos anteriores (el SQL es el del paso 21).
- **Cuenta:** el mismo cliente.
- **Ruta:** **Historial** → pestaña **Historial** → la orden terminada.

| Escenario | Qué hacer | Resultado esperado |
|---|---|---|
| 1. Calificar una orden | **Calificar al comercio** → elegir 5 estrellas, comentario opcional → **Enviar calificación**. En la orden con entrega, también **Calificar al repartidor** | "¡Gracias por tu calificación!" y el promedio del comercio se actualiza |
| 2. Calificar dos veces | Volver a la misma orden | El botón cambia a "Ya calificaste al comercio" (o al repartidor) y no deja calificar otra vez |
| 3. Comercio sin calificaciones | Entrar como el segundo comercio, que nadie ha calificado, y abrir su **Perfil** | "Sin calificaciones" |

El promedio se ve en el **Perfil** del comercio calificado (al volver a entrar con esa cuenta) y en el detalle de las alternativas de la HU-18 con el criterio **Calidad/precio**. Una orden de recogida solo permite calificar al comercio. Cerrar sesión.

### 9. HU-15 · Validación y estado de los reportes

- **Preparación:** pasos 19 y 20 ejecutados; un comercio aprobado con ubicación y productos (paso 0). El colaborador debe estar **en el local**, a menos de 150 m (en el emulador basta con poner su ubicación en las coordenadas del comercio). Se necesita un **segundo colaborador**: cualquier cuenta Cliente con el modo activado (HU-06).
- **Cuenta:** `catalina@gmail.com` (perfil Colaborador).
- **Ruta:** **Reportar precio** (o la pestaña **Reportar Precio**) → establecimiento → producto → precio, foto → **Enviar reporte**. El estado se ve en **Mis últimos reportes** y en **Historial**.

| Escenario | Qué hacer | Resultado esperado |
|---|---|---|
| 1. Reporte validado | Reportar un producto **sin precio**, o uno con un precio parecido (menos de 30 % de diferencia) al registrado | Queda **Verificado** al instante y el detalle del producto (como cliente) muestra el precio con fuente **Comunidad** |
| 2. Reporte rechazado | Enviar otro reporte dudoso (más de 30 % de diferencia) y, con la cuenta del comercio, tocar **Corregir** con el precio correcto (ver abajo) | Queda **Rechazado** con el motivo y el precio reportado no se publica (queda el que escribe el comercio) |
| 3. Requiere confirmación | Reportar un precio **más de 30 %** distinto del registrado | Queda **Pendiente** con el motivo "Espera la confirmación…" |

Para cerrar el escenario 3 hay dos caminos:

- **Otro colaborador**, estando en el local: **Perfil → Reportes por confirmar → Confirmar precio**. El reporte pasa a Verificado y su autor gana los puntos.
- **El comercio**: pestaña **Comunidad** o **Perfil → Reportes de la comunidad** → **Confirmar** o **Corregir** (con el precio correcto). Corregir rechaza el reporte y deja el precio del comercio.

La revisión automática también rechaza sola un reporte cuya ubicación no coincide con el local o cuya foto no existe ("La ubicación no coincide con el establecimiento.", "No se encontró la foto de la etiqueta."). Desde la app no se llega a ese caso porque la app frena antes el envío (HU-14); lo comprueba `pruebas_hu15_hu16_politicas.sql`.

**Deja un reporte sospechoso sin confirmar**: lo necesita la moderación del paso 12. Los avisos de validado o rechazado se ven en el diálogo al entrar o con la campana.

### 10. HU-16 · Puntos, niveles y reputación

- **Preparación:** los reportes del paso anterior.
- **Cuenta:** `catalina@gmail.com`.
- **Ruta:** tarjeta **MIS SMARTPOINTS** del Home, o **Perfil → Mis puntos**.

| Escenario | Qué hacer | Resultado esperado |
|---|---|---|
| 1. Puntos por reporte validado | Después del escenario 1 del paso 9, abrir **Mis puntos** | El saldo sube (10 puntos base, +10 si el producto no tenía precio, +5 si su precio tenía más de 7 días) y el movimiento aparece en **HISTORIAL DE PUNTOS** |
| 2. Reporte rechazado | Después del escenario 2 del paso 9 | No suma puntos. Que el comercio corrija un precio no baja la reputación; un reporte falso (ubicación o foto) o el rechazo del administrador (paso 12) la bajan 5 |
| 3. Subida de nivel | Acumular 100 puntos (o 500) | El nivel pasa de **Nuevo** a **Frecuente** (o a **Experto**) y la barra muestra el progreso al siguiente |

El Home del colaborador muestra solo datos reales: los puntos, el nivel y su progreso (que salen de los puntos acumulados, así que no bajan al canjear) y los últimos reportes. Las misiones del Home ya no son de ejemplo: son las de la HU-31 (paso 15).

### 11. HU-26 · Canje de puntos por incentivos

- **Preparación:** pasos 31 y 32 ejecutados; el colaborador con puntos. Los cuatro incentivos de ejemplo cuestan 100, 150, 200 y 500 puntos. Para probar sin reportar muchas veces, se le pueden dar puntos a la cuenta desde el SQL Editor (solo para la prueba): `update public.perfil_colaborador set puntos_saldo = 300 where id_usuario = (select id_usuario from public.usuario where correo = 'catalina@gmail.com');`.
- **Cuenta:** `catalina@gmail.com`.
- **Ruta:** botón **Canjear** de la tarjeta de puntos del Home (o de **Mis puntos**) → **Canjear puntos**.

| Escenario | Qué hacer | Resultado esperado |
|---|---|---|
| 1. Canje exitoso | **Canjear** en un incentivo que el saldo alcanza → confirmar | "Canjeaste … Te quedan N puntos.", el saldo baja y el movimiento queda en el historial de **Mis puntos** |
| 2. Saldo insuficiente | Mirar un incentivo más caro que el saldo | Dice "Te faltan N pts" y no se puede tocar (la base también rechaza el canje: `pruebas_hu26_politicas.sql`) |

El ícono del reloj abre **Mis canjes** con el historial paginado. Al volver al Home, el saldo baja pero el nivel se mantiene. Cerrar sesión.

### 12. HU-27 · Moderación de reportes de precios

- **Preparación:** pasos 33 y 34 ejecutados. Se necesitan dos cosas en la bandeja: el reporte **Pendiente** que dejamos en el paso 9 y un reporte de **precio incorrecto** de un cliente (cliente → detalle de un producto → **Reportar precio incorrecto** → **Enviar reporte**, HU-13).
- **Cuenta:** `admin@gmail.com`.
- **Ruta:** pestaña **Reportes** o el acceso **Moderación** del Panel → **Moderación de reportes**.

1. La bandeja muestra los dos tipos de reporte, cargados por páginas. Un reporte de colaborador tiene **Validar**, **Rechazar** y **Sancionar** (estos dos piden el motivo). Uno de cliente tiene **Marcar como revisado**.

| Escenario | Qué hacer | Resultado esperado |
|---|---|---|
| 1. Rechazar un reporte sospechoso | **Rechazar** el reporte del colaborador con un motivo | "Rechazaste el reporte y se restó la reputación del colaborador.", sale de la bandeja y la reputación de `catalina@gmail.com` baja 5 (**Sancionar** resta 10) |
| — Reporte de cliente | **Marcar como revisado** en el reporte de precio incorrecto | "Marcaste el reporte como revisado." y sale de la bandeja; el precio no cambia |
| 2. Sin información | Decidir todos los reportes | "No hay información disponible" |

**Validar** un reporte de colaborador publica su precio con la fuente Comunidad y le da sus puntos ("Validaste el reporte. El precio quedó publicado."). Solo el administrador puede moderar: lo comprueba `pruebas_hu27_politicas.sql`.

### 13. HU-28 · El panel al cierre

Volver al **Panel de control** (pestaña **Panel**). Los pedidos de hoy y las órdenes por estado ya muestran las órdenes del recorrido (generadas, rechazada, recogida y entregada), y los reportes de precio pendientes bajaron con la moderación. Las cifras se vuelven a consultar al abrir el panel, al volver de Aprobaciones o de Moderación y al tocar la pestaña **Panel**.

### 14. HU-29 · Incentivos configurables por el administrador

- **Preparación:** pasos 37 y 38 ejecutados (el 37 necesita el 31, el de la HU-26).
- **Cuenta:** `admin@gmail.com`.
- **Ruta:** Panel de control → acceso rápido **Incentivos** → pantalla **Incentivos**.

1. La lista muestra todos los incentivos con su costo en puntos, también los desactivados, marcados **Desactivado**. Al principio están los cuatro de la HU-26 (100, 150, 200 y 500 puntos).
2. Tocar **+** (Nuevo incentivo). Escribir **Nombre** "Bono de prueba", una **Descripción** y **Costo en puntos** 30 (un valor que alcance el saldo del colaborador del paso 16), dejar **Disponible para canjear** activado y tocar **Guardar**. Aparece en la lista.
3. Tocar un incentivo existente (**Editar incentivo**), cambiarle el costo o apagar **Disponible para canjear** y **Guardar**.

| Escenario | Qué hacer | Resultado esperado |
|---|---|---|
| Validaciones | Guardar sin nombre, sin costo, con costo 0 y con el nombre de otro incentivo | "Escribe el nombre del incentivo.", "Escribe el costo en puntos.", "El costo debe ser de al menos 1 punto." y "Ya existe un incentivo con ese nombre." |
| Se refleja en el canje (HU-26) | Con `catalina@gmail.com`, tocar **Canjear** en su Home | Aparece "Bono de prueba" con su costo; el incentivo desactivado no aparece |
| Solo el administrador | Lo comprueba `pruebas_extras_incentivos_admin.sql` | La base rechaza a cualquier otro perfil |

No se pueden borrar incentivos: para retirar uno se desactiva, y así los canjes ya hechos siguen en el historial. Cerrar sesión.

### 15. HU-31 · Misiones del colaborador

- **Preparación:** pasos 41 y 42 ejecutados.
- **Cuenta:** `catalina@gmail.com`.
- **Ruta:** Home del colaborador → sección **MISIONES** → **Ver todas** (o **Misiones para ti**).

Una misión es un producto de un comercio aprobado **sin precio** o con el **precio de más de 7 días**. La recompensa es la de la HU-16: 20 puntos si no tiene precio y 15 si está desactualizado. No se guarda nada: se calcula con los datos del momento.

1. Abrir **Misiones**. Con los datos de la demostración sale el producto de La Paila que quedó sin precio, como "Sin precio registrado" y "+20 pts".
2. Para ver una "Precio desactualizado" (+15 pts), en el SQL Editor:

```sql
alter table public.precio_producto disable trigger precio_producto_fecha;
update public.precio_producto set actualizado_en = now() - interval '10 days'
 where id_producto = (select p.id_producto from public.producto p
                       join public.comercio c on c.id_comercio = p.id_comercio
                      where c.nombre = 'El Gringo' and p.nombre = 'Banano por libra');
alter table public.precio_producto enable trigger precio_producto_fecha;
```

3. Tocar **Actualizar** (arriba a la derecha) y ver la misión nueva.
4. Tocar una misión: abre el flujo de **reporte de precio** (HU-14). Ojo: abre el primer paso, así que hay que elegir el establecimiento y buscar el producto. Hay que estar a menos de 150 m del comercio.
5. Cuando el reporte queda validado, el producto sale de las misiones y los puntos suben (HU-15 y HU-16).

Sin misiones, la lista dice "No hay información disponible". Cerrar sesión.

### 16. HU-33 · Referir a un amigo

- **Preparación:** pasos 45 y 46 ejecutados. Dos cuentas con el modo **Colaborador** activo: `catalina@gmail.com` (la que invita) y otra cuenta Cliente con el modo activado (HU-06).
- **Ruta:** Perfil → **Referir a un amigo**.

1. Con `catalina@gmail.com`: en **TU CÓDIGO** aparece un código con el formato `SC` y 6 letras o números (por ejemplo `SC1234AB`). **Copiar código** muestra "Copiamos tu código.". Cerrar sesión.
2. Con la segunda cuenta: **Perfil → Referir a un amigo** → **¿TE INVITÓ UN AMIGO?** → escribir el código en **Código de tu amigo** → **Usar código**. La cuenta gana 10 puntos.
3. Volver con `catalina@gmail.com`: llega el aviso "Un amigo usó tu código", el saldo sube 25 puntos y el amigo aparece en **AMIGOS QUE USARON TU CÓDIGO**. En **Mis puntos** el movimiento aparece como referido.

| Escenario | Qué hacer | Resultado esperado |
|---|---|---|
| Una sola vez | Que la segunda cuenta use otro código | "Ya usaste el código de un amigo." |
| Su propio código | Escribir el propio | "No puedes usar tu propio código." |
| Código inexistente | Escribir `SCZZZZZZ` | "No encontramos ese código." |
| Formato | Escribir `ABC` | "El código tiene el formato SC1234AB." |

Los puntos de referidos suman al saldo (se canjean en la HU-26) pero **no al nivel**, que solo cuenta los reportes validados. Cerrar sesión.

### 17. HU-34 · Chat de la entrega

- **Preparación:** pasos 47 y 48 ejecutados. **Se prueba dentro del paso 6**: con la entrega ya aceptada y antes de tocar **Confirmar entrega**.
- **Cuentas:** `lina@gmail.com` (repartidor) y el cliente de la orden. Mejor con dos teléfonos.
- **Ruta:** del repartidor, **Ruta en curso → Chat con el cliente**. Del cliente, **Historial → la orden → Chat con el repartidor**.

1. Repartidor: abrir **Chat con el cliente**, escribir un mensaje y tocar **Enviar**.
2. Cliente: llega el aviso "Mensaje de tu repartidor" (también con la campana). En el detalle de la orden, **Chat con el repartidor** muestra el mensaje; responder.
3. Repartidor: tocar **Actualizar** y ver la respuesta ("Mensaje de tu cliente").

| Escenario | Qué hacer | Resultado esperado |
|---|---|---|
| Mensaje vacío | Enviar sin escribir | "Escribe un mensaje." |
| Mensaje largo | Enviar más de 300 caracteres | No se envía: el máximo es 300 |
| Sin repartidor | Abrir una orden con entrega que nadie ha aceptado | No aparece el botón del chat |
| Solo los dos de la orden | Lo comprueba `pruebas_extras_repartidor.sql` | Otro usuario no ve ni escribe en el chat |

El chat **no es en tiempo real**: se actualiza al abrirlo, al enviar y con **Actualizar**. Cada mensaje avisa al otro. Cuando el cliente confirma la recepción (HU-23) el chat se cierra.

### 18. HU-36 · Puntos Smart del repartidor

- **Preparación:** pasos 47 y 48 ejecutados. **Se prueba al terminar el paso 6.**
- **Cuenta:** `lina@gmail.com`.

1. Al escribir el código correcto en **Confirmar entrega**, la pantalla **¡Entrega completada!** muestra **+15 Puntos Smart**.
2. En el **Panel del Mensajero**, el **Resumen de hoy** muestra **PUNTOS SMART** (el total acumulado) y **PROPINAS HOY**.
3. En el SQL Editor: `select u.correo, r.puntos_smart from public.perfil_repartidor r join public.usuario u on u.id_usuario = r.id_usuario;` debe mostrar 15 puntos más para `lina@gmail.com`.

Son 15 puntos por cada entrega confirmada con el código, una sola vez por entrega. Tienen su propio saldo y todavía no se canjean: el prototipo no define incentivos para repartidores.

### 19. HU-35 · Propina al repartidor

- **Preparación:** pasos 47 y 48 ejecutados. Una orden con entrega ya en **Entregada** (paso 6).
- **Cuenta:** el cliente de esa orden (por ejemplo `adri@gmail.com`).
- **Ruta:** Historial → la orden entregada → **Dejar propina al repartidor** → **Propina para tu repartidor**.

1. Sin elegir un valor, tocar **Dejar propina**: "Elige cuánto quieres dejar.".
2. En **ELIGE UN VALOR**, tocar $ 1.000, $ 2.000, $ 3.000 o $ 5.000 y **Dejar propina**: "Gracias, tu repartidor recibirá tu propina.".
3. Volver a abrir la propina de la misma orden: "Dejaste una propina de $ …. ¡Gracias!". Solo se deja una por orden.
4. Entrar con `lina@gmail.com`: llega el aviso "Recibiste una propina" y **PROPINAS HOY** en el Panel del Mensajero la suma.

La base solo acepta propinas de $500 a $50.000, de órdenes con entrega ya entregadas y de su propio cliente. La app **no cobra**: la propina se entrega en efectivo como el resto de la compra. Esas reglas las comprueba `pruebas_extras_repartidor.sql`. Cerrar sesión.

### 20. HU-30 · Quejas y reclamos

- **Preparación:** pasos 39 y 40 ejecutados.
- **Cuentas:** cualquier perfil que no sea administrador (por ejemplo `adri@gmail.com`) y `admin@gmail.com`.
- **Ruta:** Perfil → **Quejas y reclamos**. El administrador: Panel de control → acceso rápido **Quejas**.

1. Cliente: en **Quejas y reclamos** tocar **+** (Nueva queja). Escribir un **Asunto** de 3 a 80 caracteres y **Cuéntanos qué pasó** de 10 a 500, y **Enviar**: "Recibimos tu queja. Te avisaremos cuando la respondamos.". Aparece como **Abierta**. Cerrar sesión.
2. Administrador: en **Quejas** aparece la queja con el nombre de su autor. Tocar **En revisión**: "La queja quedó en revisión.". Luego **Responder**, escribir una **Respuesta** de 10 a 500 caracteres y **Responder**: "Respondiste la queja. El usuario recibió un aviso.". Cerrar sesión.
3. Cliente: llega el aviso "Respondimos tu queja" y en **Quejas y reclamos** queda **Resuelta** con la respuesta.

| Escenario | Qué hacer | Resultado esperado |
|---|---|---|
| Validaciones | Enviar sin asunto o con una descripción corta | "Escribe el asunto de la queja." y "Cuéntanos qué pasó." |
| Queja ya resuelta | Intentar responderla otra vez | "Esta queja ya fue resuelta." |
| Cada uno ve lo suyo | Entrar con otro perfil | Solo ve sus quejas; solo el administrador ve todas |
| Otros perfiles | Repetir el paso 1 con colaborador, comercio y repartidor | Todos tienen **Quejas y reclamos** en su Perfil; el administrador solo las gestiona |

### 21. HU-32 · Ajustes de cuenta, avisos y ayuda

- **Preparación:** pasos 43 y 44 ejecutados.
- **Cuentas:** el cliente, el colaborador y el comercio.
- **Cuidado:** no cambiar el nombre de los comercios de la demostración (`precios_comparacion.sql` los busca por nombre) ni la contraseña de las cuentas de prueba (están en este README). Para probar la contraseña, usar una cuenta nueva o volver a poner `Adri7979`.

**Cliente y colaborador: Perfil → Ajustes de cuenta**

1. **MIS DATOS:** cambiar **Nombre completo** y **Teléfono** y tocar **Guardar datos**: "Guardamos tus datos.". Un teléfono inválido o un nombre vacío muestran su error.
2. **CONTRASEÑA:** escribir **Contraseña nueva** (mínimo 8 caracteres) y **Repite la contraseña** y tocar **Cambiar contraseña**: "Cambiaste tu contraseña.". Cerrar sesión y entrar con la contraseña nueva.
3. Solo el **cliente** ve **NOTIFICACIONES → Recibir avisos**. Apagarlo: los avisos nuevos ya no se crean (ni el push); por ejemplo, el comercio cambia el estado de una orden y el cliente no recibe nada. Volver a encenderlo y repetir: el aviso llega.

**Comercio: Perfil → Ajustes del negocio**

4. Cambiar la **Dirección** y el horario (**Apertura** y **Cierre** con formato HH:mm) y tocar **Guardar cambios**: "Guardamos los datos de tu negocio.". Un cierre antes de la apertura da error. El estado de aprobación no cambia.

**Todos los perfiles: Perfil → Ayuda y soporte**

5. Se ven las **PREGUNTAS FRECUENTES** del perfil (cada rol tiene las suyas) y **¿NECESITAS MÁS AYUDA?**, con un atajo a **Quejas y reclamos** (HU-30), que el administrador no tiene porque las responde.

El repartidor y el administrador no tienen pantalla de ajustes de cuenta.

## Pruebas y validaciones

Hicimos tres tipos de verificación y los mantuvimos separados:

| Tipo | Qué comprueba | Cómo se ejecuta | Resultado |
|---|---|---|---|
| Pruebas automáticas de Flutter | Reglas de negocio, casos de uso, Blocs, pantallas (incluidas pantallas de 320 px), navegación, inyección de dependencias y paginado. Usan repositorios falsos (`test/support/`), no Supabase | `flutter test --concurrency=1` | **1539 pruebas, todas aprobadas** (30 de noviembre de 2026) |
| Análisis estático | Errores, advertencias y estilo | `flutter analyze` | Sin problemas |
| Pruebas SQL en Supabase | Políticas RLS, triggers y funciones contra la base real | Scripts `pruebas_*.sql` en el SQL Editor | Ver la columna "Resultado" de la [tabla de scripts](#scripts-de-la-base-sprints-2-y-3) |
| Pruebas manuales en Android | El GPS, la cámara, el escáner, el mapa, el geocodificador y los flujos con la base real | El recorrido de este README | Sprint 2: las hizo el equipo (ver cada HU). Sprint 3: con el [recorrido del Sprint 3](#recorrido-para-probar-el-sprint-3) |

```powershell
flutter analyze
flutter test --concurrency=1
```

Usamos `--concurrency=1` porque, con poca memoria libre, el compilador de las pruebas se queda sin memoria si corre varios archivos a la vez. Las pruebas automáticas **no** comprueban las políticas RLS reales (para eso están los `pruebas_*.sql`), el selector de archivos del sistema ni el GPS, la cámara, el escáner, el mapa y el push reales: esas partes se prueban en el dispositivo.

| Carpeta de `test/` | Qué comprueba |
|---|---|
| `auth/`, `login/`, `register/`, `session/` | Sprint 1: validadores y casos de uso de inicio de sesión y registro, Blocs (estados, errores, doble envío), pantallas, recuperar y cerrar la sesión |
| `navigation/`, `onboarding/`, `widget_test.dart` | Selección de perfil, bienvenida, Home por perfil, cierre de sesión, y las pestañas y la campana de avisos de cada perfil |
| `di/` | Que el localizador registre y entregue cada dependencia, y que cada cadena se arme con un cliente de Supabase sin conexión |
| `pagination/` | La base de paginado: primera página, siguiente, fin de la lista, errores y mensajes propios |
| `aprobaciones/`, `notificaciones/`, `comercio/`, `colaborador/` | HU-06, HU-07, HU-08 y HU-24: registro, estado, aprobación y avisos |
| `catalog/`, `prices/` | HU-10 y HU-11: CSV, validadores, casos de uso, Blocs, catálogo y Editar Producto |
| `busqueda/`, `confianza/` | HU-12 y HU-13: búsqueda, escáner, detalle por establecimiento, cálculo de la confianza y reporte de precio incorrecto |
| `reportes/`, `validacion/`, `puntos/` | HU-14, HU-15 y HU-16: distancia y reglas del reporte, flujo completo, reglas de validación, confirmaciones, puntos, niveles y reputación |
| `cart/`, `favoritos/`, `explorar/`, `cliente/` | HU-17: carrito, favoritos, exploración y el carrito dentro del `RolShell` del cliente |
| `ubicacion/`, `comparacion/` | HU-19 y HU-18: radio, mapa, algoritmo de las alternativas con los seis escenarios, empates y distancia máxima |
| `orders/`, `calificaciones/` | HU-20, HU-21 y HU-25: compra, transiciones permitidas y no permitidas, Home del comercio y calificaciones |
| `entregas/`, `seguimiento/` | HU-22 y HU-23: asignación, ruta, entrega con código, seguimiento, detalle y push |
| `canje/`, `moderacion/`, `estadisticas/` | HU-26, HU-27 y HU-28: canje, bandeja de moderación y panel del administrador |
| `gestion_incentivos/`, `quejas/`, `misiones/`, `ajustes/`, `referidos/`, `chat_entrega/`, `propinas/` | Extras HU-29 a HU-36: reglas, casos de uso, Blocs y pantallas de cada uno (el chat, la propina y los Puntos Smart también en `entregas/` y `seguimiento/`) |
| `ofertas/` | Ofertas reales del Home y la pantalla Ofertas: descuento, filtro por categoría, vacío, error, agregar al carrito, detalle y 320 px |

## Informe de criterios de calidad

El profesor nos pidió revisar el Sprint 1 con una lista de criterios de calidad. Hicimos la revisión sobre el código, corregimos lo que no cumplía y seguimos aplicando los mismos criterios en los sprints 2 y 3.

| Criterio | Qué hicimos | Dónde está |
|---|---|---|
| Clean Architecture | Separamos cada feature en presentación, dominio y datos. Los casos de uso reciben el repositorio abstracto por constructor y los repositorios reciben su data source por constructor. Ninguna clase del dominio importa la capa de datos. Los data sources reciben el `SupabaseClient` por constructor en vez de leer `Supabase.instance` por dentro. | `lib/features/*/`, `lib/core/di/` |
| Inyección de dependencias con GetIt (patrón Service Locator) | Un único archivo, `injector.dart`, registra el cliente de Supabase, los data sources, los repositorios, los casos de uso y los Blocs. `main.dart` lo llama una vez al arrancar y `app_router.dart` pide cada Bloc con `sl<...>()`. Todas las historias de los sprints 2 y 3 se registran en el mismo archivo. Ver la [auditoría del Service Locator](#auditoría-del-service-locator-getit). | `lib/core/di/injector.dart`, `lib/main.dart`, `lib/app_router.dart`, `test/di/` |
| BLoC | Cada pantalla con datos tiene su Bloc con eventos y estados. Las pantallas solo envían eventos y se redibujan según el estado; no tienen lógica de negocio. | `lib/features/*/presentation/bloc/` |
| Reutilización de componentes | Sacamos a widgets compartidos lo que se repetía: `BotonAtras`, `mostrarProximamente`, `mostrarAviso`, los campos de login y registro, la lista paginada (`PaginatedListView`), el mapa reutilizable de la HU-19 (lo usan la HU-18 y la HU-22) y el kit visual por perfil (`TemaRol`, botones, tarjetas, menús). | `lib/core/ui/`, `lib/components/` |
| Carpetas y convenciones | Organizamos por feature y por capa, con archivos en `snake_case` y clases en `PascalCase`. Las constantes de tablas, columnas, funciones SQL, rutas e imágenes están en `core/constants/` y `core/routes/`; ningún data source ni pantalla escribe el nombre de una tabla o de una función como texto suelto. | `lib/core/`, `lib/features/` |
| Diseño | Los colores y estilos salen de `TemaRol` (por perfil), `ColoresEstado` y `ColoresUi`; fuera de `core/ui/roles/` ninguna pantalla escribe un `Color(0x…)`. Arreglamos los desbordes de texto en pantallas angostas: las pantallas nuevas tienen pruebas a 320 px. | `lib/core/ui/roles/` |
| Navegación | Flecha de regreso en bienvenida, selección de perfil, login y registro. La app arranca en la bienvenida. Al cerrar sesión borramos el historial, así que no se puede regresar al Home con el botón atrás. Las pestañas de cada perfil abren sus pantallas reales. | `lib/app.dart`, `lib/core/routes/`, `lib/features/home/` |
| Manejo de errores y experiencia de usuario | Los errores de Supabase se traducen a mensajes en español. Los formularios validan antes de enviar, muestran carga y no dejan enviar dos veces. Las listas tienen estados de carga, vacío y error con **Reintentar**. Los botones de funciones fuera del alcance muestran "Esta función estará disponible próximamente." en vez de quedar sin respuesta. | `lib/features/auth/domain/failures/`, `lib/core/ui/` |
| Calidad y pruebas | `flutter analyze` no reporta problemas y `flutter test` pasa las 1539 pruebas. Cada historia tiene además su script de pruebas SQL. | `test/`, `docs/sql/` |
| Paginado | Base reutilizable: `PageRequest`, `PagedResult`, `PaginatedBloc<T>` y `PaginatedListView<T>`. La usan todas las listas con datos de Supabase: solicitudes (HU-24), catálogo (HU-10), búsqueda (HU-12), reportes (HU-14 y HU-15), exploración y favoritos (HU-17), historial de puntos (HU-16), órdenes del comercio (HU-21), solicitudes de entrega (HU-22), órdenes del cliente (HU-23), incentivos y canjes (HU-26) y la bandeja de moderación (HU-27). | `lib/core/pagination/`, `lib/core/ui/pagination/`, `test/pagination/` |

### Auditoría del Service Locator (GetIt)

Revisamos que la app implemente el patrón Service Locator y dónde se aplica. **Conclusión: sí lo implementa.**

| Pieza | Dónde | Qué hace |
|---|---|---|
| Contenedor | `lib/core/di/injector.dart` (`final GetIt sl`) | Es el único contenedor. No hay otro. |
| Registro | `setupDependencies()`, llamada una vez desde `lib/main.dart` | Registra, de adentro hacia afuera: `SupabaseClient` → data sources → repositorios (con el tipo del contrato) → casos de uso → Blocs. Es idempotente: llamarla de nuevo no duplica registros. |
| Consulta | `lib/app_router.dart` | Es el único lugar que pide dependencias con `sl<...>()`, para dárselas a cada pantalla con `BlocProvider`. Las pantallas y los Blocs no conocen el localizador. |
| Parámetros | `registerFactoryParam` | Los Blocs que necesitan un dato de la pantalla (por ejemplo, `DecisionSolicitudBloc`, `ProductoFormBloc`, `PrecioProductoBloc`, `DetalleProductoBloc`, `DisponibilidadBloc`, `DetalleOrdenBloc` y `CalificarOrdenBloc`). |
| Registros con nombre | `InstanciasSl` | Cuando un tipo se usa dos veces (por ejemplo `PaginatedBloc<Producto>` en el catálogo y en el reporte, o las listas de exploración y de favoritos), cada uso lleva su nombre. |

Ciclo de vida: los data sources, repositorios y casos de uso son `registerLazySingleton` (no guardan estado); los Blocs son `registerFactory`, porque guardan estado y cada pantalla debe tener el suyo. `CarritoBloc` y `FavoritosBloc` son fábricas, pero el `RolShell` del cliente crea una sola instancia de cada uno por sesión y la comparte con todas sus pantallas.

Los plugins de dispositivo (`geolocator`, `image_picker`, `permission_handler`, `geocoding` y Firebase) quedan detrás de contratos del dominio (`ServicioUbicacion`, `SelectorFoto`, `NotificacionesPush`…), así que las pruebas los reemplazan por dobles. `mobile_scanner` y `flutter_map` solo aparecen en las pantallas, porque son widgets y no lógica de datos.

Para repetir las comprobaciones:

```bash
grep -rn "Supabase.instance" lib
grep -rn -E "\bsl<|GetIt\." lib | grep -v "lib/core/di/injector.dart"
grep -rln -E "package:(flutter|supabase_flutter|get_it|flutter_bloc|file_picker)/" lib/features/*/domain
flutter test test/di
```

La primera solo debe mostrar `injector.dart`; la segunda, solo `app_router.dart`; la tercera no debe mostrar nada.

### Decisiones de diseño

- **Fondo blanco** en login y registro; los campos conservan el gris claro del diseño. Los colores salen de `TemaRol`; no definimos otra paleta.
- **Administrador en el registro**: no aparece como opción porque lo asignamos nosotros.
- **Teléfono opcional**: la columna `usuario.telefono` admite nulos. Si se escribe, se valida el formato.
- **Colaborador** crea también su fila inicial en `perfil_colaborador` (los valores 0/1/0 los exige la política).
- **Reglas que el backlog dejaba al equipo**, cada una en un solo lugar: la confianza del precio (`ConfianzaReglas`, HU-13), el 30 % de diferencia y los puntos (`ValidacionReglas` y `PuntosReglas`, HU-15 y HU-16), los niveles (`NivelColaborador`), la fórmula de Calidad/precio (`ComparacionReglas`, HU-18), el radio de 1 a 20 km (`RadioReglas`, HU-19), las transiciones de las órdenes (HU-21) y la sanción de la moderación (`ModeracionReglas`, HU-27). Los valores están en el informe de cada historia.
- **Imágenes**: ilustraciones propias en `assets/images/` (avatar de muestra por perfil, logo, imagen de la segunda bienvenida y banner del registro); si no cargan, se muestran las iniciales.

## Limitaciones conocidas y pendientes

**Pendientes en Supabase y servicios externos**

- Los scripts 1 a 36 de la tabla están ejecutados y todas sus pruebas SQL dieron sus filas en `OK` (29 de noviembre de 2026), incluidas las del domicilio contraentrega y las de las ofertas del Home.
- Los scripts 37 a 48 son los de los extras del prototipo. Todos se ejecutaron y todas sus pruebas dieron todas sus filas en `OK` (30 de noviembre de 2026). Tres pruebas (42, 44 y 46) se corrigieron antes de pasar porque su preparación o una comprobación estaba mal escrita; las funciones no cambiaron. Se ejecutan en este orden, cada uno seguido de su prueba: `extras_incentivos_admin`, `extras_quejas`, `extras_misiones`, `extras_ajustes`, `extras_referidos` y `extras_repartidor`. `extras_repartidor.sql` vuelve a crear `confirmar_entrega()` y `resumen_repartidor_hoy()`: si algún día se vuelve a ejecutar `sprint3_hu22.sql`, hay que ejecutarlo después.
- Las notificaciones push están configuradas en nuestro proyecto (Firebase, `google-services.json`, la Edge Function `enviar-push` y su webhook) y se comprobaron en un teléfono real. Esas credenciales no se suben al repositorio: quien clone el proyecto necesita las suyas, y sin ellas los avisos se ven solo dentro de la app.

**Diferencias con lo planeado**

- **HU-22:** el backlog no muestra ganancias porque SmartCart no definía cómo se pagan las entregas. Lo definimos nosotros, el domicilio contraentrega: $3.000 más $800 por km (`tarifa_entrega()`, en `sprint3_hu20_hu25.sql`), calculado al confirmar la compra, guardado en `orden.tarifa_entrega`, pagado por el cliente al recibir y cobrado por el repartidor. La app no procesa el pago: es en efectivo, como el resto de la compra.
- **Fuente "Cadenas":** no hay integración con supermercados de cadena; los precios vienen de comercios registrados y de la comunidad. Ninguna cadena colombiana ofrece una API pública de precios, y extraerlos de sus tiendas en línea sin permiso no es legal. Las alternativas abiertas están en [Trabajo futuro](#trabajo-futuro-fuentes-de-precios-legales).

**Fuera del alcance**

- **Continuar con Google** y **¿Olvidaste tu contraseña?** están en el diseño, pero no están implementados (muestran "próximamente"). Google requiere configurar el proveedor y los enlaces de retorno en Supabase.
- Del prototipo del administrador quedaron sin construir **Gestionar cadenas registradas** e **Integraciones**: dependen de la fuente "Cadenas", que no existe porque ninguna cadena ofrece una API pública de precios (ver [Trabajo futuro](#trabajo-futuro-fuentes-de-precios-legales)). Todo lo demás que se quitó al principio (quejas, misiones, incentivos del administrador, ajustes, ayuda, notificaciones, referidos y el chat, la propina y los "Puntos Smart" del repartidor) se construyó después como extras; ver [Extras del prototipo](#extras-del-prototipo).

**Comportamientos que conviene conocer**

- **Registro y aprobación (HU-07, HU-08 y HU-24):** un comercio o un repartidor rechazado no puede volver a enviar su registro desde la app.
- **Avisos:** salen en un diálogo al entrar al Home o al tocar la campana; no se actualizan solos mientras la pantalla está abierta (salvo el push, si Firebase está configurado). Las listas se actualizan al abrirlas, al volver a ellas o con **Actualizar**.
- **Catálogo (HU-10 y HU-11):** las categorías son fijas; eliminar un producto es definitivo; el CSV admite hasta 500 filas; una promoción por producto; precios en pesos enteros; las fotos (hasta 5 MB) quedan públicas en el bucket `productos` y las reemplazadas no se borran. La vigencia de la promoción se compara con la fecha del teléfono.
- **Búsqueda y detalle (HU-12 y HU-13):** "el mismo producto" se reconoce por código de barras o, si no tiene, por nombre y marca exactos. La confianza se calcula con la fecha del teléfono: si el reloj está mal, los días se calculan mal. En el emulador no hay cámara: el escáner ofrece "Escribir el código".
- **Reporte y validación (HU-14 y HU-15):** el colaborador debe estar a menos de 150 m; un comercio sin ubicación no sale como lugar de reporte. La pantalla de reportes por confirmar no muestra la foto de la etiqueta (el bucket `reportes` es privado) y confirmar un reporte no da puntos a quien confirma.
- **Puntos y canje (HU-16 y HU-26):** los cuatro incentivos y sus costos son de ejemplo, definidos por nosotros; el canje queda registrado, pero la entrega del incentivo en sí (el bono o el domicilio) no está dentro de la app.
- **Carrito y comparación (HU-17 y HU-18):** hasta 99 unidades por producto y 100 productos distintos. La distancia es en línea recta. El ahorro se calcula sobre los productos que tienen precio en el carrito actual y en la alternativa.
- **Ubicación (HU-19):** buscar una dirección usa el geocodificador del teléfono (no funciona en Windows y puede fallar en emuladores sin Google Play). Sin internet el mapa muestra el círculo y los puntos, pero no las calles.
- **Órdenes (HU-20 a HU-23):** no hay pagos dentro de la app; la compra se paga en el establecimiento o al recibir, y el domicilio, al recibir. Las ventas del comercio (HU-21) y las cifras del panel (HU-28) cuentan solo los productos. Las órdenes con entrega anteriores al domicilio no lo tienen guardado: al repartidor le aparece calculado con la misma fórmula. Un repartidor lleva una entrega a la vez. El código de recogida es `SC-<número de la orden>`. Si una cuenta fuera a la vez dueña de un comercio y repartidora, sus dos promedios de calificación se mezclarían (se guardan en `usuario`).
- **Panel del administrador (HU-28):** "Usuarios registrados" va por rol (una cuenta con dos perfiles cuenta en ambos), y "Reportes de precio" pendientes cuenta la tabla `reporte_precio`; los reportes de precio incorrecto de los clientes se revisan en la moderación.
- **Extras del prototipo (HU-29 a HU-36):**
  - Tienen pruebas automáticas. Sus scripts SQL ya están ejecutados y todas sus pruebas dieron `OK`. Su prueba en Android sigue pendiente.
  - **Referidos (HU-33):** no hay tope de invitados, y una persona puede crear cuentas nuevas para ganar los 25 puntos. El backlog no define límites; para producción habría que acotarlos.
  - **Avisos (HU-32):** el cliente que los apaga deja de recibir todos, incluidos los cambios de estado de sus órdenes y el push. Solo el cliente ve esa opción.
  - **Ajustes (HU-32):** solo el cliente y el colaborador editan sus datos y su contraseña, y no se pide la contraseña actual. El comercio edita su negocio. El repartidor y el administrador no tienen pantalla de ajustes.
  - **Misiones (HU-31):** tocar una abre el flujo de reporte, pero no trae el producto: hay que elegir el establecimiento y buscarlo. La lista no depende de la ubicación del colaborador.
  - **Chat (HU-34):** no es en tiempo real; se actualiza al abrirlo, al enviar y con **Actualizar**.
- La app declara el permiso `INTERNET` en el manifiesto de Android: sin él, una versión *release* no se conecta a Supabase.

## Extras del prototipo

Funcionalidades del prototipo que ninguna historia cubría y que agregamos al final. Les asignamos los identificadores **HU-29 a HU-36** (ver el [estado de los extras](#extras-del-sprint-3-hu-29-a-hu-36)). Cada una tiene su carpeta en `lib/features/`, su script en `docs/sql/` con su prueba y sus pruebas automáticas.

| Extra | Quién | Dónde está | Cómo funciona |
|---|---|---|---|
| **HU-30 · Quejas y reclamos** | Cliente, colaborador, comercio y repartidor envían; el administrador gestiona | Perfil → Quejas y reclamos; en el administrador, la tarjeta Quejas del Home | La persona envía asunto y descripción y ve sus quejas con su estado. El administrador las pasa a "en revisión" o las responde, y el autor recibe un aviso con la respuesta |
| **HU-29 · Incentivos del administrador** | Administrador | Home del administrador → Incentivos | Crea, edita y desactiva los incentivos que el colaborador canjea (HU-26); antes solo se cambiaban en la tabla `incentivo` |
| **HU-31 · Misiones** | Colaborador | Home del colaborador → Misiones | Lista los productos de comercios aprobados sin precio o con precio de más de 7 días, con la recompensa de la HU-16 (20 o 15 puntos). Se calculan de datos reales; tocar una abre el flujo de reporte de precio (hay que elegir el establecimiento y el producto) |
| **HU-32 · Ajustes de cuenta** | Cliente y colaborador | Perfil → Ajustes de cuenta | Editar el nombre y el teléfono y cambiar la contraseña (mínimo 8 caracteres, con Supabase Auth) |
| **HU-32 · Ajustes del negocio** | Comercio | Perfil → Ajustes del negocio | Editar el nombre, la dirección y el horario. El estado de aprobación no cambia |
| **HU-32 · Notificaciones** | Cliente | Perfil → Ajustes de cuenta → Notificaciones | Activar o desactivar los avisos. Con los avisos apagados no se crean notificaciones nuevas, y por eso tampoco sale el push |
| **HU-32 · Ayuda y soporte** | Todos | Perfil → Ayuda y soporte | Preguntas frecuentes de cada perfil y un atajo a las quejas |
| **HU-33 · Referir a un amigo** | Colaborador | Perfil → Referir a un amigo | Cada colaborador tiene un código (`SC` y 6 letras o números). Quien lo comparte gana 25 puntos por amigo y el amigo gana 10 al usarlo, una sola vez. Suman al saldo canjeable, no al nivel |
| **HU-34 · Chat de la entrega** | Cliente y repartidor | Ruta en curso del repartidor y detalle de la orden del cliente | Mensajes de hasta 300 caracteres mientras la entrega tiene repartidor y no está cerrada. Solo lo ven los dos de esa orden y cada mensaje avisa al otro |
| **HU-35 · Propina** | Cliente | Detalle de la orden entregada → Dejar propina | De $500 a $50.000, una sola vez por orden. El repartidor recibe un aviso y la ve en su resumen de hoy |
| **HU-36 · Puntos Smart del repartidor** | Repartidor | Entrega completada y Panel del Mensajero | 15 puntos por cada entrega confirmada con el código. Tienen su propio saldo (`perfil_repartidor.puntos_smart`) y todavía no se canjean |

Decisiones que tomamos porque el prototipo no las definía:

- **Pagos:** la app sigue sin procesar pagos. La propina se registra y se avisa, pero se entrega en efectivo como el resto de la compra.
- **Chat:** no es en tiempo real. Los mensajes se actualizan al abrir el chat, al enviar uno y con **Actualizar**; el aviso llega por las notificaciones.
- **Puntos del repartidor:** el prototipo mostraba "+15 Puntos Smart" sin explicar para qué servían. Los guardamos aparte de los del colaborador y no se canjean: no hay incentivos pensados para repartidores.
- **Referidos:** el amigo escribe el código en la misma pantalla del colaborador, así que tiene que activar antes el modo Colaborador.

## Trabajo futuro: fuentes de precios legales

La fuente "Cadenas" del diseño original quedó sin implementar. Al cerrar el proyecto revisamos qué alternativas legales había, porque es lo primero que haríamos para seguir con SmartCart. Encontramos esto:

**Las cadenas no tienen una API pública de precios.** Ni Éxito, ni Carulla, ni Olímpica, ni D1, ni Ara, ni Jumbo ofrecen una para terceros, y tampoco Rappi ni Merqueo. Sus tiendas en línea muestran precios, pero sus términos de uso no autorizan extraerlos para otra aplicación. Hacerlo sería *scraping* sin permiso: lo pueden bloquear en cualquier momento y expone al proyecto a un reclamo. Por eso lo descartamos. La vía correcta con una cadena es un **convenio**: pedirle acceso a su catálogo o a un archivo de precios. A eso se refería el Product Backlog con "integración autorizada".

**Estas fuentes sí son abiertas y legales, y encajan con lo que ya construimos:**

| Fuente | Qué ofrece | Cómo lo usaríamos en SmartCart | Límites |
|---|---|---|---|
| **SIPSA del DANE** (Sistema de Información de Precios del Sector Agropecuario), publicado como datos abiertos en datos.gov.co | Precios mayoristas de frutas, verduras, carnes, lácteos y granos en las centrales de abasto del país, incluida Cavasa en Cali, consultables por API | Un "precio de referencia mayorista" junto al precio del comercio en el detalle (HU-13). También una regla más para la validación de reportes (HU-15): avisar cuando un precio reportado se aleja demasiado de la referencia | Son precios mayoristas, no de góndola, y su frecuencia de actualización depende del producto. Sirven de referencia, no para comprar |
| **Open Food Facts** | Base abierta de productos por código de barras: nombre, marca, categoría, foto e ingredientes, con API gratuita y licencia abierta (ODbL) | Al escanear un código en el catálogo (HU-10) o en el reporte de precio (HU-14), llenar solos el nombre, la marca y la foto. Habría menos errores de digitación y el mismo producto se reconocería mejor entre comercios (HU-12 y HU-18) | No trae precios. Hay que citar la fuente y respetar las condiciones de la licencia. No todos los productos colombianos están |
| **Open Prices** (del mismo proyecto Open Food Facts) | Precios reportados por la comunidad, con datos abiertos y API | Una fuente complementaria a nuestra comunidad colaboradora, mostrada con su propia fuente y su fecha (HU-13) | Probablemente tiene pocos datos de Colombia; no reemplaza a los comercios ni a nuestros colaboradores |

**Cómo lo integraríamos sin romper la arquitectura.** Cada fuente sería un data source más en la capa de datos, detrás de un contrato del dominio, igual que hicimos con Supabase y Firebase. La app nunca llamaría directo a la API externa: una Edge Function de Supabase o un proceso programado traería los datos a nuestras tablas, con su fuente y su fecha. Así se conservan las reglas de confianza de la HU-13 y las políticas RLS. Antes de usar cualquiera de estas fuentes hay que revisar sus términos y su licencia vigentes.

## Pendientes de probar en Android

**Al 30 de noviembre de 2026 ya probamos en Android la HU-28, la HU-19 y la HU-18** (la comparación del carrito con los tres criterios). Faltan las historias de esta tabla, que incluye los **extras HU-29 a HU-36** (negrita). Conviene seguir **en este orden**, porque cada una deja los datos que necesita la siguiente. Los pasos completos de cada una están en el [recorrido del Sprint 3](#recorrido-para-probar-el-sprint-3).

**Lo que ya está listo, no hay que repetirlo:**
- En Supabase están ejecutados los scripts 1 a 48 y el 2a, y todas sus pruebas dieron `OK`.
- Están cargados los datos de la demostración ([docs/ejemplos](docs/ejemplos/README.md)): **La Paila** (45 productos), **El Gringo** (32) y **La Sazón De La Negra** (29), con precios, calificaciones y tres promociones.
- Firebase está configurado para el push (HU-23): proyecto, `google-services.json`, función `enviar-push` y webhook, y el push ya se comprobó en un teléfono real.

**Los scripts 37 a 48 de los extras también están ejecutados**, y todas sus pruebas dieron `OK` (30 de noviembre de 2026). Si se prueba contra otra base de Supabase, hay que ejecutarlos en este orden, cada uno seguido de su prueba: `extras_incentivos_admin`, `extras_quejas`, `extras_misiones`, `extras_ajustes`, `extras_referidos` y `extras_repartidor`. Sin ellos, las pantallas de los extras muestran un error al abrirlas.

| ✔ | Orden | Qué probar | Cuenta | Dónde están los pasos | Qué necesita antes |
|---|---|---|---|---|---|
| ☐ | 1 | **Ofertas del Home** (lo que falta de la HU-18) | Cliente `adri@gmail.com` | [Paso 3b](#3b-ofertas-del-home-del-cliente-cierre-del-sprint) | Nada: las promociones ya están (Yogur fresa en La Paila, Chocolate en El Gringo, Detergente en La Sazón) |
| ☐ | 2 | **HU-20** · Confirmar la compra y el domicilio contraentrega | Cliente `adri@gmail.com` | [Paso 4](#4-hu-20--confirmación-del-carrito-y-generación-de-órdenes) | El carrito de demostración. Dejar creadas tres órdenes: una de **recogida**, una con **entrega** y otra para rechazar |
| ☐ | 3 | **HU-21** · El comercio acepta, prepara y rechaza | La cuenta del comercio de cada orden (por ejemplo `paila@gmail.com`) | [Paso 5](#5-hu-21--gestión-de-órdenes-del-comercio) | Las órdenes de la fila 2. Llevar la de entrega hasta **Lista para recoger** |
| ☐ | 4 | **HU-22** · El repartidor acepta, recoge y entrega con el código | Repartidor `lina@gmail.com` | [Paso 6](#6-hu-22--solicitud-y-entrega-por-el-repartidor) | La orden con entrega en **Lista para recoger** y el código de 4 dígitos que el cliente ve en su orden. Mejor con dos teléfonos: cliente y repartidor |
| ☐ | 5 | **HU-34** · **Chat de la entrega** | Repartidor `lina@gmail.com` y el cliente de la orden | [Paso 17](#17-hu-34--chat-de-la-entrega) | **Se prueba dentro de la fila 4**: con la entrega aceptada y antes de confirmar la entrega. Scripts 47 y 48 (ya ejecutados) |
| ☐ | 6 | **HU-36** · **Puntos Smart del repartidor** | Repartidor `lina@gmail.com` | [Paso 18](#18-hu-36--puntos-smart-del-repartidor) | **Se prueba al terminar la fila 4**: al confirmar la entrega con el código. Scripts 47 y 48 (ya ejecutados) |
| ☐ | 7 | **HU-23** · Seguimiento, avisos, push y confirmar recogida o recepción | Cliente `adri@gmail.com` | [Paso 7](#7-hu-23--seguimiento-y-notificaciones-de-órdenes) | Las órdenes de las filas anteriores. El push ya se comprobó en un teléfono real; falta el resto de la HU-23 |
| ☐ | 8 | **HU-35** · **Propina al repartidor** | Cliente `adri@gmail.com` y repartidor `lina@gmail.com` | [Paso 19](#19-hu-35--propina-al-repartidor) | Una orden con entrega **Entregada** (fila 4). Scripts 47 y 48 (ya ejecutados) |
| ☐ | 9 | **HU-25** · Calificar al comercio y al repartidor | Cliente `adri@gmail.com` | [Paso 8](#8-hu-25--calificaciones-de-comercios-y-repartidores) | Una orden **Recogida** y otra **Entregada** |
| ☐ | 10 | **HU-15** · Reporte validado, rechazado y por confirmar | Colaborador `catalina@gmail.com`, otro colaborador y el comercio | [Paso 9](#9-hu-15--validación-y-estado-de-los-reportes) | Estar a menos de 150 m del comercio (en el emulador, poner la ubicación en la del comercio). **Dejar un reporte pendiente sin confirmar** para la fila 16 |
| ☐ | 11 | **HU-16** · Puntos, nivel y reputación | Colaborador `catalina@gmail.com` | [Paso 10](#10-hu-16--puntos-niveles-y-reputación) | Los reportes de la fila 10 |
| ☐ | 12 | **HU-33** · **Referir a un amigo** | `catalina@gmail.com` y otra cuenta con el modo Colaborador | [Paso 16](#16-hu-33--referir-a-un-amigo) | Scripts 45 y 46 (ya ejecutados). Los 25 puntos que gana Catalina le sirven para la fila 15 |
| ☐ | 13 | **HU-31** · **Misiones del colaborador** | Colaborador `catalina@gmail.com` | [Paso 15](#15-hu-31--misiones-del-colaborador) | Scripts 41 y 42 (ya ejecutados). Para ver una misión de "Precio desactualizado", la consulta del paso 15 |
| ☐ | 14 | **HU-29** · **Incentivos configurables** | Administrador `admin@gmail.com` | [Paso 14](#14-hu-29--incentivos-configurables-por-el-administrador) | Scripts 37 y 38 (ya ejecutados). Crear un incentivo barato (por ejemplo 30 puntos) para la fila siguiente |
| ☐ | 15 | **HU-26** · Canjear puntos e historial de canjes | Colaborador `catalina@gmail.com` | [Paso 11](#11-hu-26--canje-de-puntos-por-incentivos) | Puntos suficientes (reportes de la fila 10 y referidos de la fila 12). El paso 11 trae una consulta para dárselos si no alcanzan. Probar también el incentivo nuevo de la fila 14 |
| ☐ | 16 | **HU-27** · Moderar reportes | Administrador `admin@gmail.com` | [Paso 12](#12-hu-27--moderación-de-reportes-de-precios) | El reporte pendiente de la fila 10 y un reporte de precio incorrecto de un cliente (HU-13) |
| ☐ | 17 | **HU-30** · **Quejas y reclamos** | Cualquier perfil y administrador `admin@gmail.com` | [Paso 20](#20-hu-30--quejas-y-reclamos) | Scripts 39 y 40 (ya ejecutados) |
| ☐ | 18 | **HU-32** · **Ajustes de cuenta, avisos y ayuda** | Cliente, colaborador y comercio | [Paso 21](#21-hu-32--ajustes-de-cuenta-avisos-y-ayuda) | Scripts 43 y 44 (ya ejecutados). No cambiar el nombre de los comercios de la demostración ni las contraseñas de las cuentas de prueba |
| ☐ | 19 | **HU-28** · El panel al cierre | Administrador `admin@gmail.com` | [Paso 13](#13-hu-28--el-panel-al-cierre) | Lo anterior: las cifras deben mostrar las órdenes, los reportes y las quejas del recorrido |

**Consejos para no trabarse:**
- Para cambiar de perfil: **Perfil → Cerrar sesión → Selecciona tu perfil**. Las contraseñas están en [Cuentas de prueba](#cuentas-de-prueba).
- Los avisos (orden nueva, cambio de estado, reporte validado, mensaje del chat, propina, queja respondida) salen al entrar al Home o al tocar la **campana**.
- En la comparación y la compra, dejar **Sin límite** en la distancia máxima: El Gringo y La Sazón están en Jamundí y La Paila en Cali.
- Si algo no sale como dice el recorrido, anotar el paso y el mensaje que muestra la app, con una captura.

**Al terminar cada fila**, marcarla con ☑ en esta tabla y registrarla como "Probada en Android", con la fecha, en la [tabla de estado](#estado-final-de-las-historias-de-usuario) (las HU-29 a HU-36, en la de [extras](#extras-del-sprint-3-hu-29-a-hu-36)).

## Equipo

- Adri Jhoanny Martínez Murillo
- Daniel Stiven Trujillo Marín
- Carol Andrea Mosquera Mena
- Angy María Hurtado Osorio
- Laura Isabella Coral García
