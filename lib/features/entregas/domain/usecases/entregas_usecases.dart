import 'package:smartcart/core/pagination/paged_result.dart';
import 'package:smartcart/features/auth/domain/failures/auth_failure.dart';
import 'package:smartcart/features/auth/domain/repository/auth_repository.dart';
import 'package:smartcart/features/entregas/domain/entities/entrega.dart';
import 'package:smartcart/features/entregas/domain/entregas_reglas.dart';
import 'package:smartcart/features/entregas/domain/repository/entregas_repository.dart';

/// Todas las acciones del repartidor exigen sesión iniciada; que además sea
/// un repartidor aprobado (y disponible) lo verifica la base.
void _exigirSesion(AuthRepository auth) {
  if (auth.currentUser() == null) {
    throw const AuthFailure('Inicia sesión para ver tus entregas.');
  }
}

/// HU-22: una página de "Pedidos disponibles".
class GetSolicitudesEntregaUseCase {
  final AuthRepository _auth;
  final EntregasRepository _entregas;

  GetSolicitudesEntregaUseCase({
    required AuthRepository auth,
    required EntregasRepository entregas,
  })  : _auth = auth,
        _entregas = entregas;

  Future<PagedResult<SolicitudEntrega>> call(PageRequest request) async {
    _exigirSesion(_auth);
    return _entregas.solicitudes(request);
  }
}

/// HU-22: el resumen de hoy y la entrega en curso, para el Home.
class GetPanelRepartidorUseCase {
  final AuthRepository _auth;
  final EntregasRepository _entregas;

  GetPanelRepartidorUseCase({
    required AuthRepository auth,
    required EntregasRepository entregas,
  })  : _auth = auth,
        _entregas = entregas;

  Future<PanelRepartidor> call() async {
    _exigirSesion(_auth);
    final resumen = await _entregas.resumenHoy();
    final enCurso = await _entregas.enCurso();
    return PanelRepartidor(resumen: resumen, enCurso: enCurso);
  }
}

/// HU-22 · escenarios 1 y 2: acepta una solicitud y devuelve la entrega ya
/// asignada (para abrir la ruta).
class AceptarEntregaUseCase {
  final AuthRepository _auth;
  final EntregasRepository _entregas;

  AceptarEntregaUseCase({
    required AuthRepository auth,
    required EntregasRepository entregas,
  })  : _auth = auth,
        _entregas = entregas;

  Future<EntregaEnCurso> call(SolicitudEntrega solicitud) async {
    _exigirSesion(_auth);
    await _entregas.aceptar(solicitud.idOrden);
    final enCurso = await _entregas.enCurso();
    if (enCurso == null) {
      throw const AuthFailure(EntregasReglas.yaNoDisponible);
    }
    return enCurso;
  }
}

/// HU-22: la entrega en curso (pantalla "Ruta en curso"), o `null`.
class GetEntregaEnCursoUseCase {
  final AuthRepository _auth;
  final EntregasRepository _entregas;

  GetEntregaEnCursoUseCase({
    required AuthRepository auth,
    required EntregasRepository entregas,
  })  : _auth = auth,
        _entregas = entregas;

  Future<EntregaEnCurso?> call() async {
    _exigirSesion(_auth);
    return _entregas.enCurso();
  }
}

/// HU-22: recogió el pedido; la orden pasa a "En camino". Devuelve la
/// entrega actualizada.
class ConfirmarRecogidaEntregaUseCase {
  final AuthRepository _auth;
  final EntregasRepository _entregas;

  ConfirmarRecogidaEntregaUseCase({
    required AuthRepository auth,
    required EntregasRepository entregas,
  })  : _auth = auth,
        _entregas = entregas;

  Future<EntregaEnCurso> call(EntregaEnCurso entrega) async {
    if (entrega.enCamino) {
      throw const AuthFailure('Ya confirmaste la recogida de este pedido.');
    }
    _exigirSesion(_auth);
    await _entregas.confirmarRecogida(entrega.idOrden);
    final actualizada = await _entregas.enCurso();
    if (actualizada == null) {
      throw const AuthFailure(EntregasReglas.sinEntregaEnCurso);
    }
    return actualizada;
  }
}

/// HU-22 · escenario 3: entregó el pedido con el código del cliente; la
/// orden queda "Entregada".
class ConfirmarEntregaUseCase {
  final AuthRepository _auth;
  final EntregasRepository _entregas;

  ConfirmarEntregaUseCase({
    required AuthRepository auth,
    required EntregasRepository entregas,
  })  : _auth = auth,
        _entregas = entregas;

  Future<EntregaFinalizada> call(EntregaEnCurso entrega, String codigo) async {
    if (!entrega.enCamino) {
      throw const AuthFailure('Primero confirma que recogiste el pedido.');
    }
    if (!EntregasReglas.codigoValido(codigo)) {
      throw const AuthFailure('Escribe los 4 dígitos del código del cliente.');
    }
    _exigirSesion(_auth);
    return _entregas.confirmarEntrega(entrega.idOrden, codigo.trim());
  }
}
