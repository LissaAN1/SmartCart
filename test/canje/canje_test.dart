import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartcart/core/domain/user_role.dart';
import 'package:smartcart/core/pagination/paged_result.dart';
import 'package:smartcart/core/pagination/paginated_bloc.dart';
import 'package:smartcart/features/auth/domain/failures/auth_failure.dart';
import 'package:smartcart/features/canje/domain/canje_reglas.dart';
import 'package:smartcart/features/canje/domain/entities/canje.dart';
import 'package:smartcart/features/canje/domain/entities/incentivo.dart';
import 'package:smartcart/features/canje/presentation/bloc/canjear_bloc.dart';
import 'package:smartcart/features/canje/presentation/pages/incentivos_page.dart';
import 'package:smartcart/features/canje/presentation/pages/mis_canjes_page.dart';
import 'package:smartcart/features/puntos/domain/entities/resumen_puntos.dart';
import 'package:smartcart/features/puntos/domain/nivel_colaborador.dart';
import 'package:smartcart/features/puntos/presentation/bloc/resumen_puntos_bloc.dart';

import '../support/fakes_canje.dart';
import '../support/pump_helpers.dart';

ResumenPuntos _resumen(int saldo) => ResumenPuntos(
      saldo: saldo,
      acumulados: saldo,
      nivel: NivelColaborador.frecuente,
      reputacion: 5,
    );

/// HU-26: canje de puntos por incentivos.
void main() {
  group('CanjeReglas', () {
    test('alcanza cuando el saldo es igual o mayor al costo', () {
      expect(CanjeReglas.alcanza(saldo: 100, costo: 100), isTrue);
      expect(CanjeReglas.alcanza(saldo: 150, costo: 100), isTrue);
      expect(CanjeReglas.alcanza(saldo: 99, costo: 100), isFalse);
    });

    test('calcula cuántos puntos faltan', () {
      expect(CanjeReglas.puntosQueFaltan(saldo: 60, costo: 100), 40);
      expect(CanjeReglas.puntosQueFaltan(saldo: 100, costo: 100), 0);
      expect(CanjeReglas.puntosQueFaltan(saldo: 500, costo: 100), 0);
    });

    test('el mensaje dice cuántos puntos faltan', () {
      expect(CanjeReglas.mensajeFaltan(40),
          'Te faltan 40 puntos para canjear este incentivo.');
    });
  });

  group('casos de uso', () {
    late CanjeEnv env;

    setUp(() {
      env = CanjeEnv()..iniciarSesionComoColaborador();
      env.puntos.resumenActual = _resumen(250);
      env.canje.incentivosLista
          .addAll([incentivo(1), incentivo(2, costo: 300)]);
    });

    test('canjear con saldo suficiente descuenta los puntos y queda en el '
        'historial', () async {
      final resultado = await env.canjearIncentivo(incentivo(1));

      expect(resultado.saldoNuevo, 150);
      expect((await env.puntos.resumen()).saldo, 150);
      final historial = await env.getMisCanjes(const PageRequest());
      expect(historial.items, hasLength(1));
      expect(historial.items.first.puntos, 100);
    });

    test('canjear con el saldo exacto lo deja en cero', () async {
      env.puntos.resumenActual = _resumen(100);

      final resultado = await env.canjearIncentivo(incentivo(1));

      expect(resultado.saldoNuevo, 0);
    });

    test('con saldo insuficiente se rechaza e indica cuántos puntos faltan',
        () async {
      await expectLater(
        env.canjearIncentivo(incentivo(2, costo: 300)),
        throwsA(isA<AuthFailure>().having((e) => e.message, 'mensaje',
            'Te faltan 50 puntos para canjear este incentivo.')),
      );

      expect(env.canje.llamadasCanjear, 0);
      expect((await env.puntos.resumen()).saldo, 250);
    });

    test('los incentivos se cargan por páginas', () async {
      for (var i = 3; i <= 5; i++) {
        env.canje.incentivosLista.add(incentivo(i));
      }

      final primera = await env.getIncentivos(const PageRequest(pageSize: 2));
      final ultima =
          await env.getIncentivos(const PageRequest(pageSize: 2, page: 2));

      expect(primera.items.map((i) => i.id), ['i1', 'i2']);
      expect(primera.hasMore, isTrue);
      expect(ultima.items.map((i) => i.id), ['i5']);
      expect(ultima.hasMore, isFalse);
    });

    test('el historial de canjes se carga por páginas', () async {
      for (var i = 1; i <= 3; i++) {
        env.canje.canjesLista.add(canje(i));
      }

      final primera = await env.getMisCanjes(const PageRequest(pageSize: 2));

      expect(primera.items.map((c) => c.id), ['c1', 'c2']);
      expect(primera.hasMore, isTrue);
    });

    test('quien no es colaborador no puede ver ni canjear', () async {
      env.iniciarSesionCon({UserRole.cliente});

      await expectLater(
          env.getIncentivos(const PageRequest()), throwsA(isA<AuthFailure>()));
      await expectLater(
          env.canjearIncentivo(incentivo(1)), throwsA(isA<AuthFailure>()));
      await expectLater(
          env.getMisCanjes(const PageRequest()), throwsA(isA<AuthFailure>()));
    });

    test('sin sesión tampoco', () async {
      env.auth.current = null;

      await expectLater(
          env.canjearIncentivo(incentivo(1)), throwsA(isA<AuthFailure>()));
    });
  });

  group('CanjearBloc', () {
    late CanjeEnv env;

    setUp(() {
      env = CanjeEnv()..iniciarSesionComoColaborador();
      env.puntos.resumenActual = _resumen(250);
      env.canje.incentivosLista.add(incentivo(1));
    });

    test('un canje exitoso emite loading y luego success con el saldo nuevo',
        () async {
      final bloc = env.canjearBloc();
      addTearDown(bloc.close);

      final esperado = expectLater(
        bloc.stream,
        emitsInOrder([
          isA<CanjearState>()
              .having((s) => s.status, 'status', CanjearStatus.loading)
              .having((s) => s.idEnProceso, 'id', 'i1'),
          isA<CanjearState>()
              .having((s) => s.status, 'status', CanjearStatus.success)
              .having((s) => s.exitos, 'exitos', 1)
              .having((s) => s.mensaje, 'mensaje',
                  'Canjeaste Incentivo 1. Te quedan 150 puntos.'),
        ]),
      );
      bloc.add(IncentivoCanjeado(incentivo(1)));
      await esperado;
    });

    test('con saldo insuficiente emite failure con los puntos que faltan',
        () async {
      final bloc = env.canjearBloc();
      addTearDown(bloc.close);

      final esperado = expectLater(
        bloc.stream,
        emitsInOrder([
          isA<CanjearState>()
              .having((s) => s.status, 'status', CanjearStatus.loading),
          isA<CanjearState>()
              .having((s) => s.status, 'status', CanjearStatus.failure)
              .having((s) => s.exitos, 'exitos', 0)
              .having((s) => s.mensaje, 'mensaje',
                  'Te faltan 50 puntos para canjear este incentivo.'),
        ]),
      );
      bloc.add(IncentivoCanjeado(incentivo(2, costo: 300)));
      await esperado;
    });

    test('un error de la base se muestra con su mensaje', () async {
      env.canje.canjearError =
          const AuthFailure('Este incentivo ya no está disponible.');
      final bloc = env.canjearBloc();
      addTearDown(bloc.close);

      final esperado = expectLater(
        bloc.stream,
        emitsInOrder([
          isA<CanjearState>()
              .having((s) => s.status, 'status', CanjearStatus.loading),
          isA<CanjearState>()
              .having((s) => s.status, 'status', CanjearStatus.failure)
              .having((s) => s.mensaje, 'mensaje',
                  'Este incentivo ya no está disponible.'),
        ]),
      );
      bloc.add(IncentivoCanjeado(incentivo(1)));
      await esperado;
    });

    test('un error inesperado muestra el mensaje genérico', () async {
      env.canje.canjearError = StateError('falla');
      final bloc = env.canjearBloc();
      addTearDown(bloc.close);

      bloc.add(IncentivoCanjeado(incentivo(1)));
      final estado = await bloc.stream
          .firstWhere((s) => s.status == CanjearStatus.failure);

      expect(estado.mensaje, 'Ocurrió un error inesperado. Inténtalo de nuevo.');
    });

    test('dos toques seguidos canjean una sola vez', () async {
      final bloc = env.canjearBloc();
      addTearDown(bloc.close);

      bloc
        ..add(IncentivoCanjeado(incentivo(1)))
        ..add(IncentivoCanjeado(incentivo(1)));
      await bloc.stream.firstWhere((s) => s.status == CanjearStatus.success);
      await Future<void>.delayed(Duration.zero);

      expect(env.canje.llamadasCanjear, 1);
    });
  });

  group('IncentivosPage', () {
    Future<CanjeEnv> pump(
      WidgetTester tester, {
      int saldo = 250,
      void Function(CanjeEnv env)? prepare,
    }) async {
      setScreenSize(tester, 420, 1000);
      final env = CanjeEnv()..iniciarSesionComoColaborador();
      env.puntos.resumenActual = _resumen(saldo);
      env.canje.incentivosLista
          .addAll([incentivo(1), incentivo(2, costo: 300)]);
      prepare?.call(env);
      await tester.pumpWidget(MaterialApp(
        home: MultiBlocProvider(
          providers: [
            BlocProvider<ResumenPuntosBloc>(
              create: (_) =>
                  env.resumenPuntosBloc()..add(ResumenPuntosStarted()),
            ),
            BlocProvider<PaginatedBloc<Incentivo>>(
              create: (_) => PaginatedBloc<Incentivo>(
                fetchPage: env.getIncentivos.call,
                errorMessageFor: mensajeDeFallo,
              )..add(PaginatedStarted()),
            ),
            BlocProvider<CanjearBloc>(create: (_) => env.canjearBloc()),
          ],
          child: const IncentivosPage(),
        ),
      ));
      await tester.pumpAndSettle();
      return env;
    }

    testWidgets('muestra el saldo y cada incentivo con su costo',
        (tester) async {
      await pump(tester);

      expect(find.text('Canjear puntos'), findsOneWidget);
      expect(find.text('250 pts'), findsOneWidget);
      expect(find.text('Incentivo 1'), findsOneWidget);
      expect(find.text('100 pts'), findsOneWidget);
      expect(find.text('Incentivo 2'), findsOneWidget);
      expect(find.text('300 pts'), findsOneWidget);
    });

    testWidgets('el incentivo que no alcanza dice cuántos puntos faltan',
        (tester) async {
      await pump(tester);

      expect(find.text('Canjear'), findsOneWidget);
      expect(find.text('Te faltan 50 pts'), findsOneWidget);
    });

    testWidgets('canjear pide confirmación y descuenta los puntos',
        (tester) async {
      final env = await pump(tester);

      await tester.tap(find.text('Canjear'));
      await tester.pumpAndSettle();
      expect(find.text('Canjear incentivo'), findsOneWidget);

      await tester.tap(find.widgetWithText(FilledButton, 'Canjear').last);
      await tester.pumpAndSettle();

      expect(env.canje.llamadasCanjear, 1);
      expect(find.text('Canjeaste Incentivo 1. Te quedan 150 puntos.'),
          findsOneWidget);
      expect(find.text('150 pts'), findsOneWidget);
    });

    testWidgets('cancelar la confirmación no canjea nada', (tester) async {
      final env = await pump(tester);

      await tester.tap(find.text('Canjear'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();

      expect(env.canje.llamadasCanjear, 0);
      expect(find.text('250 pts'), findsOneWidget);
    });

    testWidgets('si la base rechaza el canje muestra el motivo',
        (tester) async {
      final env = await pump(tester);
      env.canje.canjearError =
          const AuthFailure('Este incentivo ya no está disponible.');

      await tester.tap(find.text('Canjear'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Canjear').last);
      await tester.pumpAndSettle();

      expect(find.text('Este incentivo ya no está disponible.'),
          findsOneWidget);
      expect(find.text('250 pts'), findsOneWidget);
    });

    testWidgets('sin saldo ningún incentivo se puede canjear', (tester) async {
      await pump(tester, saldo: 0);

      expect(find.text('Canjear'), findsNothing);
      expect(find.text('Te faltan 100 pts'), findsOneWidget);
      expect(find.text('Te faltan 300 pts'), findsOneWidget);
    });

    testWidgets('sin incentivos lo dice', (tester) async {
      await pump(tester, prepare: (env) => env.canje.incentivosLista.clear());

      expect(find.text('Por ahora no hay incentivos disponibles.'),
          findsOneWidget);
    });

    testWidgets('si falla la carga muestra el error', (tester) async {
      await pump(
        tester,
        prepare: (env) => env.canje.incentivosError =
            const AuthFailure('No pudimos conectarnos.'),
      );

      expect(find.text('No pudimos conectarnos.'), findsOneWidget);
    });
  });

  group('MisCanjesPage', () {
    Future<CanjeEnv> pump(
      WidgetTester tester, {
      void Function(CanjeEnv env)? prepare,
      int pageSize = 20,
    }) async {
      setScreenSize(tester, 420, 1000);
      final env = CanjeEnv()..iniciarSesionComoColaborador();
      prepare?.call(env);
      await tester.pumpWidget(MaterialApp(
        home: BlocProvider<PaginatedBloc<Canje>>(
          create: (_) => PaginatedBloc<Canje>(
            fetchPage: env.getMisCanjes.call,
            pageSize: pageSize,
            errorMessageFor: mensajeDeFallo,
          )..add(PaginatedStarted()),
          child: const MisCanjesPage(),
        ),
      ));
      await tester.pumpAndSettle();
      return env;
    }

    testWidgets('muestra cada canje con los puntos que costó', (tester) async {
      await pump(tester, prepare: (env) {
        env.canje.canjesLista.addAll([canje(1), canje(2, puntos: 200)]);
      });

      expect(find.text('Mis canjes'), findsOneWidget);
      expect(find.text('Incentivo 1'), findsOneWidget);
      expect(find.text('-100 pts'), findsOneWidget);
      expect(find.text('-200 pts'), findsOneWidget);
    });

    testWidgets('sin canjes lo dice', (tester) async {
      await pump(tester);

      expect(find.text('Aún no has canjeado incentivos.'), findsOneWidget);
    });

    testWidgets('el historial se carga por páginas al desplazarse',
        (tester) async {
      await pump(tester, pageSize: 6, prepare: (env) {
        for (var i = 1; i <= 40; i++) {
          env.canje.canjesLista.add(canje(i));
        }
      });
      expect(find.text('Incentivo 40'), findsNothing);

      await tester.dragUntilVisible(
        find.text('Incentivo 40'),
        find.byType(Scrollable).last,
        const Offset(0, -300),
      );
      await tester.pumpAndSettle();

      expect(find.text('Incentivo 40'), findsOneWidget);
    });
  });
}
