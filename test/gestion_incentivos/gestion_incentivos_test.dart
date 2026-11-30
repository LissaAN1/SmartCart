import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartcart/core/domain/user_role.dart';
import 'package:smartcart/core/pagination/paged_result.dart';
import 'package:smartcart/core/pagination/paginated_bloc.dart';
import 'package:smartcart/features/auth/domain/failures/auth_failure.dart';
import 'package:smartcart/features/gestion_incentivos/domain/entities/incentivo_admin.dart';
import 'package:smartcart/features/gestion_incentivos/domain/incentivo_validators.dart';
import 'package:smartcart/features/gestion_incentivos/presentation/bloc/guardar_incentivo_bloc.dart';
import 'package:smartcart/features/gestion_incentivos/presentation/pages/gestion_incentivos_page.dart';

import '../support/fakes_gestion_incentivos.dart';
import '../support/pump_helpers.dart';

void main() {
  group('IncentivoValidators', () {
    test('el nombre pide entre 3 y 60 caracteres', () {
      expect(IncentivoValidators.nombre(''), isNotNull);
      expect(IncentivoValidators.nombre('ab'), isNotNull);
      expect(IncentivoValidators.nombre('a' * 61), isNotNull);
      expect(IncentivoValidators.nombre('Bono'), isNull);
    });

    test('la descripción puede ir vacía pero no pasar de 200', () {
      expect(IncentivoValidators.descripcion(''), isNull);
      expect(IncentivoValidators.descripcion('a' * 201), isNotNull);
    });

    test('el costo es un entero entre 1 y 100000', () {
      expect(IncentivoValidators.costo(''), isNotNull);
      expect(IncentivoValidators.costo('abc'), isNotNull);
      expect(IncentivoValidators.costo('0'), isNotNull);
      expect(IncentivoValidators.costo('100001'), isNotNull);
      expect(IncentivoValidators.costo('1'), isNull);
      expect(IncentivoValidators.costo('100000'), isNull);
    });
  });

  group('casos de uso', () {
    late GestionIncentivosEnv env;

    setUp(() {
      env = GestionIncentivosEnv()..iniciarSesionCon({UserRole.administrador});
      env.incentivos.lista.addAll([
        incentivoDePrueba(1),
        incentivoDePrueba(2, activo: false),
      ]);
    });

    test('la lista trae también los desactivados, por páginas', () async {
      for (var i = 3; i <= 5; i++) {
        env.incentivos.lista.add(incentivoDePrueba(i));
      }

      final primera = await env.getIncentivos(const PageRequest(pageSize: 2));
      final ultima =
          await env.getIncentivos(const PageRequest(pageSize: 2, page: 2));

      expect(primera.items.map((i) => i.id), ['i1', 'i2']);
      expect(primera.hasMore, isTrue);
      expect(ultima.items.map((i) => i.id), ['i5']);
      expect(ultima.hasMore, isFalse);
    });

    test('guardar envía el incentivo sin espacios sobrantes', () async {
      await env.guardarIncentivo(const BorradorIncentivo(
        nombre: '  Bono nuevo  ',
        descripcion: '  Para compras.  ',
        costoPuntos: 250,
        activo: true,
      ));

      final guardado = env.incentivos.guardados.single;
      expect(guardado.id, isNull);
      expect(guardado.nombre, 'Bono nuevo');
      expect(guardado.descripcion, 'Para compras.');
      expect(guardado.costoPuntos, 250);
    });

    test('un dato inválido no llega a la base', () async {
      await expectLater(
        env.guardarIncentivo(const BorradorIncentivo(
          nombre: 'ab',
          descripcion: '',
          costoPuntos: 100,
          activo: true,
        )),
        throwsA(isA<AuthFailure>()),
      );
      await expectLater(
        env.guardarIncentivo(const BorradorIncentivo(
          nombre: 'Bono válido',
          descripcion: '',
          costoPuntos: 0,
          activo: true,
        )),
        throwsA(isA<AuthFailure>()),
      );
      expect(env.incentivos.guardados, isEmpty);
    });

    test('quien no es administrador no ve ni guarda', () async {
      env.iniciarSesionCon({UserRole.cliente});

      await expectLater(
          env.getIncentivos(const PageRequest()), throwsA(isA<AuthFailure>()));
      await expectLater(
        env.guardarIncentivo(const BorradorIncentivo(
          nombre: 'Bono válido',
          descripcion: '',
          costoPuntos: 100,
          activo: true,
        )),
        throwsA(isA<AuthFailure>()),
      );
      expect(env.incentivos.guardados, isEmpty);
    });
  });

  group('GuardarIncentivoBloc', () {
    late GestionIncentivosEnv env;

    setUp(() {
      env = GestionIncentivosEnv()..iniciarSesionCon({UserRole.administrador});
    });

    test('crear emite loading y luego success', () async {
      final bloc = env.guardarIncentivoBloc();
      addTearDown(bloc.close);

      final esperado = expectLater(
        bloc.stream,
        emitsInOrder([
          isA<GuardarIncentivoState>()
              .having((s) => s.status, 'status', GuardarIncentivoStatus.loading),
          isA<GuardarIncentivoState>()
              .having((s) => s.status, 'status', GuardarIncentivoStatus.success)
              .having((s) => s.mensaje, 'mensaje', 'Creaste el incentivo Bono.'),
        ]),
      );
      bloc.add(IncentivoGuardado(const BorradorIncentivo(
        nombre: 'Bono',
        descripcion: '',
        costoPuntos: 100,
        activo: true,
      )));
      await esperado;
    });

    test('editar avisa que se guardaron los cambios', () async {
      final bloc = env.guardarIncentivoBloc();
      addTearDown(bloc.close);

      bloc.add(IncentivoGuardado(const BorradorIncentivo(
        id: 'i1',
        nombre: 'Bono',
        descripcion: '',
        costoPuntos: 100,
        activo: false,
      )));
      final estado = await bloc.stream
          .firstWhere((s) => s.status == GuardarIncentivoStatus.success);

      expect(estado.mensaje, 'Guardaste los cambios de Bono.');
    });

    test('un error de la base se muestra con su mensaje', () async {
      env.incentivos.guardarError =
          const AuthFailure('Ya existe un incentivo con ese nombre.');
      final bloc = env.guardarIncentivoBloc();
      addTearDown(bloc.close);

      bloc.add(IncentivoGuardado(const BorradorIncentivo(
        nombre: 'Bono',
        descripcion: '',
        costoPuntos: 100,
        activo: true,
      )));
      final estado = await bloc.stream
          .firstWhere((s) => s.status == GuardarIncentivoStatus.failure);

      expect(estado.mensaje, 'Ya existe un incentivo con ese nombre.');
    });

    test('un error inesperado muestra el mensaje genérico', () async {
      env.incentivos.guardarError = StateError('falla');
      final bloc = env.guardarIncentivoBloc();
      addTearDown(bloc.close);

      bloc.add(IncentivoGuardado(const BorradorIncentivo(
        nombre: 'Bono',
        descripcion: '',
        costoPuntos: 100,
        activo: true,
      )));
      final estado = await bloc.stream
          .firstWhere((s) => s.status == GuardarIncentivoStatus.failure);

      expect(estado.mensaje, 'Ocurrió un error inesperado. Inténtalo de nuevo.');
    });
  });

  group('GestionIncentivosPage', () {
    Future<GestionIncentivosEnv> pump(
      WidgetTester tester, {
      void Function(GestionIncentivosEnv env)? prepare,
      int pageSize = 20,
    }) async {
      setScreenSize(tester, 420, 1000);
      final env = GestionIncentivosEnv()
        ..iniciarSesionCon({UserRole.administrador});
      prepare?.call(env);
      await tester.pumpWidget(MaterialApp(
        home: MultiBlocProvider(
          providers: [
            BlocProvider<PaginatedBloc<IncentivoAdmin>>(
              create: (_) => PaginatedBloc<IncentivoAdmin>(
                fetchPage: env.getIncentivos.call,
                pageSize: pageSize,
                errorMessageFor: mensajeDeFallo,
              )..add(PaginatedStarted()),
            ),
            BlocProvider<GuardarIncentivoBloc>(
                create: (_) => env.guardarIncentivoBloc()),
          ],
          child: const GestionIncentivosPage(),
        ),
      ));
      await tester.pumpAndSettle();
      return env;
    }

    testWidgets('muestra los incentivos con su costo y su estado',
        (tester) async {
      await pump(tester, prepare: (env) {
        env.incentivos.lista.addAll([
          incentivoDePrueba(1, costo: 150),
          incentivoDePrueba(2, activo: false),
        ]);
      });

      expect(find.text('Incentivos'), findsOneWidget);
      expect(find.text('Incentivo 1'), findsOneWidget);
      expect(find.text('150 pts'), findsOneWidget);
      expect(find.text('Disponible'), findsOneWidget);
      expect(find.text('Desactivado'), findsOneWidget);
    });

    testWidgets('sin incentivos muestra "No hay información disponible"',
        (tester) async {
      await pump(tester);

      expect(find.text('No hay información disponible'), findsOneWidget);
    });

    testWidgets('crear un incentivo lo agrega a la lista', (tester) async {
      final env = await pump(tester);

      await tester.tap(find.byTooltip('Nuevo incentivo'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('incentivo-nombre')), 'Bono');
      await tester.enterText(find.byKey(const Key('incentivo-costo')), '120');
      await tester.tap(find.text('Guardar'));
      await tester.pumpAndSettle();

      expect(env.incentivos.guardados.single.nombre, 'Bono');
      expect(env.incentivos.guardados.single.costoPuntos, 120);
      expect(find.text('Creaste el incentivo Bono.'), findsOneWidget);
      expect(find.text('120 pts'), findsOneWidget);
    });

    testWidgets('el formulario no deja guardar datos inválidos',
        (tester) async {
      final env = await pump(tester);

      await tester.tap(find.byTooltip('Nuevo incentivo'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Guardar'));
      await tester.pumpAndSettle();

      expect(find.text('Escribe el nombre del incentivo.'), findsOneWidget);
      expect(find.text('Escribe el costo en puntos.'), findsOneWidget);
      expect(env.incentivos.guardados, isEmpty);
    });

    testWidgets('editar un incentivo cambia su costo y puede desactivarlo',
        (tester) async {
      final env = await pump(tester, prepare: (env) {
        env.incentivos.lista.add(incentivoDePrueba(1));
      });

      await tester.tap(find.text('Incentivo 1'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('incentivo-costo')), '300');
      await tester.tap(find.byKey(const Key('incentivo-activo')));
      await tester.tap(find.text('Guardar'));
      await tester.pumpAndSettle();

      final guardado = env.incentivos.guardados.single;
      expect(guardado.id, 'i1');
      expect(guardado.costoPuntos, 300);
      expect(guardado.activo, isFalse);
      expect(find.text('Guardaste los cambios de Incentivo 1.'),
          findsOneWidget);
      expect(find.text('Desactivado'), findsOneWidget);
    });

    testWidgets('cancelar el formulario no guarda nada', (tester) async {
      final env = await pump(tester);

      await tester.tap(find.byTooltip('Nuevo incentivo'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();

      expect(env.incentivos.guardados, isEmpty);
    });

    testWidgets('si la base rechaza el guardado muestra el motivo',
        (tester) async {
      await pump(tester, prepare: (env) {
        env.incentivos.guardarError =
            const AuthFailure('Ya existe un incentivo con ese nombre.');
      });

      await tester.tap(find.byTooltip('Nuevo incentivo'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('incentivo-nombre')), 'Bono');
      await tester.enterText(find.byKey(const Key('incentivo-costo')), '120');
      await tester.tap(find.text('Guardar'));
      await tester.pumpAndSettle();

      expect(find.text('Ya existe un incentivo con ese nombre.'),
          findsOneWidget);
    });

    testWidgets('la lista se carga por páginas al desplazarse',
        (tester) async {
      await pump(tester, pageSize: 4, prepare: (env) {
        for (var i = 1; i <= 12; i++) {
          env.incentivos.lista.add(incentivoDePrueba(i));
        }
      });
      expect(find.text('Incentivo 12'), findsNothing);

      await tester.dragUntilVisible(
        find.text('Incentivo 12'),
        find.byType(Scrollable).last,
        const Offset(0, -300),
      );
      await tester.pumpAndSettle();

      expect(find.text('Incentivo 12'), findsOneWidget);
    });
  });
}
