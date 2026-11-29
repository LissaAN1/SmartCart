import 'package:smartcart/core/pagination/paged_result.dart';
import 'package:smartcart/features/canje/domain/entities/canje.dart';
import 'package:smartcart/features/canje/domain/repository/canje_repository.dart';
import 'package:smartcart/features/reportes/domain/usecases/get_colaborador_activo_usecase.dart';

/// Una página del historial de canjes del colaborador, del más reciente al
/// más antiguo.
class GetMisCanjesUseCase {
  final GetColaboradorActivoUseCase _colaborador;
  final CanjeRepository _canje;

  GetMisCanjesUseCase({
    required GetColaboradorActivoUseCase colaborador,
    required CanjeRepository canje,
  })  : _colaborador = colaborador,
        _canje = canje;

  Future<PagedResult<Canje>> call(PageRequest request) async {
    await _colaborador();
    return _canje.canjes(request);
  }
}
