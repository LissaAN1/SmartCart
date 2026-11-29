import 'package:smartcart/core/pagination/paged_result.dart';
import 'package:smartcart/features/orders/domain/entities/estado_orden.dart';
import 'package:smartcart/features/orders/domain/entities/orden_comercio.dart';

/// Contrato de las órdenes que atiende el comercio (HU-21). La base solo
/// entrega y deja cambiar las de su propio establecimiento.
abstract class OrdenesComercioRepository {
  /// Las órdenes del comercio con sesión iniciada, de la más reciente a la
  /// más antigua, con sus productos.
  Future<PagedResult<OrdenComercio>> ordenes(PageRequest request);

  /// Pasa la orden a [estado] y avisa al cliente.
  Future<void> cambiarEstado(String idOrden, EstadoOrden estado);

  /// Ventas de hoy y pedidos activos.
  Future<TotalesOrdenes> totales();
}
