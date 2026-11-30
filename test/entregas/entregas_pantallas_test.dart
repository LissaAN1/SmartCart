import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartcart/core/domain/approval_status.dart';
import 'package:smartcart/core/domain/user_role.dart';
import 'package:smartcart/core/routes/app_routes.dart';
import 'package:smartcart/core/ui/roles/roles_ui.dart';
import 'package:smartcart/features/auth/domain/entities/app_user.dart';
import 'package:smartcart/features/entregas/domain/entregas_reglas.dart';
import 'package:smartcart/features/entregas/presentation/bloc/ruta_entrega_bloc.dart';
import 'package:smartcart/features/entregas/presentation/pages/ruta_entrega_page.dart';
import 'package:smartcart/features/entregas/presentation/repartidor_blocs.dart';
import 'package:smartcart/features/home/presentation/pages/role_shell.dart';
import 'package:smartcart/features/orders/domain/entities/estado_orden.dart';
import 'package:smartcart/features/orders/domain/entities/tipo_entrega.dart';
import 'package:smartcart/features/repartidor/presentation/bloc/disponibilidad_bloc.dart';
import 'package:smartcart/features/seguimiento/domain/entities/detalle_orden.dart';
import 'package:smartcart/features/seguimiento/presentation/bloc/detalle_orden_bloc.dart';
import 'package:smartcart/features/seguimiento/presentation/pages/detalle_orden_page.dart';
import 'package:smartcart/features/session/ui/bloc/session_bloc.dart';
import 'package:smartcart/features/ubicacion/presentation/widgets/mapa_establecimientos.dart';

import '../support/fakes.dart';
import '../support/fakes_entregas.dart';
import '../support/fakes_seguimiento.dart';
import '../support/pump_helpers.dart';

/// Lo que se marcó con "Llamar".
final _llamadas = <String>[];

Future<void> _llamar(String numero) async => _llamadas.add(numero);

/// Monta el Home del repartidor aprobado como lo arma `AppRouter`, con la
/// ruta de la entrega.
Future<EntornoEntregas> _pumpRepartidor(
  WidgetTester tester, {
  bool disponible = true,
  double ancho = 420,
  void Function(EntornoEntregas e)? preparar,
}) async {
  setScreenSize(tester, ancho, 1400);
  final env = TestEnv();
  env.auth.current = const AppUser(id: 'r1', email: 'andres@correo.com');
  final e = EntornoEntregas();
  e.repo.solicitudesLibres = [
    solicitudDePrueba(),
    solicitudDePrueba(
      id: 'o4031',
      numero: 4031,
      comercio: 'Panadería La Estancia',
      distanciaM: 3400,
      tarifa: 5700,
    ),
  ];
  preparar?.call(e);
  final perfil = profileWith(
    {UserRole.repartidor},
    courierStatus: ApprovalStatus.aprobado,
    courierAvailable: disponible,
  );
  await tester.pumpWidget(
    MaterialApp(
      onGenerateRoute: (settings) {
        if (settings.name == AppRoutes.rutaEntrega) {
          return MaterialPageRoute<void>(
            settings: settings,
            builder: (_) => BlocProvider(
              create: (_) => e.rutaBloc()..add(RutaIniciada()),
              child: RutaEntregaPage(
                ahora: () => ahoraEntregas,
                llamar: _llamar,
              ),
            ),
          );
        }
        return stubRoutes(settings);
      },
      home: MultiBlocProvider(
        providers: [
          BlocProvider<SessionBloc>(create: (_) => env.sessionBloc()),
          BlocProvider<DisponibilidadBloc>(
            create: (_) => env.disponibilidadBloc(inicial: disponible),
          ),
        ],
        child: RolShell(
          rol: UserRole.repartidor,
          profile: perfil,
          crearRepartidor: () => RepartidorBlocs(
            panel: e.panelBloc(),
            solicitudes: e.solicitudesBloc(),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return e;
}

void main() {
  setUpAll(() => MapaEstablecimientos.cargarTeselas = false);
  tearDownAll(() => MapaEstablecimientos.cargarTeselas = true);
  setUp(_llamadas.clear);

  group('HU-22 · Panel del Mensajero', () {
    testWidgets('muestra el resumen de hoy y los pedidos disponibles reales',
        (tester) async {
      await _pumpRepartidor(tester);

      expect(find.text('Panel del Mensajero'), findsOneWidget);
      expect(find.text('Estás en línea'), findsOneWidget);
      expect(find.text('4.9'), findsOneWidget);
      expect(find.text('18.0 km'), findsOneWidget);
      expect(find.text('PROPINAS HOY', skipOffstage: false), findsOneWidget);
      expect(find.text('PUNTOS SMART', skipOffstage: false), findsOneWidget);
      expect(find.text('60', skipOffstage: false), findsOneWidget);
      expect(find.text('2 cerca'), findsOneWidget);
      expect(find.text('Mercado Local Centro'), findsOneWidget);
      expect(find.text('ORDEN #SC-4029'), findsOneWidget);
      expect(find.text(r'$ 4.000'), findsOneWidget);
      // El domicilio que pagará el cliente al recibir (HU-20).
      expect(find.text('DOMICILIO'), findsNWidgets(2));
      expect(find.text('1.2 km'), findsOneWidget);
      expect(find.text('4 min'), findsOneWidget);
      expect(find.text('Panadería La Estancia'), findsOneWidget);
      expect(find.text('Aceptar Pedido'), findsNWidgets(2));
    });

    testWidgets('desconectado no ve pedidos; al activarse aparecen',
        (tester) async {
      await _pumpRepartidor(tester, disponible: false);

      expect(find.text(EntregasReglas.sinDisponibilidad), findsOneWidget);
      expect(find.text('Aceptar Pedido'), findsNothing);

      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();

      expect(find.text('Estás en línea'), findsOneWidget);
      expect(find.text('Aceptar Pedido'), findsNWidgets(2));
    });

    testWidgets('sin pedidos muestra el mensaje', (tester) async {
      await _pumpRepartidor(tester,
          preparar: (e) => e.repo.solicitudesLibres = []);

      expect(find.text(EntregasReglas.sinSolicitudes), findsOneWidget);
    });

    testWidgets('escenario 1: aceptar asigna el pedido y abre la ruta',
        (tester) async {
      final e = await _pumpRepartidor(tester);

      await tester.tap(find.text('Aceptar Pedido').first);
      await tester.pumpAndSettle();

      expect(e.repo.aceptarCalls, 1);
      expect(find.text('Ruta en curso'), findsOneWidget);
      expect(find.text('Estado del viaje'), findsOneWidget);
      expect(find.text('Chat con el cliente'), findsOneWidget);
      expect(find.text('RECOGIDA · SC-4029'), findsOneWidget);
      expect(find.text('ENTREGA · SC-4029'), findsOneWidget);
      expect(find.text('Confirmar recogida'), findsOneWidget);

      // Al volver, el Home muestra la entrega en curso y no ofrece otras.
      await tester.tap(find.byType(BotonAtras));
      await tester.pumpAndSettle();
      expect(find.textContaining('ENTREGA EN CURSO'), findsOneWidget);
      expect(find.text('Aceptar Pedido'), findsNothing);
    });

    testWidgets('escenario 2: si otro la tomó, avisa y la quita de la lista',
        (tester) async {
      final e = await _pumpRepartidor(tester);
      e.repo.tomadasPorOtro.add('o4029');

      await tester.tap(find.text('Aceptar Pedido').first);
      await tester.pump();
      await tester.pump();

      expect(find.text(EntregasReglas.yaNoDisponible), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.text('Ruta en curso'), findsNothing);
      expect(find.text('Mercado Local Centro'), findsNothing);
      expect(find.text('Panadería La Estancia'), findsOneWidget);
    });

    testWidgets('la pestaña Ruta sin entrega en curso lo dice', (tester) async {
      await _pumpRepartidor(tester);

      await tester.tap(find.text('Ruta'));
      await tester.pumpAndSettle();

      expect(find.text(EntregasReglas.sinEntregaEnCurso), findsOneWidget);
    });

    testWidgets('en 320 px no hay desbordes', (tester) async {
      await _pumpRepartidor(tester, ancho: 320);

      expect(tester.takeException(), isNull);
      expect(find.text('Mercado Local Centro'), findsOneWidget);
    });
  });

  group('HU-22 · Ruta en curso y Confirmar Entrega', () {
    testWidgets('escenario 3: recoger, entregar con el código y terminar',
        (tester) async {
      final e = await _pumpRepartidor(
        tester,
        preparar: (e) => e.repo.actual = entregaDePrueba(),
      );
      expect(find.textContaining('ENTREGA EN CURSO'), findsOneWidget);

      await tester.tap(find.textContaining('ENTREGA EN CURSO'));
      await tester.pumpAndSettle();
      expect(find.text('Confirmar recogida'), findsOneWidget);

      // Recoger: la orden pasa a "En camino".
      await tester.tap(find.byKey(const Key('boton-ruta')));
      await tester.pumpAndSettle();
      expect(e.repo.actual?.estado, EstadoOrden.enCamino);
      expect(find.text('Confirmar entrega'), findsOneWidget);
      expect(find.text('Recogido · 9:30 AM'), findsOneWidget);
      // Contraentrega: los productos ($ 17.100) más el domicilio ($ 4.000).
      expect(find.textContaining(r'Cobrar al cliente $ 21.100'), findsOneWidget);
      // El aviso de la recogida se va solo y deja libre el botón.
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      // Confirmar Entrega: el botón espera los 4 dígitos.
      await tester.tap(find.byKey(const Key('boton-ruta')));
      await tester.pumpAndSettle();
      expect(find.text('Confirmar Entrega'), findsOneWidget);
      expect(find.text('#SC-4029'), findsOneWidget);
      expect(find.text('Camila R.'), findsOneWidget);

      await tester.enterText(find.byKey(const Key('campo-codigo')), '11');
      await tester.pump();
      await tester.tap(find.byKey(const Key('boton-finalizar')));
      await tester.pumpAndSettle();
      expect(e.repo.entregarCalls, 0);

      // Código equivocado.
      await tester.enterText(find.byKey(const Key('campo-codigo')), '1111');
      await tester.pump();
      await tester.tap(find.byKey(const Key('boton-finalizar')));
      await tester.pumpAndSettle();
      expect(find.textContaining('no coincide'), findsOneWidget);

      // Código correcto: "¡Entrega completada!".
      await tester.enterText(find.byKey(const Key('campo-codigo')), '4821');
      await tester.pump();
      await tester.tap(find.byKey(const Key('boton-finalizar')));
      await tester.pumpAndSettle();
      expect(find.text('¡Entrega completada!'), findsOneWidget);
      expect(find.text('+15 Puntos Smart'), findsOneWidget);
      expect(find.text(r'$ 4.000 COP'), findsOneWidget);
      expect(find.text('24 min'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Cobrado al cliente'), 200);
      expect(find.text('Domicilio (tu ganancia)'), findsOneWidget);
      expect(find.text(r'$ 21.100'), findsOneWidget);

      // Volver al inicio: el resumen ya cuenta la entrega.
      await tester.scrollUntilVisible(find.text('Volver al inicio'), 200);
      await tester.tap(find.text('Volver al inicio'));
      await tester.pumpAndSettle();
      expect(find.text('Panel del Mensajero'), findsOneWidget);
      expect(find.text('5'), findsOneWidget);
      expect(find.textContaining('ENTREGA EN CURSO'), findsNothing);
    });

    testWidgets('Llamar marca el teléfono del comercio', (tester) async {
      await _pumpRepartidor(
        tester,
        preparar: (e) => e.repo.actual = entregaDePrueba(),
      );
      await tester.tap(find.text('Ruta'));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
          find.text('Llamar · 3001234567'), 200);
      await tester.tap(find.text('Llamar · 3001234567'));
      await tester.pump();

      expect(_llamadas, ['3001234567']);
    });

    testWidgets('en 320 px la ruta y la confirmación no se desbordan',
        (tester) async {
      await _pumpRepartidor(
        tester,
        ancho: 320,
        preparar: (e) =>
            e.repo.actual = entregaDePrueba(estado: EstadoOrden.enCamino),
      );
      await tester.tap(find.text('Ruta'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Confirmar entrega'), findsOneWidget);

      await tester.tap(find.byKey(const Key('boton-ruta')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Código de Verificación'), findsOneWidget);
    });
  });

  group('HU-22 · el cliente ve el código', () {
    testWidgets('con la entrega en camino, el detalle muestra el código',
        (tester) async {
      setScreenSize(tester, 420, 1800);
      final orden = ordenSeguimiento(
        estado: EstadoOrden.enCamino,
        tipo: TipoEntrega.entrega,
        tieneRepartidor: true,
      );
      final env = TestEnv()..iniciarSesionComoClienteConOrdenes([orden]);
      final base = env.seg.seguimiento.detalles[orden.id]!;
      env.seg.seguimiento.detalles[orden.id] = DetalleOrden(
        orden: base.orden,
        comercioDireccion: base.comercioDireccion,
        comercioCiudad: base.comercioCiudad,
        direccionEntrega: base.direccionEntrega,
        items: base.items,
        historial: base.historial,
        codigoEntrega: '4821',
      );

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

      expect(find.text('CÓDIGO PARA EL REPARTIDOR'), findsOneWidget);
      expect(find.byKey(const Key('codigo-entrega')), findsOneWidget);
      expect(find.text('4821'), findsOneWidget);
      expect(find.text('Chat con el repartidor', skipOffstage: false),
          findsOneWidget);
      expect(find.textContaining('Dale este código al repartidor'),
          findsOneWidget);
    });
  });
}
