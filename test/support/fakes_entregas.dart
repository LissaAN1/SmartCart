import 'dart:async';

import 'package:smartcart/core/pagination/paged_result.dart';
import 'package:smartcart/core/pagination/paginated_bloc.dart';
import 'package:smartcart/features/auth/domain/entities/app_user.dart';
import 'package:smartcart/features/auth/domain/failures/auth_failure.dart';
import 'package:smartcart/features/entregas/domain/entities/entrega.dart';
import 'package:smartcart/features/entregas/domain/entregas_reglas.dart';
import 'package:smartcart/features/entregas/domain/repository/entregas_repository.dart';
import 'package:smartcart/features/entregas/domain/usecases/entregas_usecases.dart';
import 'package:smartcart/features/entregas/presentation/bloc/panel_repartidor_bloc.dart';
import 'package:smartcart/features/entregas/presentation/bloc/ruta_entrega_bloc.dart';
import 'package:smartcart/features/orders/domain/entities/estado_orden.dart';
import 'package:smartcart/features/ubicacion/domain/entities/ubicacion.dart';

import 'fakes.dart';

// ───────────────────────── Datos de ejemplo ─────────────────────────

/// "Ahora" en las pruebas de la HU-22.
final ahoraEntregas = DateTime(2026, 11, 28, 9, 30);

SolicitudEntrega solicitudDePrueba({
  String id = 'o4029',
  int numero = 4029,
  String comercio = 'Mercado Local Centro',
  double? distanciaM = 1200,
  int tarifa = 4000,
}) =>
    SolicitudEntrega(
      idOrden: id,
      numero: numero,
      comercio: comercio,
      direccionComercio: 'Carrera 7 # 12-45, Bogotá',
      direccionEntrega: 'Calle 19 # 4-82, Las Aguas',
      distanciaM: distanciaM,
      tarifa: tarifa,
      productos: 3,
    );

EntregaEnCurso entregaDePrueba({
  String id = 'o4029',
  int numero = 4029,
  EstadoOrden estado = EstadoOrden.listaParaRecoger,
  DateTime? recogidaEn,
}) =>
    EntregaEnCurso(
      idOrden: id,
      numero: numero,
      estado: estado,
      total: 17100,
      productos: 3,
      tarifa: 4000,
      asignadaEn: DateTime(2026, 11, 28, 9, 5),
      recogidaEn: recogidaEn,
      comercio: 'Mercado Local Centro',
      comercioDireccion: 'Carrera 7 # 12-45, Bogotá',
      comercioTelefono: '3001234567',
      comercioUbicacion: const Ubicacion(latitud: 4.60, longitud: -74.07),
      cliente: 'Camila Rodríguez',
      clienteTelefono: '3109876543',
      direccionEntrega: 'Calle 19 # 4-82, Las Aguas',
      ubicacionEntrega: const Ubicacion(latitud: 4.61, longitud: -74.07),
      distanciaM: 1200,
    );

// ───────────────────────── Repositorio falso ─────────────────────────

/// Imita a la base: aceptar asigna si sigue libre ("ya no está disponible"
/// si no), recoger pasa a "En camino" y entregar exige el código.
class FakeEntregasRepository implements EntregasRepository {
  List<SolicitudEntrega> solicitudesLibres = [];
  EntregaEnCurso? actual;
  ResumenRepartidor resumen = const ResumenRepartidor(
    entregas: 4,
    ganancias: 18000,
    distanciaM: 18000,
    calificacion: 4.9,
    calificaciones: 12,
    propinas: 2000,
    puntosSmart: 60,
  );
  String codigo = '4821';

  /// Solicitudes que otro repartidor tomó antes (escenario 2).
  final Set<String> tomadasPorOtro = {};
  Object? error;

  /// Si se asigna, aceptar espera a que se complete (simula la red).
  Completer<void>? puerta;

  int aceptarCalls = 0;
  int recogerCalls = 0;
  int entregarCalls = 0;
  int solicitudesCalls = 0;

  void _fallarSiToca() {
    final e = error;
    if (e != null) throw e;
  }

  @override
  Future<PagedResult<SolicitudEntrega>> solicitudes(PageRequest request) async {
    solicitudesCalls++;
    _fallarSiToca();
    final libres =
        solicitudesLibres.where((s) => !tomadasPorOtro.contains(s.idOrden));
    return PagedResult.fromRows(
      libres.skip(request.from).take(request.pageSize + 1).toList(),
      request,
    );
  }

  @override
  Future<void> aceptar(String idOrden) async {
    aceptarCalls++;
    await puerta?.future;
    _fallarSiToca();
    if (actual != null) {
      throw const AuthFailure(
          'Ya tienes una entrega en curso. Termínala antes de aceptar otra.');
    }
    final s = solicitudesLibres.where((s) => s.idOrden == idOrden).firstOrNull;
    if (s == null || tomadasPorOtro.contains(idOrden)) {
      throw const AuthFailure(EntregasReglas.yaNoDisponible);
    }
    solicitudesLibres.remove(s);
    actual = EntregaEnCurso(
      idOrden: s.idOrden,
      numero: s.numero,
      estado: EstadoOrden.listaParaRecoger,
      total: 17100,
      productos: s.productos,
      tarifa: s.tarifa,
      asignadaEn: ahoraEntregas,
      comercio: s.comercio,
      comercioDireccion: s.direccionComercio,
      cliente: 'Camila Rodríguez',
      direccionEntrega: s.direccionEntrega,
      distanciaM: s.distanciaM,
    );
  }

  @override
  Future<EntregaEnCurso?> enCurso() async {
    _fallarSiToca();
    return actual;
  }

  @override
  Future<void> confirmarRecogida(String idOrden) async {
    recogerCalls++;
    _fallarSiToca();
    final a = actual;
    if (a == null || a.idOrden != idOrden || a.enCamino) {
      throw const AuthFailure('Esta entrega no está lista para recogerse.');
    }
    actual = EntregaEnCurso(
      idOrden: a.idOrden,
      numero: a.numero,
      estado: EstadoOrden.enCamino,
      total: a.total,
      productos: a.productos,
      tarifa: a.tarifa,
      asignadaEn: a.asignadaEn,
      recogidaEn: ahoraEntregas,
      comercio: a.comercio,
      comercioDireccion: a.comercioDireccion,
      comercioTelefono: a.comercioTelefono,
      comercioUbicacion: a.comercioUbicacion,
      cliente: a.cliente,
      clienteTelefono: a.clienteTelefono,
      direccionEntrega: a.direccionEntrega,
      ubicacionEntrega: a.ubicacionEntrega,
      distanciaM: a.distanciaM,
    );
  }

  @override
  Future<EntregaFinalizada> confirmarEntrega(
      String idOrden, String codigo) async {
    entregarCalls++;
    _fallarSiToca();
    final a = actual;
    if (a == null || a.idOrden != idOrden) {
      throw const AuthFailure('No encontramos esa entrega.');
    }
    if (codigo != this.codigo) {
      throw const AuthFailure(
          'El código no coincide. Pídeselo de nuevo al cliente.');
    }
    actual = null;
    resumen = ResumenRepartidor(
      entregas: resumen.entregas + 1,
      ganancias: resumen.ganancias + a.tarifa,
      distanciaM: resumen.distanciaM + (a.distanciaM ?? 0),
      calificacion: resumen.calificacion,
      calificaciones: resumen.calificaciones,
      propinas: resumen.propinas,
      puntosSmart: resumen.puntosSmart + 15,
    );
    return EntregaFinalizada(
      numero: a.numero,
      tarifa: a.tarifa,
      total: a.total,
      minutos: 24,
      direccionEntrega: a.direccionEntrega,
      entregadaEn: ahoraEntregas,
      puntos: 15,
    );
  }

  @override
  Future<ResumenRepartidor> resumenHoy() async {
    _fallarSiToca();
    return resumen;
  }
}

// ───────────────────────── Entorno ─────────────────────────

/// Casos de uso y Blocs de la HU-22 armados con el repositorio falso y la
/// sesión de [auth].
class EntornoEntregas {
  final auth = FakeAuthRepository();
  final repo = FakeEntregasRepository();

  EntornoEntregas({bool conSesion = true}) {
    if (conSesion) {
      auth.current = const AppUser(id: 'r1', email: 'andres@correo.com');
    }
  }

  GetSolicitudesEntregaUseCase get solicitudes =>
      GetSolicitudesEntregaUseCase(auth: auth, entregas: repo);
  GetPanelRepartidorUseCase get panel =>
      GetPanelRepartidorUseCase(auth: auth, entregas: repo);
  AceptarEntregaUseCase get aceptar =>
      AceptarEntregaUseCase(auth: auth, entregas: repo);
  GetEntregaEnCursoUseCase get enCurso =>
      GetEntregaEnCursoUseCase(auth: auth, entregas: repo);
  ConfirmarRecogidaEntregaUseCase get recoger =>
      ConfirmarRecogidaEntregaUseCase(auth: auth, entregas: repo);
  ConfirmarEntregaUseCase get entregar =>
      ConfirmarEntregaUseCase(auth: auth, entregas: repo);

  PanelRepartidorBloc panelBloc() =>
      PanelRepartidorBloc(panel: panel, aceptar: aceptar);

  PaginatedBloc<SolicitudEntrega> solicitudesBloc({int pageSize = 20}) =>
      PaginatedBloc<SolicitudEntrega>(
        fetchPage: (request) => solicitudes(request),
        pageSize: pageSize,
        errorMessageFor: mensajeDeFallo,
      );

  RutaEntregaBloc rutaBloc() =>
      RutaEntregaBloc(enCurso: enCurso, recoger: recoger, entregar: entregar);
}
