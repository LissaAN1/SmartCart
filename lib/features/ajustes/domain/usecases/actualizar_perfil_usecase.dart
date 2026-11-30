import 'package:smartcart/features/ajustes/domain/repository/ajustes_repository.dart';
import 'package:smartcart/features/auth/domain/failures/auth_failure.dart';
import 'package:smartcart/features/auth/domain/validators/auth_validators.dart';
import 'package:smartcart/features/quejas/domain/usecases/get_sesion_activa_usecase.dart';

class ActualizarPerfilUseCase {
  final GetSesionActivaUseCase _sesion;
  final AjustesRepository _ajustes;

  ActualizarPerfilUseCase({
    required GetSesionActivaUseCase sesion,
    required AjustesRepository ajustes,
  })  : _sesion = sesion,
        _ajustes = ajustes;

  Future<void> call({required String nombre, required String telefono}) async {
    final error =
        AuthValidators.fullName(nombre) ?? AuthValidators.phone(telefono);
    if (error != null) throw AuthFailure(error);
    _sesion();
    final limpio = telefono.trim();
    await _ajustes.actualizarPerfil(
      nombre: nombre.trim(),
      telefono: limpio.isEmpty ? null : limpio,
    );
  }
}
