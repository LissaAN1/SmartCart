import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartcart/core/domain/user_role.dart';
import 'package:smartcart/core/pagination/paged_result.dart';
import 'package:smartcart/core/pagination/paginated_bloc.dart';
import 'package:smartcart/features/auth/domain/failures/auth_failure.dart';
import 'package:smartcart/features/referidos/domain/entities/referido.dart';
import 'package:smartcart/features/referidos/domain/referido_validators.dart';
import 'package:smartcart/features/referidos/presentation/bloc/referir_bloc.dart';
import 'package:smartcart/features/referidos/presentation/pages/referir_page.dart';

import '../support/fakes_referidos.dart';
import '../support/pump_helpers.dart';

void main() {
  group('ReferidoValidators', () {
    test('el código tiene el formato SC y 6 letras o números', () {
      expect(ReferidoValidators.codigo(''), isNotNull);
      expect(ReferidoValidators.codigo('1234'), isNotNull);
      expect(ReferidoValidators.codigo('SC12'), isNotNull);
      expect(ReferidoValidators.codigo('SC1234AB'), isNull);
      expect(ReferidoValidators.codigo(' sc1234ab '), isNull);
    });
  });

  group('casos de uso', () {
    late ReferidosEnv env;

    setUp(() {
      env = ReferidosEnv()..iniciarSesionComoColaborador();
    });

    test('el código se pide al repositorio', () async {
      expect(await env.getMiCodigo(), 'SC1234AB');
    });

    test('usar un código lo manda limpio y en mayúsculas', () async {
      await env.usarCodigo(' sc9999zz ');

      expect(env.referidos.codigosUsados, ['SC9999ZZ']);
    });

    test('un código con mal formato no llega al repositorio', () async {
      await expectLater(env.usarCodigo('abc'), throwsA(isA<AuthFailure>()));
      expect(env.referidos.codigosUsados, isEmpty);
    });

    test('los referidos se piden por páginas', () async {
      for (var i = 1; i <= 3; i++) {
        env.referidos.lista.add(referidoDePrueba(i));
      }

      final primera = await env.getReferidos(const PageRequest(pageSize: 2));

      expect(primera.items.map((r) => r.nombre), ['Amigo 1', 'Amigo 2']);
      expect(primera.hasMore, isTrue);
    });

    test('quien no es colaborador no puede invitar', () async {
      env.iniciarSesionCon({UserRole.cliente});

      await expectLater(env.getMiCodigo(), throwsA(isA<AuthFailure>()));
      await expectLater(
          env.usarCodigo('SC1234AB'), throwsA(isA<AuthFailure>()));
      await expectLater(
          env.getReferidos(const PageRequest()), throwsA(isA<AuthFailure>()));
    });
  });

  group('ReferirBloc', () {
    late ReferidosEnv env;

    setUp(() {
      env = ReferidosEnv()..iniciarSesionComoColaborador();
    });

    test('carga el código', () async {
      final bloc = env.referirBloc();

      bloc.add(CodigoConsultado());
      await bloc.stream.firstWhere((s) => s.status == ReferirStatus.ready);

      expect(bloc.state.codigo, 'SC1234AB');
      await bloc.close();
    });

    test('si falla la carga lo dice', () async {
      env.referidos.error = const AuthFailure('Sin conexión.');
      final bloc = env.referirBloc();

      bloc.add(CodigoConsultado());
      await bloc.stream.firstWhere((s) => s.status == ReferirStatus.failure);

      expect(bloc.state.mensaje, 'Sin conexión.');
      await bloc.close();
    });

    test('usar un código avisa los puntos y conserva el código', () async {
      final bloc = env.referirBloc();
      bloc.add(CodigoConsultado());
      await bloc.stream.firstWhere((s) => s.status == ReferirStatus.ready);

      bloc.add(CodigoUsado('SC9999ZZ'));
      await bloc.stream.firstWhere((s) => s.usos == 1);

      expect(bloc.state.codigo, 'SC1234AB');
      expect(
          bloc.state.mensaje, contains('${RecompensaReferido.amigo} puntos'));
      await bloc.close();
    });

    test('si el código es rechazado muestra el motivo', () async {
      final bloc = env.referirBloc();
      env.referidos.error = const AuthFailure('No encontramos ese código.');

      bloc.add(CodigoUsado('SC9999ZZ'));
      await bloc.stream.firstWhere((s) => s.mensaje != null);

      expect(bloc.state.mensaje, 'No encontramos ese código.');
      expect(bloc.state.usos, 0);
      await bloc.close();
    });
  });

  group('ReferirPage', () {
    Future<ReferidosEnv> pump(
      WidgetTester tester, {
      void Function(ReferidosEnv env)? prepare,
    }) async {
      setScreenSize(tester, 420, 1000);
      final env = ReferidosEnv()..iniciarSesionComoColaborador();
      prepare?.call(env);
      await tester.pumpWidget(MaterialApp(
        home: MultiBlocProvider(
          providers: [
            BlocProvider(
                create: (_) => env.referirBloc()..add(CodigoConsultado())),
            BlocProvider<PaginatedBloc<Referido>>(
              create: (_) => PaginatedBloc<Referido>(
                fetchPage: env.getReferidos.call,
                errorMessageFor: mensajeDeFallo,
              )..add(PaginatedStarted()),
            ),
          ],
          child: const ReferirPage(),
        ),
      ));
      await tester.pumpAndSettle();
      return env;
    }

    testWidgets('muestra el código y los amigos que lo usaron', (tester) async {
      await pump(tester, prepare: (env) {
        env.referidos.lista.addAll([referidoDePrueba(1), referidoDePrueba(2)]);
      });

      expect(find.text('Referir a un amigo'), findsOneWidget);
      expect(find.byKey(const Key('referir-mi-codigo')), findsOneWidget);
      expect(find.text('Amigo 1'), findsOneWidget);
      expect(find.text('+25 pts'), findsNWidgets(2));
    });

    testWidgets('sin amigos lo dice', (tester) async {
      await pump(tester);

      expect(find.text('Aún no te ha usado nadie'), findsOneWidget);
    });

    testWidgets('usar el código de un amigo lo envía y limpia el campo',
        (tester) async {
      final env = await pump(tester);

      await tester.enterText(
          find.byKey(const Key('referir-codigo')), 'sc9999zz');
      await tester.tap(find.text('Usar código'));
      await tester.pumpAndSettle();

      expect(env.referidos.codigosUsados, ['SC9999ZZ']);
      expect(find.textContaining('ganaste'), findsOneWidget);
    });

    testWidgets('un código mal escrito no se envía', (tester) async {
      final env = await pump(tester);

      await tester.enterText(find.byKey(const Key('referir-codigo')), 'abc');
      await tester.tap(find.text('Usar código'));
      await tester.pumpAndSettle();

      expect(find.text('El código tiene el formato SC1234AB.'), findsOneWidget);
      expect(env.referidos.codigosUsados, isEmpty);
    });
  });
}
