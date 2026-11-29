import 'package:smartcart/core/pagination/paged_result.dart';
import 'package:smartcart/features/moderacion/data/source/supabase_moderacion_data_source.dart';
import 'package:smartcart/features/moderacion/domain/entities/reporte_moderacion.dart';
import 'package:smartcart/features/moderacion/domain/repository/moderacion_repository.dart';

/// Cumple ModeracionRepository delegando en el data source de Supabase.
class ModeracionRepositoryImpl implements ModeracionRepository {
  final SupabaseModeracionDataSource _dataSource;

  ModeracionRepositoryImpl({required SupabaseModeracionDataSource dataSource})
      : _dataSource = dataSource;

  @override
  Future<PagedResult<ReporteModeracion>> bandeja(PageRequest request) =>
      _dataSource.bandeja(request);

  @override
  Future<void> validar(String idReporte) =>
      _dataSource.moderar(idReporte, 'validar');

  @override
  Future<void> rechazar(String idReporte, {required String motivo}) =>
      _dataSource.moderar(idReporte, 'rechazar', motivo: motivo);

  @override
  Future<void> sancionar(String idReporte, {required String motivo}) =>
      _dataSource.moderar(idReporte, 'sancionar', motivo: motivo);

  @override
  Future<void> marcarRevisado(String idReporte) =>
      _dataSource.marcarRevisado(idReporte);
}
