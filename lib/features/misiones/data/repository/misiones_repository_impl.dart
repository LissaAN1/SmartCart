import 'package:smartcart/core/pagination/paged_result.dart';
import 'package:smartcart/features/misiones/data/source/supabase_misiones_data_source.dart';
import 'package:smartcart/features/misiones/domain/entities/mision.dart';
import 'package:smartcart/features/misiones/domain/repository/misiones_repository.dart';

class MisionesRepositoryImpl implements MisionesRepository {
  final SupabaseMisionesDataSource _dataSource;

  MisionesRepositoryImpl({required SupabaseMisionesDataSource dataSource})
      : _dataSource = dataSource;

  @override
  Future<PagedResult<Mision>> misiones(PageRequest request) =>
      _dataSource.misiones(request);
}
