import 'package:smartcart/core/pagination/paged_result.dart';
import 'package:smartcart/features/auth/domain/failures/auth_failure.dart';
import 'package:smartcart/features/referidos/domain/entities/referido.dart';
import 'package:smartcart/features/referidos/domain/referido_validators.dart';
import 'package:smartcart/features/referidos/domain/repository/referidos_repository.dart';
import 'package:smartcart/features/reportes/domain/usecases/get_colaborador_activo_usecase.dart';

class GetMiCodigoReferidoUseCase {
  final GetColaboradorActivoUseCase _colaborador;
  final ReferidosRepository _referidos;

  GetMiCodigoReferidoUseCase({
    required GetColaboradorActivoUseCase colaborador,
    required ReferidosRepository referidos,
  })  : _colaborador = colaborador,
        _referidos = referidos;

  Future<String> call() async {
    await _colaborador();
    return _referidos.miCodigo();
  }
}

class UsarCodigoReferidoUseCase {
  final GetColaboradorActivoUseCase _colaborador;
  final ReferidosRepository _referidos;

  UsarCodigoReferidoUseCase({
    required GetColaboradorActivoUseCase colaborador,
    required ReferidosRepository referidos,
  })  : _colaborador = colaborador,
        _referidos = referidos;

  Future<void> call(String codigo) async {
    final error = ReferidoValidators.codigo(codigo);
    if (error != null) throw AuthFailure(error);
    await _colaborador();
    await _referidos.usarCodigo(codigo.trim().toUpperCase());
  }
}

class GetReferidosUseCase {
  final GetColaboradorActivoUseCase _colaborador;
  final ReferidosRepository _referidos;

  GetReferidosUseCase({
    required GetColaboradorActivoUseCase colaborador,
    required ReferidosRepository referidos,
  })  : _colaborador = colaborador,
        _referidos = referidos;

  Future<PagedResult<Referido>> call(PageRequest request) async {
    await _colaborador();
    return _referidos.referidos(request);
  }
}
