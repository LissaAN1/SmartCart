import 'package:smartcart/core/pagination/paged_result.dart';
import 'package:smartcart/features/canje/data/source/supabase_canje_data_source.dart';
import 'package:smartcart/features/canje/domain/entities/canje.dart';
import 'package:smartcart/features/canje/domain/entities/incentivo.dart';
import 'package:smartcart/features/canje/domain/repository/canje_repository.dart';

/// Cumple CanjeRepository delegando en el data source de Supabase.
class CanjeRepositoryImpl implements CanjeRepository {
  final SupabaseCanjeDataSource _dataSource;

  CanjeRepositoryImpl({required SupabaseCanjeDataSource dataSource})
      : _dataSource = dataSource;

  @override
  Future<PagedResult<Incentivo>> incentivos(PageRequest request) =>
      _dataSource.incentivos(request);

  @override
  Future<ResultadoCanje> canjear(String idIncentivo) =>
      _dataSource.canjear(idIncentivo);

  @override
  Future<PagedResult<Canje>> canjes(PageRequest request) =>
      _dataSource.canjes(request);
}
