import 'package:smartcart/features/ajustes/domain/repository/ajustes_repository.dart';
import 'package:smartcart/features/quejas/domain/usecases/get_sesion_activa_usecase.dart';

class GetAvisosActivosUseCase {
  final GetSesionActivaUseCase _sesion;
  final AjustesRepository _ajustes;

  GetAvisosActivosUseCase({
    required GetSesionActivaUseCase sesion,
    required AjustesRepository ajustes,
  })  : _sesion = sesion,
        _ajustes = ajustes;

  Future<bool> call() async {
    _sesion();
    return _ajustes.avisosActivos();
  }
}

class GuardarAvisosUseCase {
  final GetSesionActivaUseCase _sesion;
  final AjustesRepository _ajustes;

  GuardarAvisosUseCase({
    required GetSesionActivaUseCase sesion,
    required AjustesRepository ajustes,
  })  : _sesion = sesion,
        _ajustes = ajustes;

  Future<void> call(bool activos) async {
    _sesion();
    await _ajustes.guardarAvisos(activos);
  }
}
