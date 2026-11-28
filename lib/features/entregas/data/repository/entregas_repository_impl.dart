import 'package:smartcart/core/pagination/paged_result.dart';
import 'package:smartcart/features/entregas/data/source/supabase_entregas_data_source.dart';
import 'package:smartcart/features/entregas/domain/entities/entrega.dart';
import 'package:smartcart/features/entregas/domain/repository/entregas_repository.dart';

/// Cumple EntregasRepository delegando en el data source de Supabase.
class EntregasRepositoryImpl implements EntregasRepository {
  final SupabaseEntregasDataSource _dataSource;

  EntregasRepositoryImpl({required SupabaseEntregasDataSource dataSource})
      : _dataSource = dataSource;

  @override
  Future<PagedResult<SolicitudEntrega>> solicitudes(PageRequest request) =>
      _dataSource.solicitudes(request);

  @override
  Future<void> aceptar(String idOrden) => _dataSource.aceptar(idOrden);

  @override
  Future<EntregaEnCurso?> enCurso() => _dataSource.enCurso();

  @override
  Future<void> confirmarRecogida(String idOrden) =>
      _dataSource.confirmarRecogida(idOrden);

  @override
  Future<EntregaFinalizada> confirmarEntrega(String idOrden, String codigo) =>
      _dataSource.confirmarEntrega(idOrden, codigo);

  @override
  Future<ResumenRepartidor> resumenHoy() => _dataSource.resumenHoy();
}
