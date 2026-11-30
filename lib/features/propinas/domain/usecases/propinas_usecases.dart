import 'package:smartcart/features/auth/domain/failures/auth_failure.dart';
import 'package:smartcart/features/propinas/domain/propina_validators.dart';
import 'package:smartcart/features/propinas/domain/repository/propinas_repository.dart';
import 'package:smartcart/features/quejas/domain/usecases/get_sesion_activa_usecase.dart';

class GetPropinaUseCase {
  final GetSesionActivaUseCase _sesion;
  final PropinasRepository _propinas;

  GetPropinaUseCase({
    required GetSesionActivaUseCase sesion,
    required PropinasRepository propinas,
  })  : _sesion = sesion,
        _propinas = propinas;

  Future<int> call(String idOrden) async {
    _sesion();
    return _propinas.propina(idOrden);
  }
}

class DejarPropinaUseCase {
  final GetSesionActivaUseCase _sesion;
  final PropinasRepository _propinas;

  DejarPropinaUseCase({
    required GetSesionActivaUseCase sesion,
    required PropinasRepository propinas,
  })  : _sesion = sesion,
        _propinas = propinas;

  Future<void> call(String idOrden, int? monto) async {
    final error = PropinaValidators.monto(monto);
    if (error != null) throw AuthFailure(error);
    _sesion();
    await _propinas.dejar(idOrden, monto!);
  }
}
