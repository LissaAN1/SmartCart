import 'package:smartcart/core/pagination/paged_result.dart';
import 'package:smartcart/features/misiones/domain/entities/mision.dart';
import 'package:smartcart/features/misiones/domain/repository/misiones_repository.dart';
import 'package:smartcart/features/reportes/domain/usecases/get_colaborador_activo_usecase.dart';

class GetMisionesUseCase {
  final GetColaboradorActivoUseCase _colaborador;
  final MisionesRepository _misiones;

  GetMisionesUseCase({
    required GetColaboradorActivoUseCase colaborador,
    required MisionesRepository misiones,
  })  : _colaborador = colaborador,
        _misiones = misiones;

  Future<PagedResult<Mision>> call(PageRequest request) async {
    await _colaborador();
    return _misiones.misiones(request);
  }
}
