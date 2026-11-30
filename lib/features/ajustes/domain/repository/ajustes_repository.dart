import 'package:smartcart/features/ajustes/domain/entities/datos_negocio.dart';

abstract class AjustesRepository {
  Future<void> actualizarPerfil({
    required String nombre,
    required String? telefono,
  });

  Future<void> cambiarContrasena(String nueva);

  Future<void> actualizarNegocio(DatosNegocio datos);

  Future<bool> avisosActivos();

  Future<void> guardarAvisos(bool activos);
}
