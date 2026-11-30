import 'package:smartcart/core/pagination/paged_result.dart';
import 'package:smartcart/features/referidos/data/source/supabase_referidos_data_source.dart';
import 'package:smartcart/features/referidos/domain/entities/referido.dart';
import 'package:smartcart/features/referidos/domain/repository/referidos_repository.dart';

class ReferidosRepositoryImpl implements ReferidosRepository {
  final SupabaseReferidosDataSource _dataSource;

  ReferidosRepositoryImpl({required SupabaseReferidosDataSource dataSource})
      : _dataSource = dataSource;

  @override
  Future<String> miCodigo() => _dataSource.miCodigo();

  @override
  Future<void> usarCodigo(String codigo) => _dataSource.usarCodigo(codigo);

  @override
  Future<PagedResult<Referido>> referidos(PageRequest request) =>
      _dataSource.referidos(request);
}
