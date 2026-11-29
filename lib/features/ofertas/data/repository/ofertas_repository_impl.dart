import 'package:smartcart/core/pagination/paged_result.dart';
import 'package:smartcart/features/ofertas/data/source/supabase_ofertas_data_source.dart';
import 'package:smartcart/features/ofertas/domain/entities/oferta_cercana.dart';
import 'package:smartcart/features/ofertas/domain/repository/ofertas_repository.dart';

class OfertasRepositoryImpl implements OfertasRepository {
  final SupabaseOfertasDataSource _dataSource;

  OfertasRepositoryImpl({required SupabaseOfertasDataSource dataSource})
      : _dataSource = dataSource;

  @override
  Future<PagedResult<OfertaCercana>> ofertasCerca(
    PageRequest request, {
    String? categoria,
  }) =>
      _dataSource.ofertasCerca(request, categoria: categoria);
}
