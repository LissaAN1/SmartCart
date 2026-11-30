import 'package:smartcart/core/pagination/paged_result.dart';
import 'package:smartcart/features/gestion_incentivos/data/source/supabase_gestion_incentivos_data_source.dart';
import 'package:smartcart/features/gestion_incentivos/domain/entities/incentivo_admin.dart';
import 'package:smartcart/features/gestion_incentivos/domain/repository/gestion_incentivos_repository.dart';

class GestionIncentivosRepositoryImpl implements GestionIncentivosRepository {
  final SupabaseGestionIncentivosDataSource _dataSource;

  GestionIncentivosRepositoryImpl({
    required SupabaseGestionIncentivosDataSource dataSource,
  }) : _dataSource = dataSource;

  @override
  Future<PagedResult<IncentivoAdmin>> incentivos(PageRequest request) =>
      _dataSource.incentivos(request);

  @override
  Future<void> guardar(BorradorIncentivo borrador) =>
      _dataSource.guardar(borrador);
}
