import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartcart/core/domain/user_role.dart';
import 'package:smartcart/core/pagination/paged_result.dart';
import 'package:smartcart/core/pagination/paginated_bloc.dart';
import 'package:smartcart/features/auth/domain/failures/auth_failure.dart';
import 'package:smartcart/features/moderacion/domain/entities/reporte_moderacion.dart';
import 'package:smartcart/features/moderacion/domain/moderacion_reglas.dart';
import 'package:smartcart/features/moderacion/presentation/bloc/moderar_reporte_bloc.dart';
import 'package:smartcart/features/moderacion/presentation/pages/moderacion_page.dart';

import '../support/fakes_moderacion.dart';
import '../support/pump_helpers.dart';

/// HU-27: moderación de reportes de precios.
void main() {
  group('ModeracionReglas', () {
    test('rechazar un reporte resta lo mismo que un reporte falso', () {
      expect(ModeracionReglas.reputacionTrasRechazo(50), 45);
    });

    test('una sanción resta 10 de reputación', () {
      expect(ModeracionReglas.reputacionTrasSancion(50), 40);
    });

    test('la reputación nunca baja de 0', () {
      expect(ModeracionReglas.reputacionTrasRechazo(3), 0);
      expect(ModeracionReglas.reputacionTrasSancion(4), 0);
    });
  });

  group('TipoReporteModeracion', () {
    test('se lee de la base y uno desconocido cuenta como cliente', () {
      expect(TipoReporteModeracion.fromDbName('colaborador'),
          TipoReporteModeracion.colaborador);
      expect(TipoReporteModeracion.fromDbName('cliente'),
          TipoReporteModeracion.cliente);
      expect(TipoReporteModeracion.fromDbName('raro'),
          TipoReporteModeracion.cliente);
    });
  });

  group('casos de uso', () {
    late ModeracionEnv env;

    setUp(() {
      env = ModeracionEnv()..iniciarSesionCon({UserRole.administrador});
      env.moderacion.bandejaLista
          .addAll([reporteDeColaborador(1), reporteDeCliente(2)]);
    });

    test('la bandeja trae los reportes por páginas', () async {
      for (var i = 3; i <= 5; i++) {
        env.moderacion.bandejaLista.add(reporteDeColaborador(i));
      }

      final primera = await env.getBandeja(const PageRequest(pageSize: 2));
      final ultima =
          await env.getBandeja(const PageRequest(pageSize: 2, page: 2));

      expect(primera.items.map((r) => r.id), ['rc1', 'ri2']);
      expect(primera.hasMore, isTrue);
      expect(ultima.items.map((r) => r.id), ['rc5']);
      expect(ultima.hasMore, isFalse);
    });

    test('validar un reporte de colaborador lo manda a la base', () async {
      await env.moderarReporte.validar(reporteDeColaborador(1));

      expect(env.moderacion.acciones, ['validar rc1']);
    });

    test('rechazar un reporte pide el motivo y lo envía sin espacios sobrantes',
        () async {
      await env.moderarReporte
          .rechazar(reporteDeColaborador(1), motivo: '  La foto es falsa.  ');

      expect(env.moderacion.acciones, ['rechazar rc1: La foto es falsa.']);
    });

    test('rechazar sin motivo o con un motivo corto no llega a la base',
        () async {
      await expectLater(
        env.moderarReporte.rechazar(reporteDeColaborador(1), motivo: ''),
        throwsA(isA<AuthFailure>()),
      );
      await expectLater(
        env.moderarReporte.rechazar(reporteDeColaborador(1), motivo: 'corto'),
        throwsA(isA<AuthFailure>()),
      );

      expect(env.moderacion.acciones, isEmpty);
    });

    test('sancionar exige el motivo y lo envía', () async {
      await expectLater(
        env.moderarReporte.sancionar(reporteDeColaborador(1), motivo: ''),
        throwsA(isA<AuthFailure>()),
      );

      await env.moderarReporte
          .sancionar(reporteDeColaborador(1), motivo: 'Reportes falsos seguidos.');

      expect(env.moderacion.acciones,
          ['sancionar rc1: Reportes falsos seguidos.']);
    });

    test('un reporte de cliente se marca como revisado', () async {
      await env.moderarReporte.marcarRevisado(reporteDeCliente(2));

      expect(env.moderacion.acciones, ['revisar ri2']);
      expect(env.moderacion.bandejaLista.map((r) => r.id), ['rc1']);
    });

    test('un reporte de cliente no se valida, rechaza ni sanciona', () async {
      final cliente = reporteDeCliente(2);

      await expectLater(
          env.moderarReporte.validar(cliente), throwsA(isA<AuthFailure>()));
      await expectLater(
          env.moderarReporte.rechazar(cliente, motivo: 'Motivo válido aquí.'),
          throwsA(isA<AuthFailure>()));
      await expectLater(
          env.moderarReporte.sancionar(cliente, motivo: 'Motivo válido aquí.'),
          throwsA(isA<AuthFailure>()));
      expect(env.moderacion.acciones, isEmpty);
    });

    test('un reporte de colaborador no se marca como revisado', () async {
      await expectLater(env.moderarReporte.marcarRevisado(reporteDeColaborador(1)),
          throwsA(isA<AuthFailure>()));
    });

    test('quien no es administrador no ve la bandeja ni decide', () async {
      env.iniciarSesionCon({UserRole.cliente});

      await expectLater(
          env.getBandeja(const PageRequest()), throwsA(isA<AuthFailure>()));
      await expectLater(env.moderarReporte.validar(reporteDeColaborador(1)),
          throwsA(isA<AuthFailure>()));
      await expectLater(env.moderarReporte.marcarRevisado(reporteDeCliente(2)),
          throwsA(isA<AuthFailure>()));
      expect(env.moderacion.acciones, isEmpty);
    });

    test('sin sesión tampoco', () async {
      env.auth.current = null;

      await expectLater(
          env.getBandeja(const PageRequest()), throwsA(isA<AuthFailure>()));
    });
  });

  group('ModerarReporteBloc', () {
    late ModeracionEnv env;

    setUp(() {
      env = ModeracionEnv()..iniciarSesionCon({UserRole.administrador});
      env.moderacion.bandejaLista.add(reporteDeColaborador(1));
    });

    test('rechazar emite loading y luego success', () async {
      final bloc = env.moderarReporteBloc();
      addTearDown(bloc.close);

      final esperado = expectLater(
        bloc.stream,
        emitsInOrder([
          isA<ModerarReporteState>()
              .having((s) => s.status, 'status', ModerarReporteStatus.loading)
              .having((s) => s.idEnProceso, 'id', 'rc1'),
          isA<ModerarReporteState>()
              .having((s) => s.status, 'status', ModerarReporteStatus.success)
              .having((s) => s.exitos, 'exitos', 1),
        ]),
      );
      bloc.add(ReporteRechazado(reporteDeColaborador(1), 'La foto es falsa.'));
      await esperado;

      expect(env.moderacion.acciones, ['rechazar rc1: La foto es falsa.']);
    });

    test('un error de la base se muestra con su mensaje', () async {
      env.moderacion.accionError =
          const AuthFailure('Este reporte ya no está pendiente de revisión.');
      final bloc = env.moderarReporteBloc();
      addTearDown(bloc.close);

      bloc.add(ReporteValidado(reporteDeColaborador(1)));
      final estado = await bloc.stream
          .firstWhere((s) => s.status == ModerarReporteStatus.failure);

      expect(estado.mensaje, 'Este reporte ya no está pendiente de revisión.');
    });

    test('un error inesperado muestra el mensaje genérico', () async {
      env.moderacion.accionError = StateError('falla');
      final bloc = env.moderarReporteBloc();
      addTearDown(bloc.close);

      bloc.add(ReporteValidado(reporteDeColaborador(1)));
      final estado = await bloc.stream
          .firstWhere((s) => s.status == ModerarReporteStatus.failure);

      expect(estado.mensaje, 'Ocurrió un error inesperado. Inténtalo de nuevo.');
    });

    test('dos toques seguidos deciden una sola vez', () async {
      final bloc = env.moderarReporteBloc();
      addTearDown(bloc.close);

      bloc
        ..add(ReporteValidado(reporteDeColaborador(1)))
        ..add(ReporteValidado(reporteDeColaborador(1)));
      await bloc.stream
          .firstWhere((s) => s.status == ModerarReporteStatus.success);
      await Future<void>.delayed(Duration.zero);

      expect(env.moderacion.acciones, ['validar rc1']);
    });
  });

  group('ModeracionPage', () {
    Future<ModeracionEnv> pump(
      WidgetTester tester, {
      void Function(ModeracionEnv env)? prepare,
      int pageSize = 20,
    }) async {
      setScreenSize(tester, 420, 1000);
      final env = ModeracionEnv()..iniciarSesionCon({UserRole.administrador});
      prepare?.call(env);
      await tester.pumpWidget(MaterialApp(
        home: MultiBlocProvider(
          providers: [
            BlocProvider<PaginatedBloc<ReporteModeracion>>(
              create: (_) => PaginatedBloc<ReporteModeracion>(
                fetchPage: env.getBandeja.call,
                pageSize: pageSize,
                errorMessageFor: mensajeDeFallo,
              )..add(PaginatedStarted()),
            ),
            BlocProvider<ModerarReporteBloc>(
                create: (_) => env.moderarReporteBloc()),
          ],
          child: const ModeracionPage(),
        ),
      ));
      await tester.pumpAndSettle();
      return env;
    }

    testWidgets('muestra los reportes de colaboradores y de clientes',
        (tester) async {
      await pump(tester, prepare: (env) {
        env.moderacion.bandejaLista
            .addAll([reporteDeColaborador(1), reporteDeCliente(2)]);
      });

      expect(find.text('Moderación de reportes'), findsOneWidget);
      expect(find.text('Producto 1'), findsOneWidget);
      expect(find.text('Colaborador'), findsOneWidget);
      expect(find.text('Producto 2'), findsOneWidget);
      expect(find.text('Cliente'), findsOneWidget);
    });

    testWidgets('sin reportes muestra "No hay información disponible"',
        (tester) async {
      await pump(tester);

      expect(find.text('No hay información disponible'), findsOneWidget);
    });

    testWidgets('el reporte de colaborador tiene validar, rechazar y sancionar',
        (tester) async {
      await pump(tester, prepare: (env) {
        env.moderacion.bandejaLista.add(reporteDeColaborador(1));
      });

      expect(find.text('Validar'), findsOneWidget);
      expect(find.text('Rechazar'), findsOneWidget);
      expect(find.text('Sancionar'), findsOneWidget);
      expect(find.text('Marcar como revisado'), findsNothing);
    });

    testWidgets('el reporte de cliente solo se marca como revisado',
        (tester) async {
      await pump(tester, prepare: (env) {
        env.moderacion.bandejaLista.add(reporteDeCliente(2));
      });

      expect(find.text('Marcar como revisado'), findsOneWidget);
      expect(find.text('Validar'), findsNothing);
      expect(find.text('Rechazar'), findsNothing);
      expect(find.text('Sancionar'), findsNothing);
    });

    testWidgets('validar saca el reporte de la bandeja', (tester) async {
      final env = await pump(tester, prepare: (env) {
        env.moderacion.bandejaLista.add(reporteDeColaborador(1));
      });

      await tester.tap(find.text('Validar'));
      await tester.pumpAndSettle();

      expect(env.moderacion.acciones, ['validar rc1']);
      expect(find.text('Validaste el reporte. El precio quedó publicado.'),
          findsOneWidget);
      expect(find.text('Producto 1'), findsNothing);
      expect(find.text('No hay información disponible'), findsOneWidget);
    });

    testWidgets('rechazar sin motivo pide el motivo y no envía nada',
        (tester) async {
      final env = await pump(tester, prepare: (env) {
        env.moderacion.bandejaLista.add(reporteDeColaborador(1));
      });

      await tester.tap(find.text('Rechazar'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, 'Rechazar').last);
      await tester.pumpAndSettle();

      expect(find.text('Escribe el motivo del rechazo.'), findsOneWidget);
      expect(env.moderacion.acciones, isEmpty);
    });

    testWidgets('rechazar con motivo lo envía y avisa que resta reputación',
        (tester) async {
      final env = await pump(tester, prepare: (env) {
        env.moderacion.bandejaLista.add(reporteDeColaborador(1));
      });

      await tester.tap(find.text('Rechazar'));
      await tester.pumpAndSettle();
      await tester.enterText(
          find.byKey(const Key('motivo-moderacion')), 'La foto es falsa.');
      await tester.tap(find.widgetWithText(TextButton, 'Rechazar').last);
      await tester.pumpAndSettle();

      expect(env.moderacion.acciones, ['rechazar rc1: La foto es falsa.']);
      expect(
          find.text(
              'Rechazaste el reporte y se restó la reputación del colaborador.'),
          findsOneWidget);
      expect(find.text('Producto 1'), findsNothing);
    });

    testWidgets('sancionar con motivo lo envía', (tester) async {
      final env = await pump(tester, prepare: (env) {
        env.moderacion.bandejaLista.add(reporteDeColaborador(1));
      });

      await tester.tap(find.text('Sancionar'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('motivo-moderacion')),
          'Reportes falsos seguidos.');
      await tester.tap(find.widgetWithText(TextButton, 'Sancionar').last);
      await tester.pumpAndSettle();

      expect(env.moderacion.acciones,
          ['sancionar rc1: Reportes falsos seguidos.']);
      expect(find.text('Sancionaste al colaborador y rechazaste su reporte.'),
          findsOneWidget);
    });

    testWidgets('cancelar el motivo no decide nada', (tester) async {
      final env = await pump(tester, prepare: (env) {
        env.moderacion.bandejaLista.add(reporteDeColaborador(1));
      });

      await tester.tap(find.text('Rechazar'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();

      expect(env.moderacion.acciones, isEmpty);
      expect(find.text('Producto 1'), findsOneWidget);
    });

    testWidgets('marcar como revisado saca el reporte del cliente',
        (tester) async {
      final env = await pump(tester, prepare: (env) {
        env.moderacion.bandejaLista.add(reporteDeCliente(2));
      });

      await tester.tap(find.text('Marcar como revisado'));
      await tester.pumpAndSettle();

      expect(env.moderacion.acciones, ['revisar ri2']);
      expect(find.text('Marcaste el reporte como revisado.'), findsOneWidget);
      expect(find.text('Producto 2'), findsNothing);
    });

    testWidgets('si la base rechaza la decisión muestra el motivo',
        (tester) async {
      await pump(tester, prepare: (env) {
        env.moderacion.bandejaLista.add(reporteDeColaborador(1));
        env.moderacion.accionError =
            const AuthFailure('Este reporte ya no está pendiente de revisión.');
      });

      await tester.tap(find.text('Validar'));
      await tester.pumpAndSettle();

      expect(find.text('Este reporte ya no está pendiente de revisión.'),
          findsOneWidget);
    });

    testWidgets('si falla la carga de la bandeja muestra el error',
        (tester) async {
      await pump(
        tester,
        prepare: (env) => env.moderacion.bandejaError =
            const AuthFailure('No pudimos conectarnos.'),
      );

      expect(find.text('No pudimos conectarnos.'), findsOneWidget);
    });

    testWidgets('la bandeja se carga por páginas al desplazarse',
        (tester) async {
      await pump(tester, pageSize: 4, prepare: (env) {
        for (var i = 1; i <= 12; i++) {
          env.moderacion.bandejaLista.add(reporteDeCliente(i));
        }
      });
      expect(find.text('Producto 12'), findsNothing);

      await tester.dragUntilVisible(
        find.text('Producto 12'),
        find.byType(Scrollable).last,
        const Offset(0, -300),
      );
      await tester.pumpAndSettle();

      expect(find.text('Producto 12'), findsOneWidget);
    });
  });
}
