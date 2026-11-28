import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartcart/core/domain/user_role.dart';
import 'package:smartcart/core/pagination/paginated_bloc.dart';
import 'package:smartcart/core/routes/app_routes.dart';
import 'package:smartcart/features/auth/domain/failures/auth_failure.dart';
import 'package:smartcart/features/comercio/presentation/bloc/comercio_bloc.dart';
import 'package:smartcart/features/comercio/presentation/bloc/comercio_event.dart';
import 'package:smartcart/features/home/presentation/pages/role_shell.dart';
import 'package:smartcart/features/orders/domain/entities/estado_orden.dart';
import 'package:smartcart/features/orders/domain/entities/orden_comercio.dart';
import 'package:smartcart/features/orders/domain/entities/tipo_entrega.dart';
import 'package:smartcart/features/orders/presentation/pages/orden_comercio_detalle_page.dart';
import 'package:smartcart/features/orders/presentation/pages/ordenes_comercio_page.dart';
import 'package:smartcart/features/session/ui/bloc/session_bloc.dart';

import '../support/fakes.dart';
import '../support/fakes_ordenes_comercio.dart';
import '../support/pump_helpers.dart';

/// El Home del comercio aprobado dentro del `RolShell`, como lo arma la app.
Future<TestEnv> _pumpHome(
  WidgetTester tester, {
  void Function(TestEnv env)? prepare,
  double ancho = 420,
  void Function(RouteSettings ruta)? alNavegar,
}) async {
  setScreenSize(tester, ancho, 2000);
  final env = TestEnv()..iniciarSesionComoComercioAprobado();
  prepare?.call(env);
  await tester.pumpWidget(
    MaterialApp(
      onGenerateRoute: (settings) {
        alNavegar?.call(settings);
        return stubRoutes(settings);
      },
      home: MultiBlocProvider(
        providers: [
          BlocProvider<SessionBloc>(create: (_) => env.sessionBloc()),
          BlocProvider<ComercioBloc>(
            create: (_) => env.comercioBloc()..add(ComercioStarted()),
          ),
        ],
        child: RolShell(
          rol: UserRole.comercio,
          profile: profileWith({UserRole.comercio}),
          crearResumenOrdenes: env.resumenOrdenesBloc,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return env;
}

Future<TestEnv> _pumpLista(
  WidgetTester tester, {
  void Function(TestEnv env)? prepare,
  double ancho = 420,
  void Function(RouteSettings ruta)? alNavegar,
}) async {
  setScreenSize(tester, ancho, 1400);
  final env = TestEnv()..iniciarSesionComoComercioAprobado();
  prepare?.call(env);
  final bloc = env.ordenesComercioBloc()..add(PaginatedStarted());
  addTearDown(bloc.close);
  await tester.pumpWidget(
    MaterialApp(
      onGenerateRoute: (settings) {
        alNavegar?.call(settings);
        return stubRoutes(settings);
      },
      home: BlocProvider<PaginatedBloc<OrdenComercio>>.value(
        value: bloc,
        child: const OrdenesComercioPage(),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return env;
}

Future<TestEnv> _pumpDetalle(
  WidgetTester tester,
  OrdenComercio orden, {
  void Function(TestEnv env)? prepare,
  double ancho = 420,
}) async {
  setScreenSize(tester, ancho, 1400);
  final env = TestEnv()..iniciarSesionComoComercioAprobado();
  env.ordenesComercio.lista.add(orden);
  prepare?.call(env);
  final bloc = env.ordenComercioBloc(orden);
  addTearDown(bloc.close);
  await tester.pumpWidget(
    MaterialApp(
      home: BlocProvider.value(
        value: bloc,
        child: const OrdenComercioDetallePage(),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return env;
}

Future<void> _tocar(WidgetTester tester, String texto) async {
  await tester.tap(find.text(texto));
  await tester.pumpAndSettle();
}

void main() {
  group('Home del comercio', () {
    testWidgets('muestra las ventas de hoy, los pedidos activos y las órdenes '
        'recientes reales, sin datos de ejemplo', (tester) async {
      await _pumpHome(tester, prepare: (env) {
        env.ordenesComercio.lista.addAll([
          ordenComercio(id: 'a', numero: 1002),
          ordenComercio(
              id: 'b',
              numero: 1001,
              estado: EstadoOrden.recogida,
              total: 25000),
        ]);
      });

      expect(find.text('VENTAS HOY'), findsOneWidget);
      expect(find.text('\$ 25.000'), findsNWidgets(2)); // ventas y la orden
      expect(find.text('PEDIDOS ACTIVOS'), findsOneWidget);
      expect(find.text('1'), findsOneWidget);
      expect(find.text('#1002'), findsOneWidget);
      expect(find.text('Orden generada'), findsOneWidget);
      expect(find.text('Recogida'), findsOneWidget);
      expect(find.text('3 unidades'), findsNWidgets(2));
      for (final ejemplo in ['840.000', '#108-A', '+12%', 'vs ayer']) {
        expect(find.textContaining(ejemplo), findsNothing, reason: ejemplo);
      }
    });

    testWidgets('sin órdenes lo dice y las cifras quedan en cero',
        (tester) async {
      await _pumpHome(tester);

      expect(find.text('Aún no tienes órdenes.'), findsOneWidget);
      expect(find.text('\$ 0'), findsOneWidget);
    });

    testWidgets('si falla muestra el error y reintenta', (tester) async {
      final env = await _pumpHome(tester, prepare: (env) {
        env.ordenesComercio.totalesError =
            const AuthFailure('No hay conexión a internet.');
      });

      expect(find.text('No hay conexión a internet.'), findsOneWidget);

      env.ordenesComercio.totalesError = null;
      await _tocar(tester, 'Reintentar');

      expect(find.text('VENTAS HOY'), findsOneWidget);
    });

    testWidgets('la pestaña Orden abre las órdenes y al volver se releen las '
        'cifras', (tester) async {
      final env = await _pumpHome(tester);
      expect(env.ordenesComercio.consultasTotales, 1);

      await _tocar(tester, 'Orden');
      expect(find.text('ORDENES'), findsOneWidget);
      expect(find.text('Pantalla aún no disponible'), findsNothing);

      env.ordenesComercio.lista.add(ordenComercio());
      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await tester.pumpAndSettle();

      expect(env.ordenesComercio.consultasTotales, 2);
      expect(find.text('#1001'), findsOneWidget);
    });

    testWidgets('"Ver todas" abre la lista y una orden reciente su detalle',
        (tester) async {
      RouteSettings? abierta;
      await _pumpHome(
        tester,
        prepare: (env) => env.ordenesComercio.lista.add(ordenComercio()),
        alNavegar: (r) => abierta = r,
      );

      await _tocar(tester, 'Ver todas');
      expect(abierta?.name, AppRoutes.ordenesComercio);
      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await tester.pumpAndSettle();

      await _tocar(tester, '#1001');
      expect(abierta?.name, AppRoutes.ordenComercioDetalle);
      expect((abierta?.arguments as OrdenComercio).id, 'o1');
    });

    testWidgets('en 320 px no hay desbordes', (tester) async {
      await _pumpHome(tester, ancho: 320, prepare: (env) {
        env.ordenesComercio.lista.add(ordenComercio(
            estado: EstadoOrden.listaParaRecoger, total: 99999999));
      });

      expect(tester.takeException(), isNull);
    });
  });

  group('Lista de órdenes', () {
    testWidgets('sin órdenes lo dice', (tester) async {
      await _pumpLista(tester);

      expect(find.text('Aún no tienes órdenes.'), findsOneWidget);
    });

    testWidgets('muestra cada orden y abre su detalle', (tester) async {
      RouteSettings? abierta;
      await _pumpLista(
        tester,
        prepare: (env) => env.ordenesComercio.lista.addAll([
          ordenComercio(id: 'a', numero: 1002, cliente: 'María'),
          ordenComercio(id: 'b', numero: 1001),
        ]),
        alNavegar: (r) => abierta = r,
      );

      expect(find.text('María'), findsOneWidget);
      await _tocar(tester, '#1002');

      expect(abierta?.name, AppRoutes.ordenComercioDetalle);
      expect((abierta?.arguments as OrdenComercio).id, 'a');
    });

    testWidgets('si falla muestra el motivo y deja reintentar', (tester) async {
      final env = await _pumpLista(tester, prepare: (env) {
        env.ordenesComercio.listaError =
            const AuthFailure('No hay conexión a internet.');
      });

      expect(find.text('No hay conexión a internet.'), findsOneWidget);

      env.ordenesComercio.listaError = null;
      env.ordenesComercio.lista.add(ordenComercio());
      await tester.tap(find.byTooltip('Actualizar'));
      await tester.pumpAndSettle();

      expect(find.text('#1001'), findsOneWidget);
    });

    testWidgets('en 320 px no hay desbordes', (tester) async {
      await _pumpLista(tester, ancho: 320, prepare: (env) {
        env.ordenesComercio.lista.add(ordenComercio(
            estado: EstadoOrden.enPreparacion,
            cliente: 'Supermercado Central de la Avenida Sexta'));
      });

      expect(tester.takeException(), isNull);
    });
  });

  group('Detalle de la orden', () {
    testWidgets('muestra los productos, el total y quién compra',
        (tester) async {
      await _pumpDetalle(tester, ordenComercio());

      expect(find.text('Orden #1001'), findsOneWidget);
      expect(find.text('Carlos Rodríguez'), findsOneWidget);
      expect(find.text('2 × Arroz blanco'), findsOneWidget);
      expect(find.text('Diana · \$ 3.000 c/u'), findsOneWidget);
      expect(find.text('1 × Leche entera'), findsOneWidget);
      expect(find.text('\$ 10.000'), findsOneWidget);
    });

    testWidgets('escenario 1: acepta, prepara, deja lista y confirma la '
        'recogida', (tester) async {
      final env = await _pumpDetalle(tester, ordenComercio());

      await _tocar(tester, 'Aceptar orden');
      expect(find.text('Rechazar orden'), findsNothing);
      await _tocar(tester, 'Marcar en preparación');
      await _tocar(tester, 'Marcar lista para recoger');
      await _tocar(tester, 'Confirmar recogida');

      expect(env.ordenesComercio.cambios.map((c) => c.estado), [
        EstadoOrden.aceptada,
        EstadoOrden.enPreparacion,
        EstadoOrden.listaParaRecoger,
        EstadoOrden.recogida,
      ]);
      expect(find.text('Esta orden ya terminó.'), findsOneWidget);
    });

    testWidgets('escenario 2: rechazar pide confirmación', (tester) async {
      final env = await _pumpDetalle(tester, ordenComercio());

      await _tocar(tester, 'Rechazar orden');
      expect(find.text('¿Rechazar la orden #1001?'), findsOneWidget);
      await _tocar(tester, 'Cancelar');
      expect(env.ordenesComercio.cambios, isEmpty);

      await _tocar(tester, 'Rechazar orden');
      await _tocar(tester, 'Rechazar');

      expect(env.ordenesComercio.cambios.single.estado, EstadoOrden.rechazada);
      expect(find.text('Rechazada'), findsOneWidget);
      expect(find.text('Esta orden ya terminó.'), findsOneWidget);
    });

    testWidgets('escenario 3: solo ofrece el siguiente estado', (tester) async {
      await _pumpDetalle(tester, ordenComercio());

      expect(find.text('Aceptar orden'), findsOneWidget);
      expect(find.text('Marcar lista para recoger'), findsNothing);
      expect(find.text('Confirmar recogida'), findsNothing);
    });

    testWidgets('una entrega lista queda en manos del repartidor',
        (tester) async {
      await _pumpDetalle(
        tester,
        ordenComercio(
            estado: EstadoOrden.listaParaRecoger,
            tipoEntrega: TipoEntrega.entrega),
      );

      expect(find.textContaining('El repartidor se encarga'), findsOneWidget);
      expect(find.text('Confirmar recogida'), findsNothing);
      expect(find.text('Rechazar orden'), findsNothing);
    });

    testWidgets('si la base rechaza el cambio, lo explica y no avanza',
        (tester) async {
      await _pumpDetalle(tester, ordenComercio(), prepare: (env) {
        env.ordenesComercio.cambiarError =
            const AuthFailure('Esa orden no es de tu comercio.');
      });

      await _tocar(tester, 'Aceptar orden');

      expect(find.text('Esa orden no es de tu comercio.'), findsOneWidget);
      expect(find.text('Aceptar orden'), findsOneWidget);
    });

    testWidgets('en 320 px no hay desbordes', (tester) async {
      await _pumpDetalle(tester, ordenComercio(), ancho: 320);

      expect(tester.takeException(), isNull);
    });
  });
}
