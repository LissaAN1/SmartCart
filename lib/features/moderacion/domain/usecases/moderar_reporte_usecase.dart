import 'package:smartcart/features/aprobaciones/domain/validators/aprobacion_validators.dart';
import 'package:smartcart/features/auth/domain/failures/auth_failure.dart';
import 'package:smartcart/features/moderacion/domain/entities/reporte_moderacion.dart';
import 'package:smartcart/features/moderacion/domain/repository/moderacion_repository.dart';
import 'package:smartcart/features/moderacion/domain/usecases/get_administrador_activo_usecase.dart';

/// HU-27: el administrador valida, rechaza o sanciona el reporte de un
/// colaborador, o marca como revisado el de un cliente.
///
/// Al rechazar o sancionar exige un motivo (el mismo rango que el rechazo de
/// una solicitud, HU-24); el colaborador lo recibe en su aviso.
class ModerarReporteUseCase {
  final GetAdministradorActivoUseCase _administrador;
  final ModeracionRepository _moderacion;

  ModerarReporteUseCase({
    required GetAdministradorActivoUseCase administrador,
    required ModeracionRepository moderacion,
  })  : _administrador = administrador,
        _moderacion = moderacion;

  Future<void> validar(ReporteModeracion reporte) async {
    await _administrador();
    _exigirDeColaborador(reporte);
    await _moderacion.validar(reporte.id);
  }

  Future<void> rechazar(
    ReporteModeracion reporte, {
    required String motivo,
  }) async {
    _validarMotivo(motivo);
    await _administrador();
    _exigirDeColaborador(reporte);
    await _moderacion.rechazar(reporte.id, motivo: motivo.trim());
  }

  Future<void> sancionar(
    ReporteModeracion reporte, {
    required String motivo,
  }) async {
    _validarMotivo(motivo);
    await _administrador();
    _exigirDeColaborador(reporte);
    await _moderacion.sancionar(reporte.id, motivo: motivo.trim());
  }

  Future<void> marcarRevisado(ReporteModeracion reporte) async {
    await _administrador();
    if (reporte.esDeColaborador) {
      throw const AuthFailure(
        'Los reportes de colaboradores se validan o se rechazan.',
      );
    }
    await _moderacion.marcarRevisado(reporte.id);
  }

  void _validarMotivo(String motivo) {
    final error = AprobacionValidators.motivoRechazo(motivo);
    if (error != null) throw AuthFailure(error);
  }

  void _exigirDeColaborador(ReporteModeracion reporte) {
    if (!reporte.esDeColaborador) {
      throw const AuthFailure(
        'Los reportes de clientes se marcan como revisados.',
      );
    }
  }
}
