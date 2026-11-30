import 'package:smartcart/features/ajustes/domain/entities/datos_negocio.dart';
import 'package:smartcart/features/ajustes/domain/repository/ajustes_repository.dart';
import 'package:smartcart/features/auth/domain/failures/auth_failure.dart';
import 'package:smartcart/features/comercio/domain/validators/comercio_validators.dart';
import 'package:smartcart/features/quejas/domain/usecases/get_sesion_activa_usecase.dart';

class ActualizarNegocioUseCase {
  final GetSesionActivaUseCase _sesion;
  final AjustesRepository _ajustes;

  ActualizarNegocioUseCase({
    required GetSesionActivaUseCase sesion,
    required AjustesRepository ajustes,
  })  : _sesion = sesion,
        _ajustes = ajustes;

  Future<void> call(DatosNegocio datos) async {
    final error = ComercioValidators.nombre(datos.nombre) ??
        ComercioValidators.direccion(datos.direccion) ??
        ComercioValidators.hora(datos.horaApertura) ??
        ComercioValidators.cierre(datos.horaCierre, datos.horaApertura);
    if (error != null) throw AuthFailure(error);
    _sesion();
    await _ajustes.actualizarNegocio(
      DatosNegocio(
        nombre: datos.nombre.trim(),
        direccion: datos.direccion.trim(),
        horaApertura: datos.horaApertura.trim(),
        horaCierre: datos.horaCierre.trim(),
      ),
    );
  }
}
