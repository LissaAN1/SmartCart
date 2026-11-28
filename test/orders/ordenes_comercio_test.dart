import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:smartcart/core/domain/approval_status.dart';
import 'package:smartcart/core/domain/user_role.dart';
import 'package:smartcart/core/pagination/paged_result.dart';
import 'package:smartcart/features/auth/domain/failures/auth_failure.dart';
import 'package:smartcart/features/orders/data/source/supabase_ordenes_comercio_data_source.dart';
import 'package:smartcart/features/orders/domain/entities/estado_orden.dart';
import 'package:smartcart/features/orders/domain/entities/tipo_entrega.dart';
import 'package:smartcart/features/orders/domain/transiciones_orden.dart';
import 'package:smartcart/features/orders/presentation/bloc/orden_comercio_bloc.dart';
import 'package:smartcart/features/orders/presentation/bloc/resumen_ordenes_bloc.dart';

import '../support/fakes.dart';
import '../support/fakes_ordenes_comercio.dart';

/// Los únicos cambios que el comercio puede hacer. Todo lo demás está
/// prohibido.
const _permitidas = {
  TipoEntrega.recogida: {
    (EstadoOrden.generada, EstadoOrden.aceptada),
    (EstadoOrden.generada, EstadoOrden.rechazada),
    (EstadoOrden.aceptada, EstadoOrden.enPreparacion),
    (EstadoOrden.enPreparacion, EstadoOrden.listaParaRecoger),
    (EstadoOrden.listaParaRecoger, EstadoOrden.recogida),
  },
  TipoEntrega.entrega: {
    (EstadoOrden.generada, EstadoOrden.aceptada),
    (EstadoOrden.generada, EstadoOrden.rechazada),
    (EstadoOrden.aceptada, EstadoOrden.enPreparacion),
    (EstadoOrden.enPreparacion, EstadoOrden.listaParaRecoger),
  },
};

void main() {
  group('TransicionesOrden', () {
    // Una prueba por cada combinación de tipo, estado de partida y destino.
    for (final tipo in TipoEntrega.values) {
      for (final desde in EstadoOrden.values) {
        for (final hacia in EstadoOrden.values) {
          final permitida = _permitidas[tipo]!.contains((desde, hacia));
          test(
              '${tipo.dbName}: ${desde.dbName} → ${hacia.dbName} '
              '${permitida ? 'permitida' : 'no permitida'}', () {
            expect(TransicionesOrden.permitida(desde, hacia, tipo), permitida);
          });
        }
      }
    }

    test('el repartidor se encarga después de "lista para recoger"', () {
      expect(
          TransicionesOrden.siguiente(
              EstadoOrden.listaParaRecoger, TipoEntrega.entrega),
          isNull);
      expect(
          TransicionesOrden.siguiente(
              EstadoOrden.listaParaRecoger, TipoEntrega.recogida),
          EstadoOrden.recogida);
    });

    test('solo se rechaza una orden recién generada', () {
      for (final estado in EstadoOrden.values) {
        expect(TransicionesOrden.puedeRechazar(estado),
            estado == EstadoOrden.generada);
      }
    });
  });

  group('fila de ordenes_de_mi_comercio', () {
    test('convierte la orden y sus productos', () {
      final orden = SupabaseOrdenesComercioDataSource.ordenDesdeFila({
        'id_orden': 'abc',
        'numero': 1043,
        'cliente': 'Ana',
        'estado': 'en_preparacion',
        'tipo_entrega': 'entrega',
        'total': 13000,
        'creado_en': '2026-11-28T14:00:00Z',
        'productos': [
          {
            'nombre': 'Café',
            'marca': null,
            'cantidad': 2,
            'precio_unitario': 6500,
          },
        ],
      });

      expect(orden.numero, 1043);
      expect(orden.estado, EstadoOrden.enPreparacion);
      expect(orden.tipoEntrega, TipoEntrega.entrega);
      expect(orden.unidades, 2);
      expect(orden.productos.single.subtotal, 13000);
      expect(orden.creadoEn.isUtc, isFalse);
    });
  });

  group('casos de uso', () {
    late TestEnv env;

    setUp(() => env = TestEnv()..iniciarSesionComoComercioAprobado());

    test('escenario 1: aceptar y luego marcar en preparación', () async {
      env.ordenesComercio.lista.add(ordenComercio());

      final aceptada = await env.cambiarEstadoOrden(
          env.ordenesComercio.lista.single, EstadoOrden.aceptada);
      final preparando = await env.cambiarEstadoOrden(
          aceptada, EstadoOrden.enPreparacion);

      expect(preparando.estado, EstadoOrden.enPreparacion);
      expect(env.ordenesComercio.lista.single.estado,
          EstadoOrden.enPreparacion);
    });

    test('escenario 3: un estado no permitido no llega a la base', () async {
      await expectLater(
        env.cambiarEstadoOrden(ordenComercio(), EstadoOrden.listaParaRecoger),
        throwsA(isA<AuthFailure>().having(
            (f) => f.message, 'mensaje', contains('no puede pasar'))),
      );
      expect(env.ordenesComercio.cambios, isEmpty);
    });

    test('un comercio pendiente o una cuenta sin comercio no gestiona órdenes',
        () async {
      env.comercios.stored = comercioConEstado(ApprovalStatus.pendiente);
      await expectLater(
        env.cambiarEstadoOrden(ordenComercio(), EstadoOrden.aceptada),
        throwsA(isA<AuthFailure>()),
      );
      await expectLater(env.getOrdenesComercio(const PageRequest()),
          throwsA(isA<AuthFailure>()));

      env.iniciarSesionCon({UserRole.cliente});
      env.comercios.stored = null;
      await expectLater(env.getResumenOrdenes(), throwsA(isA<AuthFailure>()));
      expect(env.ordenesComercio.cambios, isEmpty);
      expect(env.ordenesComercio.consultasTotales, 0);
    });

    test('totales del Home: ventas de lo completado, pedidos sin terminar y '
        'las 3 órdenes recientes', () async {
      env.ordenesComercio.lista.addAll([
        ordenComercio(id: 'a', total: 5000),
        ordenComercio(
            id: 'b', estado: EstadoOrden.enPreparacion, total: 7000),
        ordenComercio(id: 'c', estado: EstadoOrden.recogida, total: 20000),
        ordenComercio(id: 'd', estado: EstadoOrden.entregada, total: 1000),
        ordenComercio(id: 'e', estado: EstadoOrden.rechazada, total: 9000),
      ]);

      final resumen = await env.getResumenOrdenes();

      expect(resumen.totales.ventasHoy, 21000);
      expect(resumen.totales.pedidosActivos, 2);
      expect(resumen.recientes.map((o) => o.id), ['a', 'b', 'c']);
    });

    test('la lista se carga por páginas', () async {
      env.ordenesComercio.lista.addAll(
          [for (var i = 0; i < 25; i++) ordenComercio(id: 'o$i')]);

      final primera = await env.getOrdenesComercio(const PageRequest());
      final segunda =
          await env.getOrdenesComercio(const PageRequest().next);

      expect(primera.items, hasLength(20));
      expect(primera.hasMore, isTrue);
      expect(segunda.items, hasLength(5));
      expect(segunda.hasMore, isFalse);
    });
  });

  group('OrdenComercioBloc', () {
    late TestEnv env;

    setUp(() => env = TestEnv()..iniciarSesionComoComercioAprobado());

    test('cambia el estado y avisa', () async {
      env.ordenesComercio.lista.add(ordenComercio());
      final bloc = env.ordenComercioBloc(ordenComercio());
      addTearDown(bloc.close);

      bloc.add(EstadoOrdenSolicitado(EstadoOrden.aceptada));
      final s = await bloc.stream.firstWhere((s) => s.aviso != null);

      expect(s.orden.estado, EstadoOrden.aceptada);
      expect(s.guardando, isFalse);
      expect(s.aviso!.esError, isFalse);
      expect(s.aviso!.texto, contains('Avisamos al cliente'));
    });

    test('si la base lo rechaza conserva el estado y muestra el motivo',
        () async {
      env.ordenesComercio.cambiarError = const AuthFailure(
          'Ese cambio de estado no está permitido.');
      final bloc = env.ordenComercioBloc(ordenComercio());
      addTearDown(bloc.close);

      bloc.add(EstadoOrdenSolicitado(EstadoOrden.aceptada));
      final s = await bloc.stream.firstWhere((s) => s.aviso != null);

      expect(s.orden.estado, EstadoOrden.generada);
      expect(s.aviso!.esError, isTrue);
      expect(s.aviso!.texto, contains('no está permitido'));
    });

    test('un segundo toque mientras guarda no envía otro cambio', () async {
      env.ordenesComercio.lista.add(ordenComercio());
      final espera = Completer<void>();
      env.ordenesComercio.gate = espera;
      final bloc = env.ordenComercioBloc(ordenComercio());
      addTearDown(bloc.close);

      bloc
        ..add(EstadoOrdenSolicitado(EstadoOrden.aceptada))
        ..add(EstadoOrdenSolicitado(EstadoOrden.aceptada));
      await Future<void>.delayed(Duration.zero);
      espera.complete();
      await bloc.stream.firstWhere((s) => s.aviso != null);

      expect(env.ordenesComercio.cambios, hasLength(1));
    });
  });

  group('ResumenOrdenesBloc', () {
    late TestEnv env;
    late ResumenOrdenesBloc bloc;

    Future<ResumenOrdenesState> hasta(ResumenOrdenesStatus s) =>
        bloc.stream.firstWhere((e) => e.status == s);

    setUp(() {
      env = TestEnv()..iniciarSesionComoComercioAprobado();
      env.ordenesComercio.lista.add(ordenComercio());
      bloc = env.resumenOrdenesBloc();
    });

    tearDown(() => bloc.close());

    test('carga y al volver a consultar conserva lo anterior', () async {
      bloc.add(ResumenOrdenesSolicitado());
      await hasta(ResumenOrdenesStatus.listo);

      final cargando = hasta(ResumenOrdenesStatus.cargando);
      bloc.add(ResumenOrdenesSolicitado());

      expect((await cargando).resumen!.totales.pedidosActivos, 1);
      await hasta(ResumenOrdenesStatus.listo);
    });

    test('si falla muestra el mensaje y se puede reintentar', () async {
      env.ordenesComercio.totalesError = const AuthFailure('Sin conexión.');

      bloc.add(ResumenOrdenesSolicitado());
      final fallo = await hasta(ResumenOrdenesStatus.fallido);
      expect(fallo.errorMessage, 'Sin conexión.');
      expect(fallo.resumen, isNull);

      env.ordenesComercio.totalesError = null;
      bloc.add(ResumenOrdenesSolicitado());
      await hasta(ResumenOrdenesStatus.listo);
    });
  });
}
