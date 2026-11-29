import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartcart/features/cliente/presentation/cliente_blocs.dart';
import 'package:smartcart/features/comercio/domain/entities/comercio.dart';
import 'package:smartcart/features/orders/domain/entities/estado_orden.dart';
import 'package:smartcart/features/orders/domain/entities/orden.dart';
import 'package:smartcart/features/orders/domain/entities/plan_compra.dart';
import 'package:smartcart/features/orders/domain/entities/tipo_entrega.dart';
import 'package:smartcart/features/orders/presentation/bloc/confirmar_compra_bloc.dart';
import 'package:smartcart/features/orders/presentation/pages/confirmar_compra_page.dart';
import 'package:smartcart/features/seguimiento/presentation/bloc/detalle_orden_bloc.dart';
import 'package:smartcart/features/seguimiento/presentation/pages/detalle_orden_page.dart';

import '../support/fakes.dart';
import '../support/fakes_cliente.dart';
import '../support/fakes_ordenes.dart';
import '../support/fakes_seguimiento.dart';
import '../support/pump_helpers.dart';

// Domicilio contraentrega: la base lo calcula desde la ubicación guardada
// del cliente al confirmar la compra, queda en la orden y se paga al
// recibir. Es lo que gana el repartidor (HU-22).

PlanCompra _plan() => const PlanCompra([
      GrupoCompra(
        idComercio: 'c1',
        establecimiento: 'Minimercado La Esquina',
        servicio: ServicioComercio.ambos,
        domicilio: 4200,
        lineas: [LineaCompra(nombre: 'Arroz', cantidad: 2, precioUnitario: 3000)],
      ),
      GrupoCompra(
        idComercio: 'c2',
        establecimiento: 'Tienda Doña Rosa',
        servicio: ServicioComercio.recogida,
        lineas: [LineaCompra(nombre: 'Café', cantidad: 1, precioUnitario: 12000)],
      ),
    ]);

Future<ConfirmarCompraState> _hasta(
  ConfirmarCompraBloc bloc,
  bool Function(ConfirmarCompraState s) condicion,
) =>
    bloc.stream.firstWhere(condicion);

Future<(TestEnv, ConfirmarCompraBloc)> _pumpConfirmar(
  WidgetTester tester, {
  void Function(TestEnv env)? prepare,
}) async {
  setScreenSize(tester, 420, 1400);
  final env = TestEnv()..iniciarSesionComoClienteConCompras();
  env.llenarCarrito({'p1': 2, 'p2': 1});
  prepare?.call(env);
  final ClienteBlocs blocs = env.clienteBlocs();
  final bloc = env.confirmarCompraBloc()..add(ConfirmarCompraStarted());
  addTearDown(() async {
    await blocs.cerrar();
    await bloc.close();
  });
  await tester.pumpWidget(
    MaterialApp(
      onGenerateRoute: stubRoutes,
      home: MultiBlocProvider(
        providers: [
          BlocProvider.value(value: blocs.carrito),
          BlocProvider.value(value: blocs.favoritos),
          BlocProvider.value(value: bloc),
        ],
        child: const ConfirmarCompraPage(),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return (env, bloc);
}

void main() {
  group('Reglas del domicilio', () {
    test('solo suma el domicilio de los comercios con entrega elegida', () {
      final plan = _plan();
      const soloRecogida = {
        'c1': EleccionEntrega.recogida,
        'c2': EleccionEntrega.recogida,
      };
      const conEntrega = {
        'c1': EleccionEntrega(tipo: TipoEntrega.entrega),
        'c2': EleccionEntrega.recogida,
      };

      expect(plan.total, 18000);
      expect(plan.domicilios(soloRecogida), 0);
      expect(plan.totalAPagar(soloRecogida), 18000);
      expect(plan.domicilios(conEntrega), 4200);
      expect(plan.totalAPagar(conEntrega), 22200);
    });

    test('un domicilio que aún no se conoce no suma', () {
      const plan = PlanCompra([
        GrupoCompra(
          idComercio: 'c1',
          establecimiento: 'Minimercado La Esquina',
          servicio: ServicioComercio.ambos,
          lineas: [LineaCompra(nombre: 'Arroz', cantidad: 1, precioUnitario: 3000)],
        ),
      ]);

      expect(
        plan.totalAPagar(const {'c1': EleccionEntrega(tipo: TipoEntrega.entrega)}),
        3000,
      );
    });

    test('la orden y el comprobante cobran productos más domicilio', () {
      const entrega = OrdenGenerada(
        id: 'o1',
        numero: 1,
        idComercio: 'c1',
        comercio: 'Minimercado La Esquina',
        tipoEntrega: TipoEntrega.entrega,
        total: 6000,
        domicilio: 4200,
      );
      const recogida = OrdenGenerada(
        id: 'o2',
        numero: 2,
        idComercio: 'c2',
        comercio: 'Tienda Doña Rosa',
        tipoEntrega: TipoEntrega.recogida,
        total: 12000,
      );
      const comprobante = ComprobanteCompra(ordenes: [entrega, recogida]);

      expect(entrega.totalAPagar, 10200);
      expect(entrega.conLineas(const []).domicilio, 4200);
      expect(recogida.totalAPagar, 12000);
      expect(comprobante.total, 18000);
      expect(comprobante.totalAPagar, 22200);
      expect(
        Orden(
          id: 'o1',
          numero: 1,
          comercio: 'La Esquina',
          estado: EstadoOrden.generada,
          tipoEntrega: TipoEntrega.entrega,
          total: 6000,
          domicilio: 4200,
          creadoEn: DateTime(2026, 11, 29),
        ).totalAPagar,
        10200,
      );
    });
  });

  group('Confirmar compra con domicilio', () {
    testWidgets('al elegir entrega muestra el domicilio y lo suma al total',
        (tester) async {
      await _pumpConfirmar(tester, prepare: (env) {
        env.guardarUbicacionDelCliente(direccion: 'Calle 5 # 38-20, Cali');
        env.ordenes.compras.domicilios['c1'] = 4200;
      });
      // Arroz 2 × 3000 + leche 4500 = 10500.
      expect(find.text(r'$ 10.500'), findsWidgets);
      expect(find.textContaining('Domicilio'), findsNothing);

      await tester.tap(find.text(TipoEntrega.entrega.label));
      await tester.pumpAndSettle();

      expect(find.text(r'Domicilio $ 4.200 · lo pagas al recibir'),
          findsOneWidget);
      expect(find.text(r'Productos $ 10.500 + domicilio $ 4.200'),
          findsOneWidget);
      expect(find.text(r'$ 14.700'), findsOneWidget);
    });

    testWidgets('sin ubicación guardada avisa que el domicilio se calcula '
        'después', (tester) async {
      await _pumpConfirmar(tester);

      await tester.tap(find.text(TipoEntrega.entrega.label));
      await tester.pumpAndSettle();

      expect(find.text('El domicilio se calcula cuando guardes tu ubicación.'),
          findsOneWidget);
      expect(find.text('Configurar ubicación'), findsOneWidget);
    });

    test('al volver del mapa con la ubicación se vuelve a pedir el domicilio '
        'sin perder lo elegido', () async {
      final env = TestEnv()..iniciarSesionComoClienteConCompras();
      env.llenarCarrito({'p1': 1});
      final bloc = env.confirmarCompraBloc()..add(ConfirmarCompraStarted());
      var state =
          await _hasta(bloc, (s) => s.status == ConfirmarCompraStatus.listo);
      expect(state.plan!.registrados.single.domicilio, isNull);

      bloc.add(EntregaElegida('c1', TipoEntrega.entrega));
      await _hasta(bloc, (s) => s.elecciones['c1']?.tipo == TipoEntrega.entrega);

      // El cliente guardó su ubicación en el mapa (HU-19).
      env.guardarUbicacionDelCliente();
      env.ordenes.compras.domicilios['c1'] = 3800;
      bloc.add(UbicacionRecargada());
      state = await _hasta(bloc, (s) => s.ubicacion != null);

      expect(state.plan!.registrados.single.domicilio, 3800);
      expect(state.elecciones['c1']!.tipo, TipoEntrega.entrega);
      expect(state.plan!.totalAPagar(state.elecciones), 3000 + 3800);
      expect(env.ordenes.compras.previsualizarCalls, 2);
      await bloc.close();
    });

    test('la orden con entrega llega con el domicilio; la recogida no',
        () async {
      final env = TestEnv()..iniciarSesionComoClienteConCompras();
      env.llenarCarrito({'p1': 1, 'p3': 1});
      env.guardarUbicacionDelCliente();
      env.ordenes.compras.domicilios.addAll({'c1': 4200, 'c2': 9999});
      final bloc = env.confirmarCompraBloc()..add(ConfirmarCompraStarted());
      await _hasta(bloc, (s) => s.status == ConfirmarCompraStatus.listo);
      bloc.add(EntregaElegida('c1', TipoEntrega.entrega));
      await _hasta(bloc, (s) => s.elecciones['c1']?.tipo == TipoEntrega.entrega);

      bloc.add(CompraConfirmada());
      final state =
          await _hasta(bloc, (s) => s.status == ConfirmarCompraStatus.exito);

      final ordenes = state.comprobante!.ordenes;
      expect(ordenes.firstWhere((o) => o.idComercio == 'c1').domicilio, 4200);
      // Doña Rosa solo ofrece recogida: no tiene domicilio.
      expect(ordenes.firstWhere((o) => o.idComercio == 'c2').domicilio, isNull);
      expect(state.comprobante!.totalAPagar, 3000 + 12000 + 4200);
      await bloc.close();
    });
  });

  testWidgets('el detalle de la orden muestra el domicilio y el total a pagar',
      (tester) async {
    setScreenSize(tester, 420, 1800);
    final orden = Orden(
      id: 'o106',
      numero: 106,
      comercio: 'Minimercado La Esquina',
      estado: EstadoOrden.listaParaRecoger,
      tipoEntrega: TipoEntrega.entrega,
      total: 17100,
      domicilio: 4000,
      creadoEn: DateTime(2026, 11, 28, 9, 15),
      productos: 4,
    );
    final env = TestEnv()..iniciarSesionComoClienteConOrdenes([orden]);
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider(
          create: (_) =>
              env.detalleOrdenBloc(orden.id)..add(DetalleOrdenStarted()),
          child: DetalleOrdenPage(ahora: () => ahoraSeguimiento),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Total pagado'), 200);
    expect(find.text('Domicilio (se paga al recibir)'), findsOneWidget);
    expect(find.text(r'$ 4.000'), findsOneWidget);
    expect(find.text(r'$ 21.100'), findsOneWidget);
  });
}
