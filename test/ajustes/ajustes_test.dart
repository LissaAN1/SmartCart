import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartcart/core/domain/approval_status.dart';
import 'package:smartcart/core/domain/user_role.dart';
import 'package:smartcart/core/ui/roles/roles_ui.dart';
import 'package:smartcart/features/ajustes/domain/entities/datos_negocio.dart';
import 'package:smartcart/features/ajustes/presentation/bloc/ajustes_cuenta_bloc.dart';
import 'package:smartcart/features/ajustes/presentation/bloc/ajustes_negocio_bloc.dart';
import 'package:smartcart/features/ajustes/presentation/bloc/avisos_bloc.dart';
import 'package:smartcart/features/ajustes/presentation/pages/ajustes_cuenta_page.dart';
import 'package:smartcart/features/ajustes/presentation/pages/ajustes_negocio_page.dart';
import 'package:smartcart/features/ajustes/presentation/pages/ayuda_page.dart';
import 'package:smartcart/features/auth/domain/failures/auth_failure.dart';

import '../support/fakes.dart';
import '../support/fakes_ajustes.dart';
import '../support/pump_helpers.dart';

DatosNegocio _negocio({
  String nombre = 'Tienda Nueva',
  String direccion = 'Calle 5 # 10-20',
  String apertura = '08:00',
  String cierre = '20:00',
}) =>
    DatosNegocio(
      nombre: nombre,
      direccion: direccion,
      horaApertura: apertura,
      horaCierre: cierre,
    );

void main() {
  group('casos de uso', () {
    late AjustesEnv env;

    setUp(() {
      env = AjustesEnv()..iniciarSesionCon({UserRole.cliente});
    });

    test('actualizar el perfil guarda el nombre y el teléfono limpios',
        () async {
      await env.actualizarPerfil(
          nombre: '  Ana Gómez ', telefono: ' 3001112233 ');

      expect(env.ajustes.nombre, 'Ana Gómez');
      expect(env.ajustes.telefono, '3001112233');
    });

    test('un teléfono vacío se guarda como nulo', () async {
      await env.actualizarPerfil(nombre: 'Ana Gómez', telefono: '  ');

      expect(env.ajustes.telefono, isNull);
    });

    test('el perfil pide nombre y un teléfono válido', () async {
      await expectLater(env.actualizarPerfil(nombre: ' ', telefono: ''),
          throwsA(isA<AuthFailure>()));
      await expectLater(env.actualizarPerfil(nombre: 'Ana', telefono: 'abc'),
          throwsA(isA<AuthFailure>()));
      expect(env.ajustes.nombre, isNull);
    });

    test('la contraseña nueva pide 8 caracteres y que coincidan', () async {
      await expectLater(
          env.cambiarContrasena(nueva: 'corta', repetida: 'corta'),
          throwsA(isA<AuthFailure>()));
      await expectLater(
          env.cambiarContrasena(nueva: 'larga-123', repetida: 'otra-1234'),
          throwsA(isA<AuthFailure>()));
      expect(env.ajustes.contrasena, isNull);

      await env.cambiarContrasena(nueva: 'larga-123', repetida: 'larga-123');

      expect(env.ajustes.contrasena, 'larga-123');
    });

    test('el negocio valida nombre, dirección y horario', () async {
      await expectLater(env.actualizarNegocio(_negocio(nombre: 'ab')),
          throwsA(isA<AuthFailure>()));
      await expectLater(env.actualizarNegocio(_negocio(direccion: ' ')),
          throwsA(isA<AuthFailure>()));
      await expectLater(env.actualizarNegocio(_negocio(apertura: '8am')),
          throwsA(isA<AuthFailure>()));
      await expectLater(
          env.actualizarNegocio(_negocio(apertura: '20:00', cierre: '08:00')),
          throwsA(isA<AuthFailure>()));
      expect(env.ajustes.negocio, isNull);

      await env.actualizarNegocio(_negocio(nombre: ' Tienda Nueva '));

      expect(env.ajustes.negocio!.nombre, 'Tienda Nueva');
    });

    test('los avisos se leen y se guardan', () async {
      expect(await env.getAvisos(), isTrue);

      await env.guardarAvisos(false);

      expect(env.ajustes.avisos, isFalse);
    });

    test('sin sesión nada se guarda', () async {
      env.auth.current = null;

      await expectLater(env.actualizarPerfil(nombre: 'Ana', telefono: ''),
          throwsA(isA<AuthFailure>()));
      await expectLater(
          env.cambiarContrasena(nueva: 'larga-123', repetida: 'larga-123'),
          throwsA(isA<AuthFailure>()));
      await expectLater(
          env.actualizarNegocio(_negocio()), throwsA(isA<AuthFailure>()));
      await expectLater(env.getAvisos(), throwsA(isA<AuthFailure>()));
      await expectLater(env.guardarAvisos(false), throwsA(isA<AuthFailure>()));
    });
  });

  group('blocs', () {
    late AjustesEnv env;

    setUp(() {
      env = AjustesEnv()..iniciarSesionCon({UserRole.cliente});
    });

    test('AjustesCuentaBloc avisa el éxito y el error', () async {
      final bloc = env.cuentaBloc();

      bloc.add(PerfilGuardado(nombre: 'Ana', telefono: ''));
      await bloc.stream
          .firstWhere((s) => s.status == AjustesCuentaStatus.success);
      expect(bloc.state.mensaje, 'Guardamos tus datos.');
      expect(bloc.state.exitos, 1);

      bloc.add(ContrasenaCambiada(nueva: 'x', repetida: 'x'));
      await bloc.stream
          .firstWhere((s) => s.status == AjustesCuentaStatus.failure);
      expect(bloc.state.mensaje, 'Usa mínimo 8 caracteres');
      await bloc.close();
    });

    test('AjustesCuentaBloc muestra un error inesperado en genérico', () async {
      env.ajustes.error = Exception('boom');
      final bloc = env.cuentaBloc();

      bloc.add(PerfilGuardado(nombre: 'Ana', telefono: ''));
      await bloc.stream
          .firstWhere((s) => s.status == AjustesCuentaStatus.failure);

      expect(bloc.state.mensaje,
          'Ocurrió un error inesperado. Inténtalo de nuevo.');
      await bloc.close();
    });

    test('AjustesNegocioBloc guarda y reporta', () async {
      final bloc = env.negocioBloc();

      bloc.add(NegocioGuardado(_negocio(cierre: '07:00')));
      await bloc.stream
          .firstWhere((s) => s.status == AjustesNegocioStatus.failure);
      expect(bloc.state.mensaje, 'El cierre debe ser después de la apertura');

      bloc.add(NegocioGuardado(_negocio()));
      await bloc.stream
          .firstWhere((s) => s.status == AjustesNegocioStatus.success);
      expect(env.ajustes.negocio!.nombre, 'Tienda Nueva');
      await bloc.close();
    });

    test('AvisosBloc carga y vuelve atrás si no puede guardar', () async {
      env.ajustes.avisos = false;
      final bloc = env.avisosBloc();

      bloc.add(AvisosConsultados());
      await bloc.stream.firstWhere((s) => s.status == AvisosStatus.ready);
      expect(bloc.state.activos, isFalse);

      bloc.add(AvisosCambiados(true));
      await bloc.stream.firstWhere((s) => s.activos);
      await Future<void>.delayed(Duration.zero);
      expect(env.ajustes.avisos, isTrue);

      env.ajustes.error = const AuthFailure('Sin conexión.');
      bloc.add(AvisosCambiados(false));
      await bloc.stream.firstWhere((s) => s.mensaje != null);
      expect(bloc.state.activos, isTrue);
      expect(bloc.state.mensaje, 'Sin conexión.');
      await bloc.close();
    });
  });

  group('AjustesCuentaPage', () {
    Future<AjustesEnv> pump(WidgetTester tester, RolTema tema) async {
      setScreenSize(tester, 420, 1200);
      final env = AjustesEnv()..iniciarSesionCon({UserRole.cliente});
      await tester.pumpWidget(MaterialApp(
        home: MultiBlocProvider(
          providers: [
            BlocProvider(create: (_) => env.cuentaBloc()),
            BlocProvider(
                create: (_) => env.avisosBloc()..add(AvisosConsultados())),
          ],
          child: AjustesCuentaPage(
            profile: profileWith({UserRole.cliente}),
            tema: tema,
          ),
        ),
      ));
      await tester.pumpAndSettle();
      return env;
    }

    testWidgets('muestra los datos actuales y guarda los cambios',
        (tester) async {
      final env = await pump(tester, RolTema.cliente);

      expect(find.text('Ana María Gómez'), findsOneWidget);
      await tester.enterText(
          find.byKey(const Key('ajustes-nombre')), 'Ana Nueva');
      await tester.tap(find.text('Guardar datos'));
      await tester.pumpAndSettle();

      expect(env.ajustes.nombre, 'Ana Nueva');
      expect(find.text('Guardamos tus datos.'), findsOneWidget);
    });

    testWidgets('no guarda un nombre vacío', (tester) async {
      final env = await pump(tester, RolTema.cliente);

      await tester.enterText(find.byKey(const Key('ajustes-nombre')), '');
      await tester.tap(find.text('Guardar datos'));
      await tester.pumpAndSettle();

      expect(find.text('Escribe tu nombre completo'), findsOneWidget);
      expect(env.ajustes.nombre, isNull);
    });

    testWidgets('cambia la contraseña y limpia los campos', (tester) async {
      final env = await pump(tester, RolTema.cliente);

      await tester.enterText(
          find.byKey(const Key('ajustes-contrasena')), 'nueva-1234');
      await tester.enterText(
          find.byKey(const Key('ajustes-contrasena-repetida')), 'nueva-1234');
      await tester.tap(find.text('Cambiar contraseña'));
      await tester.pumpAndSettle();

      expect(env.ajustes.contrasena, 'nueva-1234');
      expect(find.text('Cambiaste tu contraseña.'), findsOneWidget);
    });

    testWidgets('el cliente activa o desactiva sus avisos', (tester) async {
      final env = await pump(tester, RolTema.cliente);

      await tester.tap(find.byKey(const Key('ajustes-avisos')));
      await tester.pumpAndSettle();

      expect(env.ajustes.avisos, isFalse);
    });

    testWidgets('el colaborador no ve los avisos', (tester) async {
      await pump(tester, RolTema.colaborador);

      expect(find.byKey(const Key('ajustes-avisos')), findsNothing);
    });
  });

  group('AjustesNegocioPage', () {
    Future<AjustesEnv> pump(WidgetTester tester) async {
      setScreenSize(tester, 420, 1000);
      final env = AjustesEnv()..iniciarSesionCon({UserRole.cliente});
      await tester.pumpWidget(MaterialApp(
        home: BlocProvider(
          create: (_) => env.negocioBloc(),
          child: AjustesNegocioPage(
              comercio: comercioConEstado(ApprovalStatus.aprobado)),
        ),
      ));
      await tester.pumpAndSettle();
      return env;
    }

    testWidgets('guarda el nombre, la dirección y el horario', (tester) async {
      final env = await pump(tester);

      await tester.enterText(
          find.byKey(const Key('negocio-nombre')), 'Tienda Nueva');
      await tester.enterText(find.byKey(const Key('negocio-cierre')), '21:30');
      await tester.tap(find.text('Guardar cambios'));
      await tester.pumpAndSettle();

      expect(env.ajustes.negocio!.nombre, 'Tienda Nueva');
      expect(env.ajustes.negocio!.horaCierre, '21:30');
    });

    testWidgets('un cierre antes de la apertura no se guarda', (tester) async {
      final env = await pump(tester);

      await tester.enterText(
          find.byKey(const Key('negocio-apertura')), '10:00');
      await tester.enterText(find.byKey(const Key('negocio-cierre')), '09:00');
      await tester.tap(find.text('Guardar cambios'));
      await tester.pumpAndSettle();

      expect(find.text('El cierre debe ser después de la apertura'),
          findsOneWidget);
      expect(env.ajustes.negocio, isNull);
    });
  });

  group('AyudaPage', () {
    testWidgets('muestra las preguntas del rol y abre la respuesta',
        (tester) async {
      setScreenSize(tester, 420, 1200);
      await tester.pumpWidget(
          const MaterialApp(home: AyudaPage(tema: RolTema.colaborador)));
      await tester.pumpAndSettle();

      expect(find.text('Ayuda y soporte'), findsOneWidget);
      expect(find.text('¿Cómo gano puntos?'), findsOneWidget);
      expect(find.text('¿Cómo reporto un problema?'), findsOneWidget);

      await tester.tap(find.text('¿Cómo gano puntos?'));
      await tester.pumpAndSettle();

      expect(
          find.textContaining('Reportando precios con foto'), findsOneWidget);
    });

    testWidgets('el administrador no tiene el atajo a quejas', (tester) async {
      setScreenSize(tester, 420, 1600);
      await tester
          .pumpWidget(const MaterialApp(home: AyudaPage(tema: RolTema.admin)));
      await tester.pumpAndSettle();

      expect(find.text('Quejas y reclamos'), findsNothing);
    });
  });
}
