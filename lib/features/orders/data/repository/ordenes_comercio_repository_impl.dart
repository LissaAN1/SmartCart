import 'package:smartcart/core/pagination/paged_result.dart';
import 'package:smartcart/features/orders/data/source/supabase_ordenes_comercio_data_source.dart';
import 'package:smartcart/features/orders/domain/entities/estado_orden.dart';
import 'package:smartcart/features/orders/domain/entities/orden_comercio.dart';
import 'package:smartcart/features/orders/domain/repository/ordenes_comercio_repository.dart';

/// Cumple OrdenesComercioRepository delegando en el data source de Supabase.
class OrdenesComercioRepositoryImpl implements OrdenesComercioRepository {
  final SupabaseOrdenesComercioDataSource _dataSource;

  OrdenesComercioRepositoryImpl({
    required SupabaseOrdenesComercioDataSource dataSource,
  }) : _dataSource = dataSource;

  @override
  Future<PagedResult<OrdenComercio>> ordenes(PageRequest request) =>
      _dataSource.ordenes(request);

  @override
  Future<void> cambiarEstado(String idOrden, EstadoOrden estado) =>
      _dataSource.cambiarEstado(idOrden, estado);

  @override
  Future<TotalesOrdenes> totales() => _dataSource.totales();
}
