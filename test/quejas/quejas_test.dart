import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartcart/core/domain/user_role.dart';
import 'package:smartcart/core/pagination/paged_result.dart';
import 'package:smartcart/core/pagination/paginated_bloc.dart';
import 'package:smartcart/core/ui/roles/roles_ui.dart';
import 'package:smartcart/features/auth/domain/failures/auth_failure.dart';
import 'package:smartcart/features/quejas/domain/entities/queja.dart';
import 'package:smartcart/features/quejas/domain/queja_validators.dart';
import 'package:smartcart/features/quejas/presentation/bloc/enviar_queja_bloc.dart';
import 'package:smartcart/features/quejas/presentation/bloc/gestionar_queja_bloc.dart';
import 'package:smartcart/features/quejas/presentation/pages/mis_quejas_page.dart';
import 'package:smartcart/features/quejas/presentation/pages/quejas_admin_page.dart';

import '../support/fakes_quejas.dart';
import '../support/pump_helpers.dart';

void main() {
  group('QuejaValidators', () {
    test('el asunto pide entre 3 y 80 caracteres', () {
      expect(QuejaValidators.asunto(''), isNotNull);
      expect(QuejaValidators.asunto('ab'), isNotNull);
      expect(QuejaValidators.asunto('a' * 81), isNotNull);
      expect(QuejaValidators.asunto('Demora'), isNull);
    });

    test('la descripción y la respuesta piden entre 10 y 500 caracteres', () {
      expect(QuejaValidators.descripcion(''), isNotNull);
      expect(QuejaValidators.descripcion('corta'), isNotNull);
      expect(QuejaValidators.descripcion('a' * 501), isNotNull);
      expect(QuejaValidators.descripcion('Una descripción clara'), isNull);
      expect(QuejaValidators.respuesta(''), isNotNull);
      expect(QuejaValidators.respuesta('corta'), isNotNull);
      expect(QuejaValidators.respuesta('Ya lo resolvimos'), isNull);
    });
  });

  group('EstadoQueja', () {
    test('se lee de la base y uno desconocido cuenta como abierta', () {
      expect(EstadoQueja.fromDbName('en_revision'), EstadoQueja.enRevision);
      expect(EstadoQueja.fromDbName('resuelta'), EstadoQueja.resuelta);
      expect(EstadoQueja.fromDbName('raro'), EstadoQueja.abierta);
    });
  });

  group('casos de uso', () {
    late QuejasEnv env;

    setUp(() {
      env = QuejasEnv()..iniciarSesionCon({UserRole.cliente});
    });

    test('enviar guarda la queja sin espacios sobrantes', () async {
      await env.enviarQueja(
        asunto: '  Demora  ',
        descripcion: '  El pedido llegó tarde.  ',
      );

      expect(env.quejas.acciones, ['crear Demora: El pedido llegó tarde.']);
    });

    test('una queja inválida no llega a la base', () async {
      await expectLater(
        env.enviarQueja(asunto: '', descripcion: 'El pedido llegó tarde.'),
        throwsA(isA<AuthFailure>()),
      );
      await expectLater(
        env.enviarQueja(asunto: 'Demora', descripcion: 'corta'),
        throwsA(isA<AuthFailure>()),
      );
      expect(env.quejas.acciones, isEmpty);
    });

    test('sin sesión no se envía ni se listan las quejas', () async {
      env.auth.current = null;

      await expectLater(
        env.enviarQueja(asunto: 'Demora', descripcion: 'El pedido llegó tarde.'),
        throwsA(isA<AuthFailure>()),
      );
      await expectLater(
          env.getMisQuejas(const PageRequest()), throwsA(isA<AuthFailure>()));
    });

    test('las quejas del usuario se piden por páginas', () async {
      for (var i = 1; i <= 5; i++) {
        env.quejas.lista.add(quejaDePrueba(i));
      }

      final primera = await env.getMisQuejas(const PageRequest(pageSize: 2));
      final ultima =
          await env.getMisQuejas(const PageRequest(pageSize: 2, page: 2));

      expect(primera.items.map((q) => q.id), ['q1', 'q2']);
      expect(primera.hasMore, isTrue);
      expect(ultima.items.map((q) => q.id), ['q5']);
      expect(ultima.hasMore, isFalse);
    });

    test('solo el administrador ve la bandeja y gestiona', () async {
      final queja = quejaDePrueba(1);

      await expectLater(env.getQuejasAdmin(const PageRequest()),
          throwsA(isA<AuthFailure>()));
      await expectLater(
          env.gestionarQueja.ponerEnRevision(queja), throwsA(isA<AuthFailure>()));
      await expectLater(
          env.gestionarQueja.resolver(queja, respuesta: 'Ya lo resolvimos.'),
          throwsA(isA<AuthFailure>()));
      expect(env.quejas.acciones, isEmpty);
    });

    test('el administrador pone en revisión y resuelve con respuesta',
        () async {
      env.iniciarSesionCon({UserRole.administrador});
      final abierta = quejaDePrueba(1);

      await env.gestionarQueja.ponerEnRevision(abierta);
      await env.gestionarQueja
          .resolver(abierta, respuesta: '  Ya lo resolvimos.  ');

      expect(env.quejas.acciones,
          ['revision q1', 'resolver q1: Ya lo resolvimos.']);
    });

    test('la respuesta es obligatoria y una resuelta no se reabre', () async {
      env.iniciarSesionCon({UserRole.administrador});

      await expectLater(
          env.gestionarQueja.resolver(quejaDePrueba(1), respuesta: 'corta'),
          throwsA(isA<AuthFailure>()));
      await expectLater(
          env.gestionarQueja.resolver(
            quejaDePrueba(2, estado: EstadoQueja.resuelta),
            respuesta: 'Ya lo resolvimos.',
          ),
          throwsA(isA<AuthFailure>()));
      await expectLater(
          env.gestionarQueja
              .ponerEnRevision(quejaDePrueba(3, estado: EstadoQueja.enRevision)),
          throwsA(isA<AuthFailure>()));
      expect(env.quejas.acciones, isEmpty);
    });
  });

  group('blocs', () {
    late QuejasEnv env;

    setUp(() {
      env = QuejasEnv()..iniciarSesionCon({UserRole.administrador});
    });

    test('enviar emite loading y luego success', () async {
      final bloc = env.enviarQuejaBloc();
      addTearDown(bloc.close);

      final esperado = expectLater(
        bloc.stream,
        emitsInOrder([
          isA<EnviarQuejaState>()
              .having((s) => s.status, 'status', EnviarQuejaStatus.loading),
          isA<EnviarQuejaState>()
              .having((s) => s.status, 'status', EnviarQuejaStatus.success)
              .having((s) => s.exitos, 'exitos', 1),
        ]),
      );
      bloc.add(QuejaEnviada(
          asunto: 'Demora', descripcion: 'El pedido llegó tarde.'));
      await esperado;
    });

    test('un dato inválido se muestra como error', () async {
      final bloc = env.enviarQuejaBloc();
      addTearDown(bloc.close);

      bloc.add(QuejaEnviada(asunto: '', descripcion: ''));
      final estado = await bloc.stream
          .firstWhere((s) => s.status == EnviarQuejaStatus.failure);

      expect(estado.mensaje, 'Escribe el asunto de la queja.');
    });

    test('gestionar avisa el resultado de cada acción', () async {
      final bloc = env.gestionarQuejaBloc();
      addTearDown(bloc.close);

      bloc.add(QuejaEnRevision(quejaDePrueba(1)));
      var estado = await bloc.stream
          .firstWhere((s) => s.status == GestionarQuejaStatus.success);
      expect(estado.mensaje, 'La queja quedó en revisión.');

      bloc.add(QuejaResuelta(quejaDePrueba(1), 'Ya lo resolvimos.'));
      estado = await bloc.stream.firstWhere(
          (s) => s.status == GestionarQuejaStatus.success && s.exitos == 2);
      expect(estado.mensaje, 'Respondiste la queja. El usuario recibió un aviso.');
    });

    test('un error inesperado muestra el mensaje genérico', () async {
      env.quejas.accionError = StateError('falla');
      final bloc = env.gestionarQuejaBloc();
      addTearDown(bloc.close);

      bloc.add(QuejaEnRevision(quejaDePrueba(1)));
      final estado = await bloc.stream
          .firstWhere((s) => s.status == GestionarQuejaStatus.failure);

      expect(estado.mensaje, 'Ocurrió un error inesperado. Inténtalo de nuevo.');
    });
  });

  group('MisQuejasPage', () {
    Future<QuejasEnv> pump(
      WidgetTester tester, {
      void Function(QuejasEnv env)? prepare,
    }) async {
      setScreenSize(tester, 420, 1000);
      final env = QuejasEnv()..iniciarSesionCon({UserRole.cliente});
      prepare?.call(env);
      await tester.pumpWidget(MaterialApp(
        home: MultiBlocProvider(
          providers: [
            BlocProvider<PaginatedBloc<Queja>>(
              create: (_) => PaginatedBloc<Queja>(
                fetchPage: env.getMisQuejas.call,
                errorMessageFor: mensajeDeFallo,
              )..add(PaginatedStarted()),
            ),
            BlocProvider<EnviarQuejaBloc>(
                create: (_) => env.enviarQuejaBloc()),
          ],
          child: const MisQuejasPage(tema: RolTema.cliente),
        ),
      ));
      await tester.pumpAndSettle();
      return env;
    }

    testWidgets('muestra cada queja con su estado y su respuesta',
        (tester) async {
      await pump(tester, prepare: (env) {
        env.quejas.lista.addAll([
          quejaDePrueba(1),
          quejaDePrueba(2,
              estado: EstadoQueja.resuelta, respuesta: 'Ya lo resolvimos.'),
        ]);
      });

      expect(find.text('Quejas y reclamos'), findsOneWidget);
      expect(find.text('Asunto 1'), findsOneWidget);
      expect(find.text('Abierta'), findsOneWidget);
      expect(find.text('Resuelta'), findsOneWidget);
      expect(find.text('Ya lo resolvimos.'), findsOneWidget);
      expect(find.text('Responder'), findsNothing);
    });

    testWidgets('sin quejas lo dice', (tester) async {
      await pump(tester);

      expect(find.text('Aún no has enviado quejas'), findsOneWidget);
    });

    testWidgets('enviar una queja la agrega a la lista', (tester) async {
      final env = await pump(tester);

      await tester.tap(find.byTooltip('Nueva queja'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('queja-asunto')), 'Demora');
      await tester.enterText(find.byKey(const Key('queja-descripcion')),
          'El pedido llegó tarde.');
      await tester.tap(find.text('Enviar'));
      await tester.pumpAndSettle();

      expect(env.quejas.acciones, ['crear Demora: El pedido llegó tarde.']);
      expect(
          find.text('Recibimos tu queja. Te avisaremos cuando la respondamos.'),
          findsOneWidget);
      expect(find.text('Demora'), findsOneWidget);
    });

    testWidgets('el formulario no deja enviar datos inválidos',
        (tester) async {
      final env = await pump(tester);

      await tester.tap(find.byTooltip('Nueva queja'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Enviar'));
      await tester.pumpAndSettle();

      expect(find.text('Escribe el asunto de la queja.'), findsOneWidget);
      expect(find.text('Cuéntanos qué pasó.'), findsOneWidget);
      expect(env.quejas.acciones, isEmpty);
    });

    testWidgets('si falla la carga muestra el error', (tester) async {
      await pump(
        tester,
        prepare: (env) =>
            env.quejas.listaError = const AuthFailure('No pudimos conectarnos.'),
      );

      expect(find.text('No pudimos conectarnos.'), findsOneWidget);
    });
  });

  group('QuejasAdminPage', () {
    Future<QuejasEnv> pump(
      WidgetTester tester, {
      void Function(QuejasEnv env)? prepare,
    }) async {
      setScreenSize(tester, 420, 1000);
      final env = QuejasEnv()..iniciarSesionCon({UserRole.administrador});
      prepare?.call(env);
      await tester.pumpWidget(MaterialApp(
        home: MultiBlocProvider(
          providers: [
            BlocProvider<PaginatedBloc<Queja>>(
              create: (_) => PaginatedBloc<Queja>(
                fetchPage: env.getQuejasAdmin.call,
                errorMessageFor: mensajeDeFallo,
              )..add(PaginatedStarted()),
            ),
            BlocProvider<GestionarQuejaBloc>(
                create: (_) => env.gestionarQuejaBloc()),
          ],
          child: const QuejasAdminPage(),
        ),
      ));
      await tester.pumpAndSettle();
      return env;
    }

    testWidgets('muestra las quejas con su autor', (tester) async {
      await pump(tester, prepare: (env) {
        env.quejas.lista.add(quejaDePrueba(1));
      });

      expect(find.text('Quejas'), findsOneWidget);
      expect(find.text('Asunto 1'), findsOneWidget);
      expect(find.textContaining('Autor 1'), findsOneWidget);
      expect(find.text('En revisión'), findsOneWidget);
      expect(find.text('Responder'), findsOneWidget);
    });

    testWidgets('sin quejas muestra "No hay información disponible"',
        (tester) async {
      await pump(tester);

      expect(find.text('No hay información disponible'), findsOneWidget);
    });

    testWidgets('poner en revisión cambia el estado de la queja',
        (tester) async {
      final env = await pump(tester, prepare: (env) {
        env.quejas.lista.add(quejaDePrueba(1));
      });

      await tester.tap(find.text('En revisión'));
      await tester.pumpAndSettle();

      expect(env.quejas.acciones, ['revision q1']);
      expect(find.text('La queja quedó en revisión.'), findsOneWidget);
      expect(find.text('Responder'), findsOneWidget);
    });

    testWidgets('responder pide la respuesta y resuelve la queja',
        (tester) async {
      final env = await pump(tester, prepare: (env) {
        env.quejas.lista.add(quejaDePrueba(1));
      });

      await tester.tap(find.text('Responder'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, 'Responder'));
      await tester.pumpAndSettle();
      expect(find.text('Escribe la respuesta para el usuario.'),
          findsOneWidget);

      await tester.enterText(
          find.byKey(const Key('respuesta-queja')), 'Ya lo resolvimos.');
      await tester.tap(find.widgetWithText(TextButton, 'Responder'));
      await tester.pumpAndSettle();

      expect(env.quejas.acciones, ['resolver q1: Ya lo resolvimos.']);
      expect(find.text('Respondiste la queja. El usuario recibió un aviso.'),
          findsOneWidget);
      expect(find.text('Resuelta'), findsOneWidget);
    });

    testWidgets('cancelar la respuesta no hace nada', (tester) async {
      final env = await pump(tester, prepare: (env) {
        env.quejas.lista.add(quejaDePrueba(1));
      });

      await tester.tap(find.text('Responder'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();

      expect(env.quejas.acciones, isEmpty);
    });

    testWidgets('una queja resuelta no tiene acciones', (tester) async {
      await pump(tester, prepare: (env) {
        env.quejas.lista.add(quejaDePrueba(1,
            estado: EstadoQueja.resuelta, respuesta: 'Ya lo resolvimos.'));
      });

      expect(find.text('Responder'), findsNothing);
      expect(find.text('En revisión'), findsNothing);
      expect(find.text('Ya lo resolvimos.'), findsOneWidget);
    });
  });
}
