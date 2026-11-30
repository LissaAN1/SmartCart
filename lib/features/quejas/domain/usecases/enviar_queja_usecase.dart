import 'package:smartcart/features/auth/domain/failures/auth_failure.dart';
import 'package:smartcart/features/quejas/domain/queja_validators.dart';
import 'package:smartcart/features/quejas/domain/repository/quejas_repository.dart';
import 'package:smartcart/features/quejas/domain/usecases/get_sesion_activa_usecase.dart';

class EnviarQuejaUseCase {
  final GetSesionActivaUseCase _sesion;
  final QuejasRepository _quejas;

  EnviarQuejaUseCase({
    required GetSesionActivaUseCase sesion,
    required QuejasRepository quejas,
  })  : _sesion = sesion,
        _quejas = quejas;

  Future<void> call({
    required String asunto,
    required String descripcion,
  }) async {
    final error =
        QuejaValidators.asunto(asunto) ?? QuejaValidators.descripcion(descripcion);
    if (error != null) throw AuthFailure(error);
    _sesion();
    await _quejas.crear(
      asunto: asunto.trim(),
      descripcion: descripcion.trim(),
    );
  }
}
