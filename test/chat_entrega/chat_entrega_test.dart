import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartcart/core/domain/user_role.dart';
import 'package:smartcart/core/ui/roles/roles_ui.dart';
import 'package:smartcart/features/auth/domain/failures/auth_failure.dart';
import 'package:smartcart/features/chat_entrega/domain/chat_validators.dart';
import 'package:smartcart/features/chat_entrega/presentation/bloc/chat_entrega_bloc.dart';
import 'package:smartcart/features/chat_entrega/presentation/pages/chat_entrega_page.dart';

import '../support/fakes_chat_propinas.dart';
import '../support/pump_helpers.dart';

void main() {
  group('ChatValidators', () {
    test('el mensaje no puede estar vacío ni pasar de 300 caracteres', () {
      expect(ChatValidators.mensaje(''), isNotNull);
      expect(ChatValidators.mensaje('   '), isNotNull);
      expect(ChatValidators.mensaje('a' * 301), isNotNull);
      expect(ChatValidators.mensaje('Ya llegué'), isNull);
    });
  });

  group('casos de uso', () {
    late ChatPropinasEnv env;

    setUp(() {
      env = ChatPropinasEnv()..iniciarSesionCon({UserRole.cliente});
    });

    test('enviar un mensaje lo manda sin espacios sobrantes', () async {
      await env.enviarMensaje('o1', '  Ya llegué  ');

      expect(env.chat.enviados, ['Ya llegué']);
    });

    test('un mensaje vacío no llega al repositorio', () async {
      await expectLater(
          env.enviarMensaje('o1', ' '), throwsA(isA<AuthFailure>()));
      expect(env.chat.enviados, isEmpty);
    });

    test('los mensajes se piden al repositorio', () async {
      env.chat.lista.add(mensajeDePrueba(1));

      final mensajes = await env.getMensajes('o1');

      expect(mensajes.map((m) => m.id), [1]);
    });

    test('sin sesión no hay chat', () async {
      env.auth.current = null;

      await expectLater(env.getMensajes('o1'), throwsA(isA<AuthFailure>()));
      await expectLater(
          env.enviarMensaje('o1', 'Hola'), throwsA(isA<AuthFailure>()));
    });
  });

  group('ChatEntregaBloc', () {
    late ChatPropinasEnv env;

    setUp(() {
      env = ChatPropinasEnv()..iniciarSesionCon({UserRole.cliente});
    });

    test('carga los mensajes', () async {
      env.chat.lista.addAll([mensajeDePrueba(1), mensajeDePrueba(2)]);
      final bloc = env.chatBloc();

      bloc.add(ChatConsultado());
      await bloc.stream.firstWhere((s) => s.status == ChatEntregaStatus.ready);

      expect(bloc.state.mensajes, hasLength(2));
      await bloc.close();
    });

    test('enviar un mensaje lo agrega y vuelve a cargar', () async {
      final bloc = env.chatBloc();
      bloc.add(ChatConsultado());
      await bloc.stream.firstWhere((s) => s.status == ChatEntregaStatus.ready);

      bloc.add(MensajeEnviado('Hola'));
      await bloc.stream.firstWhere((s) => s.enviados == 1);

      expect(bloc.state.mensajes.single.texto, 'Hola');
      await bloc.close();
    });

    test('si falla la carga muestra el error', () async {
      env.chat.error = const AuthFailure('No puedes ver este chat.');
      final bloc = env.chatBloc();

      bloc.add(ChatConsultado());
      await bloc.stream
          .firstWhere((s) => s.status == ChatEntregaStatus.failure);

      expect(bloc.state.mensajeError, 'No puedes ver este chat.');
      await bloc.close();
    });

    test('si falla el envío conserva los mensajes y avisa', () async {
      env.chat.lista.add(mensajeDePrueba(1));
      final bloc = env.chatBloc();
      bloc.add(ChatConsultado());
      await bloc.stream.firstWhere((s) => s.status == ChatEntregaStatus.ready);

      env.chat.error = const AuthFailure('Esta entrega ya terminó.');
      bloc.add(MensajeEnviado('Hola'));
      await bloc.stream.firstWhere((s) => s.mensajeError != null);

      expect(bloc.state.mensajes, hasLength(1));
      expect(bloc.state.mensajeError, 'Esta entrega ya terminó.');
      await bloc.close();
    });
  });

  group('ChatEntregaPage', () {
    Future<ChatPropinasEnv> pump(
      WidgetTester tester, {
      void Function(ChatPropinasEnv env)? prepare,
    }) async {
      setScreenSize(tester, 420, 900);
      final env = ChatPropinasEnv()..iniciarSesionCon({UserRole.cliente});
      prepare?.call(env);
      await tester.pumpWidget(MaterialApp(
        home: BlocProvider(
          create: (_) => env.chatBloc()..add(ChatConsultado()),
          child: const ChatEntregaPage(
            tema: RolTema.cliente,
            titulo: 'Chat con el repartidor',
          ),
        ),
      ));
      await tester.pumpAndSettle();
      return env;
    }

    testWidgets('muestra los mensajes de los dos', (tester) async {
      await pump(tester, prepare: (env) {
        env.chat.lista.addAll([
          mensajeDePrueba(1, texto: 'Voy en camino'),
          mensajeDePrueba(2, mio: true, texto: 'Te espero'),
        ]);
      });

      expect(find.text('Chat con el repartidor'), findsOneWidget);
      expect(find.text('Voy en camino'), findsOneWidget);
      expect(find.text('Te espero'), findsOneWidget);
    });

    testWidgets('sin mensajes invita a escribir el primero', (tester) async {
      await pump(tester);

      expect(find.text('Aún no hay mensajes. Escribe el primero.'),
          findsOneWidget);
    });

    testWidgets('escribir y enviar agrega el mensaje y limpia el campo',
        (tester) async {
      final env = await pump(tester);

      await tester.enterText(find.byKey(const Key('chat-texto')), 'Ya llegué');
      await tester.tap(find.byKey(const Key('chat-enviar')));
      await tester.pumpAndSettle();

      expect(env.chat.enviados, ['Ya llegué']);
      expect(find.text('Ya llegué'), findsOneWidget);
      final campo =
          tester.widget<TextField>(find.byKey(const Key('chat-texto')));
      expect(campo.controller!.text, isEmpty);
    });

    testWidgets('un mensaje vacío no se envía', (tester) async {
      final env = await pump(tester);

      await tester.tap(find.byKey(const Key('chat-enviar')));
      await tester.pumpAndSettle();

      expect(env.chat.enviados, isEmpty);
    });

    testWidgets('si falla la carga permite reintentar', (tester) async {
      final env = await pump(
        tester,
        prepare: (env) =>
            env.chat.error = const AuthFailure('No puedes ver este chat.'),
      );
      expect(find.text('No puedes ver este chat.'), findsOneWidget);

      env.chat.error = null;
      await tester.tap(find.text('Reintentar'));
      await tester.pumpAndSettle();

      expect(find.text('No puedes ver este chat.'), findsNothing);
    });
  });
}
