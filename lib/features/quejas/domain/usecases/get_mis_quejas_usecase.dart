import 'package:smartcart/core/pagination/paged_result.dart';
import 'package:smartcart/features/quejas/domain/entities/queja.dart';
import 'package:smartcart/features/quejas/domain/repository/quejas_repository.dart';
import 'package:smartcart/features/quejas/domain/usecases/get_sesion_activa_usecase.dart';

class GetMisQuejasUseCase {
  final GetSesionActivaUseCase _sesion;
  final QuejasRepository _quejas;

  GetMisQuejasUseCase({
    required GetSesionActivaUseCase sesion,
    required QuejasRepository quejas,
  })  : _sesion = sesion,
        _quejas = quejas;

  Future<PagedResult<Queja>> call(PageRequest request) async {
    _sesion();
    return _quejas.misQuejas(request);
  }
}
