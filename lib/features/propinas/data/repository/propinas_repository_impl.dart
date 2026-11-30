import 'package:smartcart/features/propinas/data/source/supabase_propinas_data_source.dart';
import 'package:smartcart/features/propinas/domain/repository/propinas_repository.dart';

class PropinasRepositoryImpl implements PropinasRepository {
  final SupabasePropinasDataSource _dataSource;

  PropinasRepositoryImpl({required SupabasePropinasDataSource dataSource})
      : _dataSource = dataSource;

  @override
  Future<int> propina(String idOrden) => _dataSource.propina(idOrden);

  @override
  Future<void> dejar(String idOrden, int monto) =>
      _dataSource.dejar(idOrden, monto);
}
