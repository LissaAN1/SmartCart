import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartcart/core/domain/user_role.dart';
import 'package:smartcart/features/auth/domain/failures/auth_failure.dart';
import 'package:smartcart/features/propinas/domain/propina_validators.dart';
import 'package:smartcart/features/propinas/presentation/bloc/propina_bloc.dart';
import 'package:smartcart/features/propinas/presentation/pages/propina_page.dart';

import '../support/fakes_chat_propinas.dart';
import '../support/pump_helpers.dart';

void main() {
  group('PropinaValidators', () {
    test('la propina va de 500 a 50.000', () {
      expect(PropinaValidators.monto(null), isNotNull);
      expect(PropinaValidators.monto(499), isNotNull);
      expect(PropinaValidators.monto(50001), isNotNull);
      expect(PropinaValidators.monto(500), isNull);
      expect(PropinaValidators.monto(50000), isNull);
    });
  });

  group('casos de uso', () {
    late ChatPropinasEnv env;

    setUp(() {
      env = ChatPropinasEnv()..iniciarSesionCon({UserRole.cliente});
    });

    test('dejar una propina válida la guarda', () async {
      await env.dejarPropina('o1', 2000);

      expect(env.propinas.montos, [2000]);
      expect(await env.getPropina('o1'), 2000);
    });

    test('un valor fuera de rango no llega al repositorio', () async {
      await expectLater(
          env.dejarPropina('o1', 100), throwsA(isA<AuthFailure>()));
      await expectLater(
          env.dejarPropina('o1', null), throwsA(isA<AuthFailure>()));
      expect(env.propinas.montos, isEmpty);
    });

    test('sin sesión no se deja propina', () async {
      env.auth.current = null;

      await expectLater(
          env.dejarPropina('o1', 2000), throwsA(isA<AuthFailure>()));
      await expectLater(env.getPropina('o1'), throwsA(isA<AuthFailure>()));
    });
  });

  group('PropinaBloc', () {
    late ChatPropinasEnv env;

    setUp(() {
      env = ChatPropinasEnv()..iniciarSesionCon({UserRole.cliente});
    });

    test('consulta lo que ya dejó', () async {
      env.propinas.dejada = 3000;
      final bloc = env.propinaBloc();

      bloc.add(PropinaConsultada());
      await bloc.stream.firstWhere((s) => s.status == PropinaStatus.ready);

      expect(bloc.state.yaDejo, isTrue);
      expect(bloc.state.dejada, 3000);
      await bloc.close();
    });

    test('dejar la propina avisa y queda registrada', () async {
      final bloc = env.propinaBloc();
      bloc.add(PropinaConsultada());
      await bloc.stream.firstWhere((s) => s.status == PropinaStatus.ready);

      bloc.add(PropinaEnviada(2000));
      await bloc.stream.firstWhere((s) => s.yaDejo);

      expect(bloc.state.mensaje, contains('Gracias'));
      expect(env.propinas.montos, [2000]);
      await bloc.close();
    });

    test('si la base la rechaza muestra el motivo', () async {
      final bloc = env.propinaBloc();
      bloc.add(PropinaConsultada());
      await bloc.stream.firstWhere((s) => s.status == PropinaStatus.ready);

      env.propinas.error =
          const AuthFailure('Ya dejaste propina en esta orden.');
      bloc.add(PropinaEnviada(2000));
      await bloc.stream.firstWhere((s) => s.mensaje != null);

      expect(bloc.state.mensaje, 'Ya dejaste propina en esta orden.');
      expect(bloc.state.yaDejo, isFalse);
      await bloc.close();
    });
  });

  group('PropinaPage', () {
    Future<ChatPropinasEnv> pump(
      WidgetTester tester, {
      void Function(ChatPropinasEnv env)? prepare,
    }) async {
      setScreenSize(tester, 420, 900);
      final env = ChatPropinasEnv()..iniciarSesionCon({UserRole.cliente});
      prepare?.call(env);
      await tester.pumpWidget(MaterialApp(
        home: BlocProvider(
          create: (_) => env.propinaBloc()..add(PropinaConsultada()),
          child: const PropinaPage(),
        ),
      ));
      await tester.pumpAndSettle();
      return env;
    }

    testWidgets('elegir un valor y dejarlo', (tester) async {
      final env = await pump(tester);

      await tester.tap(find.byKey(const Key('propina-2000')));
      await tester.pump();
      await tester.tap(find.text('Dejar propina'));
      await tester.pumpAndSettle();

      expect(env.propinas.montos, [2000]);
      expect(find.byKey(const Key('propina-dejada')), findsOneWidget);
    });

    testWidgets('sin elegir un valor no se envía', (tester) async {
      final env = await pump(tester);

      await tester.tap(find.text('Dejar propina'));
      await tester.pumpAndSettle();

      expect(env.propinas.montos, isEmpty);
      expect(find.text('Elige cuánto quieres dejar.'), findsOneWidget);
    });

    testWidgets('si ya dejó propina lo dice y no ofrece otra', (tester) async {
      await pump(tester, prepare: (env) => env.propinas.dejada = 3000);

      expect(find.byKey(const Key('propina-dejada')), findsOneWidget);
      expect(find.text('Dejar propina'), findsNothing);
    });
  });
}
