import 'package:smartcart/features/auth/domain/failures/auth_failure.dart';
import 'package:smartcart/features/gestion_incentivos/domain/entities/incentivo_admin.dart';
import 'package:smartcart/features/gestion_incentivos/domain/incentivo_validators.dart';
import 'package:smartcart/features/gestion_incentivos/domain/repository/gestion_incentivos_repository.dart';
import 'package:smartcart/features/moderacion/domain/usecases/get_administrador_activo_usecase.dart';

class GuardarIncentivoUseCase {
  final GetAdministradorActivoUseCase _administrador;
  final GestionIncentivosRepository _incentivos;

  GuardarIncentivoUseCase({
    required GetAdministradorActivoUseCase administrador,
    required GestionIncentivosRepository incentivos,
  })  : _administrador = administrador,
        _incentivos = incentivos;

  Future<void> call(BorradorIncentivo borrador) async {
    final error = IncentivoValidators.nombre(borrador.nombre) ??
        IncentivoValidators.descripcion(borrador.descripcion) ??
        IncentivoValidators.costo('${borrador.costoPuntos}');
    if (error != null) throw AuthFailure(error);
    await _administrador();
    await _incentivos.guardar(
      BorradorIncentivo(
        id: borrador.id,
        nombre: borrador.nombre.trim(),
        descripcion: borrador.descripcion.trim(),
        costoPuntos: borrador.costoPuntos,
        activo: borrador.activo,
      ),
    );
  }
}
