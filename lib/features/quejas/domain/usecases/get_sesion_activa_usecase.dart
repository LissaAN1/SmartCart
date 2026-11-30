import 'package:smartcart/features/auth/domain/failures/auth_failure.dart';
import 'package:smartcart/features/auth/domain/repository/auth_repository.dart';

class GetSesionActivaUseCase {
  final AuthRepository _auth;

  GetSesionActivaUseCase({required AuthRepository auth}) : _auth = auth;

  String call() {
    final user = _auth.currentUser();
    if (user == null) {
      throw const AuthFailure('Inicia sesión para continuar.');
    }
    return user.id;
  }
}
