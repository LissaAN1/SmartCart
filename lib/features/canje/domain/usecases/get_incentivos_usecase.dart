import 'package:smartcart/core/pagination/paged_result.dart';
import 'package:smartcart/features/canje/domain/entities/incentivo.dart';
import 'package:smartcart/features/canje/domain/repository/canje_repository.dart';
import 'package:smartcart/features/reportes/domain/usecases/get_colaborador_activo_usecase.dart';

/// Una página de los incentivos que el colaborador puede canjear.
class GetIncentivosUseCase {
  final GetColaboradorActivoUseCase _colaborador;
  final CanjeRepository _canje;

  GetIncentivosUseCase({
    required GetColaboradorActivoUseCase colaborador,
    required CanjeRepository canje,
  })  : _colaborador = colaborador,
        _canje = canje;

  Future<PagedResult<Incentivo>> call(PageRequest request) async {
    await _colaborador();
    return _canje.incentivos(request);
  }
}
