import 'package:smartcart/core/pagination/paged_result.dart';
import 'package:smartcart/features/gestion_incentivos/domain/entities/incentivo_admin.dart';
import 'package:smartcart/features/gestion_incentivos/domain/repository/gestion_incentivos_repository.dart';
import 'package:smartcart/features/moderacion/domain/usecases/get_administrador_activo_usecase.dart';

class GetIncentivosAdminUseCase {
  final GetAdministradorActivoUseCase _administrador;
  final GestionIncentivosRepository _incentivos;

  GetIncentivosAdminUseCase({
    required GetAdministradorActivoUseCase administrador,
    required GestionIncentivosRepository incentivos,
  })  : _administrador = administrador,
        _incentivos = incentivos;

  Future<PagedResult<IncentivoAdmin>> call(PageRequest request) async {
    await _administrador();
    return _incentivos.incentivos(request);
  }
}
