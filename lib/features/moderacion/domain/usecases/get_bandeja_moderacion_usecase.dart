import 'package:smartcart/core/pagination/paged_result.dart';
import 'package:smartcart/features/moderacion/domain/entities/reporte_moderacion.dart';
import 'package:smartcart/features/moderacion/domain/repository/moderacion_repository.dart';
import 'package:smartcart/features/moderacion/domain/usecases/get_administrador_activo_usecase.dart';

/// Una página de la bandeja de reportes disputados o sospechosos.
class GetBandejaModeracionUseCase {
  final GetAdministradorActivoUseCase _administrador;
  final ModeracionRepository _moderacion;

  GetBandejaModeracionUseCase({
    required GetAdministradorActivoUseCase administrador,
    required ModeracionRepository moderacion,
  })  : _administrador = administrador,
        _moderacion = moderacion;

  Future<PagedResult<ReporteModeracion>> call(PageRequest request) async {
    await _administrador();
    return _moderacion.bandeja(request);
  }
}
