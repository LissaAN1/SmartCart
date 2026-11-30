import 'package:smartcart/features/auth/domain/failures/auth_failure.dart';
import 'package:smartcart/features/moderacion/domain/usecases/get_administrador_activo_usecase.dart';
import 'package:smartcart/features/quejas/domain/entities/queja.dart';
import 'package:smartcart/features/quejas/domain/queja_validators.dart';
import 'package:smartcart/features/quejas/domain/repository/quejas_repository.dart';

class GestionarQuejaUseCase {
  final GetAdministradorActivoUseCase _administrador;
  final QuejasRepository _quejas;

  GestionarQuejaUseCase({
    required GetAdministradorActivoUseCase administrador,
    required QuejasRepository quejas,
  })  : _administrador = administrador,
        _quejas = quejas;

  Future<void> ponerEnRevision(Queja queja) async {
    await _administrador();
    if (queja.estado != EstadoQueja.abierta) {
      throw const AuthFailure('Solo una queja abierta pasa a revisión.');
    }
    await _quejas.ponerEnRevision(queja.id);
  }

  Future<void> resolver(Queja queja, {required String respuesta}) async {
    final error = QuejaValidators.respuesta(respuesta);
    if (error != null) throw AuthFailure(error);
    await _administrador();
    if (queja.estado == EstadoQueja.resuelta) {
      throw const AuthFailure('Esta queja ya fue resuelta.');
    }
    await _quejas.resolver(queja.id, respuesta: respuesta.trim());
  }
}
