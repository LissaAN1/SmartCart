import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:smartcart/core/pagination/paged_result.dart';
import 'package:smartcart/core/pagination/paginated_bloc.dart';
import 'package:smartcart/features/auth/domain/failures/auth_failure.dart';
import 'package:smartcart/features/entregas/domain/entregas_reglas.dart';
import 'package:smartcart/features/entregas/presentation/bloc/panel_repartidor_bloc.dart';
import 'package:smartcart/features/entregas/presentation/bloc/ruta_entrega_bloc.dart';
import 'package:smartcart/features/orders/domain/entities/estado_orden.dart';

import '../support/fakes_entregas.dart';

void main() {
  group('HU-22 · reglas', () {
    test('la distancia se muestra en metros o kilómetros', () {
      expect(EntregasReglas.distancia(850), '850 m');
      expect(EntregasReglas.distancia(1200), '1.2 km');
      expect(EntregasReglas.distancia(null), '—');
    });

    test('los minutos se estiman a 20 km/h y nunca son cero', () {
      expect(EntregasReglas.minutos(1000), 3);
      expect(EntregasReglas.minutos(10), 1);
      expect(EntregasReglas.tiempo(4000), '12 min');
      expect(EntregasReglas.tiempo(null), '—');
    });

    test('el código del cliente son 4 dígitos', () {
      expect(EntregasReglas.codigoValido('4821'), isTrue);
      expect(EntregasReglas.codigoValido(' 4821 '), isTrue);
      expect(EntregasReglas.codigoValido('482'), isFalse);
      expect(EntregasReglas.codigoValido('48a1'), isFalse);
    });

    test('el nombre del cliente se acorta a nombre e inicial', () {
      expect(EntregasReglas.nombreCorto('Camila Rodríguez'), 'Camila R.');
      expect(EntregasReglas.nombreCorto('Camila'), 'Camila');
      expect(EntregasReglas.nombreCorto('  '), 'Cliente');
      expect(EntregasReglas.codigoOrden(4029), 'SC-4029');
    });
  });

  group('HU-22 · casos de uso', () {
    test('sin sesión no se leen solicitudes', () async {
      final env = EntornoEntregas(conSesion: false);
      expect(
        () => env.solicitudes(const PageRequest(page: 0, pageSize: 20)),
        throwsA(isA<AuthFailure>()),
      );
      expect(env.repo.solicitudesCalls, 0);
    });

    test('escenario 1: aceptar asigna la entrega y la devuelve en curso',
        () async {
      final env = EntornoEntregas();
      env.repo.solicitudesLibres = [solicitudDePrueba()];

      final entrega = await env.aceptar(solicitudDePrueba());

      expect(entrega.idOrden, 'o4029');
      expect(entrega.estado, EstadoOrden.listaParaRecoger);
      expect(env.repo.solicitudesLibres, isEmpty);
    });

    test('escenario 2: una solicitud tomada por otro ya no está disponible',
        () async {
      final env = EntornoEntregas();
      env.repo.solicitudesLibres = [solicitudDePrueba()];
      env.repo.tomadasPorOtro.add('o4029');

      expect(
        () => env.aceptar(solicitudDePrueba()),
        throwsA(isA<AuthFailure>().having(
            (e) => e.message, 'mensaje', EntregasReglas.yaNoDisponible)),
      );
    });

    test('recoger pasa la entrega a "En camino" y no se recoge dos veces',
        () async {
      final env = EntornoEntregas();
      env.repo.actual = entregaDePrueba();

      final enCamino = await env.recoger(entregaDePrueba());
      expect(enCamino.enCamino, isTrue);
      expect(enCamino.recogidaEn, isNotNull);

      expect(() => env.recoger(enCamino), throwsA(isA<AuthFailure>()));
      expect(env.repo.recogerCalls, 1);
    });

    test('no se entrega sin recoger ni con un código incompleto', () async {
      final env = EntornoEntregas();
      env.repo.actual = entregaDePrueba();

      expect(() => env.entregar(entregaDePrueba(), '4821'),
          throwsA(isA<AuthFailure>()));
      final enCamino = entregaDePrueba(estado: EstadoOrden.enCamino);
      expect(() => env.entregar(enCamino, '48'), throwsA(isA<AuthFailure>()));
      expect(env.repo.entregarCalls, 0);
    });

    test('escenario 3: con el código correcto la entrega termina', () async {
      final env = EntornoEntregas();
      env.repo.actual = entregaDePrueba(estado: EstadoOrden.enCamino);

      final fin = await env.entregar(env.repo.actual!, '4821');

      expect(fin.numero, 4029);
      expect(fin.tarifa, 4000);
      expect(env.repo.actual, isNull);
    });

    test('el panel trae el resumen de hoy y la entrega en curso', () async {
      final env = EntornoEntregas();
      env.repo.actual = entregaDePrueba();

      final panel = await env.panel();

      expect(panel.resumen.entregas, 4);
      expect(panel.enCurso?.idOrden, 'o4029');
    });
  });

  group('HU-22 · PanelRepartidorBloc', () {
    test('acepta, abre la ruta y pide recargar la lista', () async {
      final env = EntornoEntregas();
      env.repo.solicitudesLibres = [solicitudDePrueba()];
      final bloc = env.panelBloc();
      addTearDown(bloc.close);

      bloc.add(SolicitudAceptada(solicitudDePrueba()));
      final estado = await bloc.stream.firstWhere((s) => s.aceptando == null);

      expect(estado.enCurso?.idOrden, 'o4029');
      expect(estado.rutasAbiertas, 1);
      expect(estado.recargas, 1);
      expect(estado.aviso?.esError, isFalse);
    });

    test('escenario 2: avisa que ya no está disponible y recarga sin abrir '
        'la ruta', () async {
      final env = EntornoEntregas();
      env.repo.solicitudesLibres = [solicitudDePrueba()];
      env.repo.tomadasPorOtro.add('o4029');
      final bloc = env.panelBloc();
      addTearDown(bloc.close);

      bloc.add(SolicitudAceptada(solicitudDePrueba()));
      final estado = await bloc.stream.firstWhere((s) => s.aceptando == null);

      expect(estado.aviso?.texto, EntregasReglas.yaNoDisponible);
      expect(estado.aviso?.esError, isTrue);
      expect(estado.rutasAbiertas, 0);
      expect(estado.recargas, 1);
    });

    test('dos toques seguidos aceptan una sola vez', () async {
      final env = EntornoEntregas();
      env.repo.solicitudesLibres = [solicitudDePrueba()];
      env.repo.puerta = Completer<void>();
      final bloc = env.panelBloc();
      addTearDown(bloc.close);

      bloc
        ..add(SolicitudAceptada(solicitudDePrueba()))
        ..add(SolicitudAceptada(solicitudDePrueba()));
      await bloc.stream.firstWhere((s) => s.aceptando != null);
      env.repo.puerta!.complete();
      await bloc.stream.firstWhere((s) => s.aceptando == null);

      expect(env.repo.aceptarCalls, 1);
    });

    test('sin disponibilidad la base no devuelve solicitudes: la lista queda '
        'vacía', () async {
      final env = EntornoEntregas();
      final bloc = env.solicitudesBloc();
      addTearDown(bloc.close);

      bloc.add(PaginatedStarted());
      final estado =
          await bloc.stream.firstWhere((s) => s.status != PaginatedStatus.loading);

      expect(estado.isEmpty, isTrue);
    });
  });

  group('HU-22 · RutaEntregaBloc', () {
    test('sin entrega en curso queda listo y sin entrega', () async {
      final env = EntornoEntregas();
      final bloc = env.rutaBloc();
      addTearDown(bloc.close);

      bloc.add(RutaIniciada());
      final estado =
          await bloc.stream.firstWhere((s) => s.status == RutaStatus.ready);

      expect(estado.entrega, isNull);
    });

    test('recoger y entregar con el código termina la entrega', () async {
      final env = EntornoEntregas();
      env.repo.actual = entregaDePrueba();
      final bloc = env.rutaBloc();
      addTearDown(bloc.close);

      bloc.add(RutaIniciada());
      await bloc.stream.firstWhere((s) => s.status == RutaStatus.ready);

      bloc.add(RecogidaConfirmada());
      final enCamino = await bloc.stream
          .firstWhere((s) => !s.enviando && (s.entrega?.enCamino ?? false));
      expect(enCamino.aviso?.texto, contains('vas en camino'));

      bloc.add(EntregaConfirmada('1111'));
      final malo = await bloc.stream.firstWhere((s) => !s.enviando);
      expect(malo.aviso?.texto, contains('no coincide'));
      expect(malo.finalizada, isNull);

      bloc.add(EntregaConfirmada('4821'));
      final fin = await bloc.stream.firstWhere((s) => s.finalizada != null);
      expect(fin.finalizada?.numero, 4029);
      expect(fin.entrega, isNull);
    });

    test('si falla la carga muestra el error', () async {
      final env = EntornoEntregas();
      env.repo.error = const AuthFailure('Sin conexión');
      final bloc = env.rutaBloc();
      addTearDown(bloc.close);

      bloc.add(RutaIniciada());
      final estado =
          await bloc.stream.firstWhere((s) => s.status == RutaStatus.failed);

      expect(estado.errorMessage, 'Sin conexión');
    });
  });
}
