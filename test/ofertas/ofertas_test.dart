import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartcart/core/domain/user_role.dart';
import 'package:smartcart/core/pagination/paged_result.dart';
import 'package:smartcart/core/pagination/paginated_bloc.dart';
import 'package:smartcart/features/auth/domain/failures/auth_failure.dart';
import 'package:smartcart/features/cliente/presentation/cliente_blocs.dart';
import 'package:smartcart/features/home/presentation/pages/role_shell.dart';
import 'package:smartcart/features/ofertas/domain/entities/oferta_cercana.dart';
import 'package:smartcart/features/ofertas/domain/repository/ofertas_repository.dart';
import 'package:smartcart/features/ofertas/domain/usecases/get_ofertas_cerca_usecase.dart';
import 'package:smartcart/features/ofertas/presentation/pages/ofertas_page.dart';
import 'package:smartcart/features/ofertas/presentation/widgets/oferta_widgets.dart';
import 'package:smartcart/features/session/ui/bloc/session_bloc.dart';

import '../support/fakes.dart';
import '../support/fakes_cliente.dart';
import '../support/pump_helpers.dart';

// Ofertas reales del Home del cliente y de la pestaña "Ofertas": las
// promociones vigentes de ofertas_cerca() (docs/sql/sprint3_ofertas_home.sql).

const _arroz = OfertaCercana(
  clave: 'cb:7701234567890',
  idProducto: 'p1', // el arroz del carrito de ejemplo
  nombre: 'Arroz blanco 500 g',
  categoria: 'Super',
  idComercio: 'c1',
  comercio: 'Minimercado La Esquina',
  precio: 2400,
  precioNormal: 3000,
  distanciaM: 1200,
);

const _cafe = OfertaCercana(
  clave: 'nm:cafe molido|',
  idProducto: 'p3',
  nombre: 'Café molido 500 g',
  categoria: 'Café',
  idComercio: 'c2',
  comercio: 'Tienda Doña Rosa',
  precio: 8400,
  precioNormal: 12000,
);

/// Ofertas en memoria; filtra por categoría como la base.
class _FakeOfertas implements OfertasRepository {
  final ofertas = <OfertaCercana>[_cafe, _arroz];
  final categoriasPedidas = <String?>[];
  Object? error;

  @override
  Future<PagedResult<OfertaCercana>> ofertasCerca(
    PageRequest request, {
    String? categoria,
  }) async {
    categoriasPedidas.add(categoria);
    if (error != null) throw error!;
    final filas = ofertas
        .where((o) => categoria == null || o.categoria == categoria)
        .skip(request.from)
        .take(request.pageSize + 1)
        .toList();
    return PagedResult.fromRows(filas, request);
  }
}

PaginatedBloc<OfertaCercana> _bloc(
  TestEnv env,
  _FakeOfertas repo,
  String? categoria,
) {
  final usecase =
      GetOfertasCercaUseCase(cliente: env.clienteActivo, ofertas: repo);
  return PaginatedBloc<OfertaCercana>(
    fetchPage: (request) => usecase(request, categoria: categoria),
    errorMessageFor: mensajeDeFallo,
  );
}

/// El Home del cliente dentro del `RolShell`, con el carrito y las ofertas.
Future<(TestEnv, _FakeOfertas, ClienteBlocs)> _pumpHome(
  WidgetTester tester, {
  void Function(_FakeOfertas repo)? prepare,
}) async {
  setScreenSize(tester, 420, 1400);
  final env = TestEnv()..iniciarSesionComoCliente();
  final repo = _FakeOfertas();
  prepare?.call(repo);
  late ClienteBlocs blocs;
  await tester.pumpWidget(
    MaterialApp(
      onGenerateRoute: stubRoutes,
      home: BlocProvider<SessionBloc>(
        create: (_) => env.sessionBloc(),
        child: RolShell(
          rol: UserRole.cliente,
          profile: profileWith({UserRole.cliente}),
          crearCliente: () => blocs = env.clienteBlocs(),
          crearOfertas: (categoria) => _bloc(env, repo, categoria),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return (env, repo, blocs);
}

void main() {
  group('Reglas de la oferta', () {
    test('el descuento sale del precio normal y el de la promoción', () {
      expect(_arroz.descuentoPorcentaje, 20);
      expect(_cafe.descuentoPorcentaje, 30);
      expect(
        const OfertaCercana(
          clave: 'x',
          idProducto: 'x',
          nombre: 'x',
          categoria: 'Super',
          idComercio: 'c',
          comercio: 'c',
          precio: 100,
          precioNormal: 100,
        ).descuentoPorcentaje,
        0,
      );
    });

    test('con la ubicación guardada muestra la distancia al comercio', () {
      expect(lugarDeOferta(_arroz), 'Minimercado La Esquina · 1,2 km');
      expect(lugarDeOferta(_cafe), 'Tienda Doña Rosa');
    });

    test('solo un cliente consulta las ofertas', () async {
      final env = TestEnv()..iniciarSesionCon({UserRole.colaborador});
      final usecase = GetOfertasCercaUseCase(
          cliente: env.clienteActivo, ofertas: _FakeOfertas());

      expect(() => usecase(const PageRequest()), throwsA(isA<AuthFailure>()));
    });
  });

  group('Home del cliente', () {
    testWidgets('muestra las ofertas reales, sin las de ejemplo',
        (tester) async {
      await _pumpHome(tester);

      expect(find.text('OFERTAS CERCA DE TI'), findsOneWidget);
      expect(find.text('Café molido 500 g'), findsOneWidget);
      expect(find.text(r'$ 8.400'), findsOneWidget);
      expect(find.text(r'$ 12.000'), findsOneWidget);
      expect(find.text('-30%'), findsOneWidget);
      // Las tarjetas de la maqueta ya no están.
      expect(find.text('Piña'), findsNothing);
      expect(find.text('Mix Frutas'), findsNothing);
      expect(find.textContaining('Carulla'), findsNothing);
    });

    testWidgets('una categoría filtra las ofertas y tocarla otra vez vuelve '
        'a todas', (tester) async {
      final (_, repo, _) = await _pumpHome(tester);

      await tester.tap(find.text('Café'));
      await tester.pumpAndSettle();

      expect(repo.categoriasPedidas.last, 'Café');
      expect(find.text('OFERTAS DE CAFÉ'), findsOneWidget);
      expect(find.text('Café molido 500 g'), findsOneWidget);
      expect(find.text('Arroz blanco 500 g'), findsNothing);

      await tester.tap(find.text('Café'));
      await tester.pumpAndSettle();

      expect(repo.categoriasPedidas.last, isNull);
      expect(find.text('OFERTAS CERCA DE TI'), findsOneWidget);
    });

    testWidgets('sin ofertas lo dice', (tester) async {
      await _pumpHome(tester, prepare: (repo) => repo.ofertas.clear());

      expect(find.text('No hay ofertas vigentes cerca de ti por ahora.'),
          findsOneWidget);
    });

    testWidgets('si falla la consulta permite reintentar', (tester) async {
      final (_, repo, _) = await _pumpHome(
        tester,
        prepare: (repo) => repo.error = const AuthFailure('Sin conexión.'),
      );
      expect(find.text('Sin conexión.'), findsOneWidget);

      repo.error = null;
      await tester.tap(find.text('Reintentar'));
      await tester.pumpAndSettle();

      expect(find.text('Café molido 500 g'), findsOneWidget);
    });

    testWidgets('"Agregar" pone el producto de la oferta en el carrito',
        (tester) async {
      final (env, _, _) = await _pumpHome(tester);

      await tester.ensureVisible(
          find.byKey(const ValueKey('oferta-home-p1')));
      await tester.tap(find.descendant(
        of: find.byKey(const ValueKey('oferta-home-p1')),
        matching: find.text('Agregar'),
      ));
      await tester.pumpAndSettle();

      expect(env.cliente.carrito.lineas.map((l) => l.idProducto), ['p1']);
      expect(find.text('"Arroz blanco 500 g" se agregó al carrito'),
          findsOneWidget);
    });

    testWidgets('tocar una oferta abre el detalle de precios', (tester) async {
      await _pumpHome(tester);

      await tester.tap(find.text('Café molido 500 g'));
      await tester.pumpAndSettle();

      expect(find.text('DETALLE PRODUCTO'), findsOneWidget);
    });

    testWidgets('la pestaña Ofertas y "Ver todas" abren la pantalla Ofertas',
        (tester) async {
      await _pumpHome(tester);

      await tester.tap(find.text('Ofertas'));
      await tester.pumpAndSettle();
      expect(find.text('OFERTAS'), findsOneWidget);
      expect(find.text('Pantalla aún no disponible'), findsNothing);

      Navigator.of(tester.element(find.text('OFERTAS'))).pop();
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Ver todas  ›'));
      await tester.tap(find.text('Ver todas  ›'));
      await tester.pumpAndSettle();
      expect(find.text('OFERTAS'), findsOneWidget);
    });

    testWidgets('el banner ya no nombra cadenas', (tester) async {
      await _pumpHome(tester);

      expect(
          find.text(
              'Encuentra el mejor precio entre los comercios de SmartCart.'),
          findsOneWidget);
    });
  });

  group('Pantalla Ofertas', () {
    Future<_FakeOfertas> pumpPagina(WidgetTester tester,
        {double ancho = 420}) async {
      setScreenSize(tester, ancho, 1000);
      final env = TestEnv()..iniciarSesionComoCliente();
      final repo = _FakeOfertas();
      await tester.pumpWidget(MaterialApp(
        onGenerateRoute: stubRoutes,
        home: OfertasPage(
          crearLista: (categoria) => _bloc(env, repo, categoria),
        ),
      ));
      await tester.pumpAndSettle();
      return repo;
    }

    testWidgets('lista las ofertas con su precio, descuento y lugar',
        (tester) async {
      await pumpPagina(tester);

      expect(find.text('Ofertas'), findsOneWidget);
      expect(find.text('Café molido 500 g'), findsOneWidget);
      expect(find.text('Arroz blanco 500 g'), findsOneWidget);
      expect(find.text('-20%'), findsOneWidget);
      expect(find.text('Minimercado La Esquina · 1,2 km'), findsOneWidget);
    });

    testWidgets('el filtro por categoría pide de nuevo las ofertas',
        (tester) async {
      final repo = await pumpPagina(tester);

      await tester.tap(find.text('Super'));
      await tester.pumpAndSettle();

      expect(repo.categoriasPedidas.last, 'Super');
      expect(find.text('Arroz blanco 500 g'), findsOneWidget);
      expect(find.text('Café molido 500 g'), findsNothing);

      // La fila de categorías se desplaza de lado.
      await tester.drag(find.text('Todas'), const Offset(-500, 0));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Panadería'));
      await tester.pumpAndSettle();
      expect(find.text('No hay ofertas de Panadería cerca de ti por ahora.'),
          findsOneWidget);
    });

    testWidgets('tocar una oferta abre el detalle de precios', (tester) async {
      await pumpPagina(tester);

      await tester.tap(find.text('Arroz blanco 500 g'));
      await tester.pumpAndSettle();

      expect(find.text('DETALLE PRODUCTO'), findsOneWidget);
    });

    testWidgets('en 320 px no hay desbordes', (tester) async {
      await pumpPagina(tester, ancho: 320);

      expect(tester.takeException(), isNull);
    });
  });
}
