import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartcart/core/domain/user_role.dart';
import 'package:smartcart/core/pagination/paged_result.dart';
import 'package:smartcart/core/pagination/paginated_bloc.dart';
import 'package:smartcart/features/auth/domain/failures/auth_failure.dart';
import 'package:smartcart/features/misiones/domain/entities/mision.dart';
import 'package:smartcart/features/misiones/presentation/pages/misiones_page.dart';

import '../support/fakes_misiones.dart';
import '../support/pump_helpers.dart';

void main() {
  group('MotivoMision', () {
    test('se lee de la base y uno desconocido cuenta como desactualizado', () {
      expect(MotivoMision.fromDbName('sin_precio'), MotivoMision.sinPrecio);
      expect(MotivoMision.fromDbName('desactualizado'),
          MotivoMision.desactualizado);
      expect(MotivoMision.fromDbName('raro'), MotivoMision.desactualizado);
    });
  });

  group('GetMisionesUseCase', () {
    late MisionesEnv env;

    setUp(() {
      env = MisionesEnv()..iniciarSesionComoColaborador();
    });

    test('las misiones se piden por páginas', () async {
      for (var i = 1; i <= 5; i++) {
        env.misiones.lista.add(misionDePrueba(i));
      }

      final primera = await env.getMisiones(const PageRequest(pageSize: 2));
      final ultima =
          await env.getMisiones(const PageRequest(pageSize: 2, page: 2));

      expect(primera.items.map((m) => m.idProducto), ['p1', 'p2']);
      expect(primera.hasMore, isTrue);
      expect(ultima.items.map((m) => m.idProducto), ['p5']);
      expect(ultima.hasMore, isFalse);
    });

    test('quien no es colaborador no ve las misiones', () async {
      env.iniciarSesionCon({UserRole.cliente});

      await expectLater(
          env.getMisiones(const PageRequest()), throwsA(isA<AuthFailure>()));
    });

    test('sin sesión tampoco', () async {
      env.auth.current = null;

      await expectLater(
          env.getMisiones(const PageRequest()), throwsA(isA<AuthFailure>()));
    });
  });

  group('MisionesPage', () {
    Future<MisionesEnv> pump(
      WidgetTester tester, {
      void Function(MisionesEnv env)? prepare,
      int pageSize = 20,
    }) async {
      setScreenSize(tester, 420, 1000);
      final env = MisionesEnv()..iniciarSesionComoColaborador();
      prepare?.call(env);
      await tester.pumpWidget(MaterialApp(
        home: BlocProvider<PaginatedBloc<Mision>>(
          create: (_) => PaginatedBloc<Mision>(
            fetchPage: env.getMisiones.call,
            pageSize: pageSize,
            errorMessageFor: mensajeDeFallo,
          )..add(PaginatedStarted()),
          child: const MisionesPage(),
        ),
      ));
      await tester.pumpAndSettle();
      return env;
    }

    testWidgets('muestra cada misión con su motivo y sus puntos',
        (tester) async {
      await pump(tester, prepare: (env) {
        env.misiones.lista.addAll([
          misionDePrueba(1, puntos: 20),
          misionDePrueba(2,
              motivo: MotivoMision.desactualizado, puntos: 15),
        ]);
      });

      expect(find.text('Misiones'), findsOneWidget);
      expect(find.text('Producto 1'), findsOneWidget);
      expect(find.text('Comercio 1 • Sin precio registrado'), findsOneWidget);
      expect(find.text('+20 pts'), findsOneWidget);
      expect(find.text('Comercio 2 • Precio desactualizado'), findsOneWidget);
      expect(find.text('+15 pts'), findsOneWidget);
    });

    testWidgets('sin misiones muestra "No hay información disponible"',
        (tester) async {
      await pump(tester);

      expect(find.text('No hay información disponible'), findsOneWidget);
    });

    testWidgets('si falla la carga muestra el error', (tester) async {
      await pump(
        tester,
        prepare: (env) => env.misiones.listaError =
            const AuthFailure('No pudimos conectarnos.'),
      );

      expect(find.text('No pudimos conectarnos.'), findsOneWidget);
    });

    testWidgets('la lista se carga por páginas al desplazarse',
        (tester) async {
      await pump(tester, pageSize: 4, prepare: (env) {
        for (var i = 1; i <= 12; i++) {
          env.misiones.lista.add(misionDePrueba(i));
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
