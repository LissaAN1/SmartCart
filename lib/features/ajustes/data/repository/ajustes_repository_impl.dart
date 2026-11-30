import 'package:smartcart/features/ajustes/data/source/supabase_ajustes_data_source.dart';
import 'package:smartcart/features/ajustes/domain/entities/datos_negocio.dart';
import 'package:smartcart/features/ajustes/domain/repository/ajustes_repository.dart';

class AjustesRepositoryImpl implements AjustesRepository {
  final SupabaseAjustesDataSource _dataSource;

  AjustesRepositoryImpl({required SupabaseAjustesDataSource dataSource})
      : _dataSource = dataSource;

  @override
  Future<void> actualizarPerfil({
    required String nombre,
    required String? telefono,
  }) =>
      _dataSource.actualizarPerfil(nombre: nombre, telefono: telefono);

  @override
  Future<void> cambiarContrasena(String nueva) =>
      _dataSource.cambiarContrasena(nueva);

  @override
  Future<void> actualizarNegocio(DatosNegocio datos) =>
      _dataSource.actualizarNegocio(datos);

  @override
  Future<bool> avisosActivos() => _dataSource.avisosActivos();

  @override
  Future<void> guardarAvisos(bool activos) =>
      _dataSource.guardarAvisos(activos);
}
