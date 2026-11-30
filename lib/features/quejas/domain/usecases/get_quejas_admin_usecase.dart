import 'package:smartcart/core/pagination/paged_result.dart';
import 'package:smartcart/features/moderacion/domain/usecases/get_administrador_activo_usecase.dart';
import 'package:smartcart/features/quejas/domain/entities/queja.dart';
import 'package:smartcart/features/quejas/domain/repository/quejas_repository.dart';

class GetQuejasAdminUseCase {
  final GetAdministradorActivoUseCase _administrador;
  final QuejasRepository _quejas;

  GetQuejasAdminUseCase({
    required GetAdministradorActivoUseCase administrador,
    required QuejasRepository quejas,
  })  : _administrador = administrador,
        _quejas = quejas;

  Future<PagedResult<Queja>> call(PageRequest request) async {
    await _administrador();
    return _quejas.bandeja(request);
  }
}
