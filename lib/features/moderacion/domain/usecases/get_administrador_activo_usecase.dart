import 'package:smartcart/core/domain/user_role.dart';
import 'package:smartcart/features/auth/domain/failures/auth_failure.dart';
import 'package:smartcart/features/auth/domain/repository/auth_repository.dart';
import 'package:smartcart/features/auth/domain/repository/profile_repository.dart';

/// Devuelve el id de la cuenta con sesión iniciada solo si es administrador.
/// Todos los casos de uso de la moderación (HU-27) parten de aquí.
///
/// Da un mensaje claro; la garantía real está en la base, donde las funciones
/// de la moderación rechazan a cualquier otra cuenta.
class GetAdministradorActivoUseCase {
  final AuthRepository _auth;
  final ProfileRepository _profiles;

  GetAdministradorActivoUseCase({
    required AuthRepository auth,
    required ProfileRepository profiles,
  })  : _auth = auth,
        _profiles = profiles;

  Future<String> call() async {
    final user = _auth.currentUser();
    if (user == null) {
      throw const AuthFailure('Inicia sesión para moderar reportes.');
    }
    final profile = await _profiles.getProfile(user.id);
    if (!profile.hasRole(UserRole.administrador)) {
      throw const AuthFailure('Solo el administrador puede moderar reportes.');
    }
    return user.id;
  }
}
