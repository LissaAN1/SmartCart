import 'package:smartcart/features/ajustes/domain/repository/ajustes_repository.dart';
import 'package:smartcart/features/auth/domain/failures/auth_failure.dart';
import 'package:smartcart/features/auth/domain/validators/auth_validators.dart';
import 'package:smartcart/features/quejas/domain/usecases/get_sesion_activa_usecase.dart';

class CambiarContrasenaUseCase {
  final GetSesionActivaUseCase _sesion;
  final AjustesRepository _ajustes;

  CambiarContrasenaUseCase({
    required GetSesionActivaUseCase sesion,
    required AjustesRepository ajustes,
  })  : _sesion = sesion,
        _ajustes = ajustes;

  Future<void> call({required String nueva, required String repetida}) async {
    final error = AuthValidators.newPassword(nueva) ??
        AuthValidators.confirmPassword(repetida, nueva);
    if (error != null) throw AuthFailure(error);
    _sesion();
    await _ajustes.cambiarContrasena(nueva);
  }
}
