import 'package:smartcart/core/pagination/paged_result.dart';
import 'package:smartcart/features/auth/domain/failures/auth_failure.dart';
import 'package:smartcart/features/catalog/domain/usecases/get_comercio_aprobado_usecase.dart';
import 'package:smartcart/features/orders/domain/entities/estado_orden.dart';
import 'package:smartcart/features/orders/domain/entities/orden_comercio.dart';
import 'package:smartcart/features/orders/domain/repository/ordenes_comercio_repository.dart';
import 'package:smartcart/features/orders/domain/transiciones_orden.dart';

/// HU-21: una página de las órdenes del comercio aprobado.
class GetOrdenesComercioUseCase {
  final GetComercioAprobadoUseCase _comercio;
  final OrdenesComercioRepository _ordenes;

  GetOrdenesComercioUseCase({
    required GetComercioAprobadoUseCase comercio,
    required OrdenesComercioRepository ordenes,
  })  : _comercio = comercio,
        _ordenes = ordenes;

  Future<PagedResult<OrdenComercio>> call(PageRequest request) async {
    await _comercio();
    return _ordenes.ordenes(request);
  }
}

/// HU-21: el comercio acepta, avanza o rechaza una orden.
///
/// Comprueba que el cambio esté permitido antes de tocar la red; la base lo
/// vuelve a comprobar con el estado real de la orden.
class CambiarEstadoOrdenUseCase {
  final GetComercioAprobadoUseCase _comercio;
  final OrdenesComercioRepository _ordenes;

  CambiarEstadoOrdenUseCase({
    required GetComercioAprobadoUseCase comercio,
    required OrdenesComercioRepository ordenes,
  })  : _comercio = comercio,
        _ordenes = ordenes;

  /// Devuelve la orden con su nuevo estado.
  Future<OrdenComercio> call(OrdenComercio orden, EstadoOrden nuevo) async {
    if (!TransicionesOrden.permitida(orden.estado, nuevo, orden.tipoEntrega)) {
      throw AuthFailure(
        'Una orden en "${orden.estado.label}" no puede pasar a "${nuevo.label}".',
      );
    }
    await _comercio();
    await _ordenes.cambiarEstado(orden.id, nuevo);
    return orden.conEstado(nuevo);
  }
}

/// HU-21: las cifras del Home del comercio y sus órdenes más recientes.
class GetResumenOrdenesUseCase {
  /// Cuántas órdenes recientes muestra el Home.
  static const recientes = 3;

  final GetComercioAprobadoUseCase _comercio;
  final OrdenesComercioRepository _ordenes;

  GetResumenOrdenesUseCase({
    required GetComercioAprobadoUseCase comercio,
    required OrdenesComercioRepository ordenes,
  })  : _comercio = comercio,
        _ordenes = ordenes;

  Future<ResumenOrdenesComercio> call() async {
    await _comercio();
    final totales = await _ordenes.totales();
    final pagina = await _ordenes.ordenes(
      const PageRequest(pageSize: recientes),
    );
    return ResumenOrdenesComercio(totales: totales, recientes: pagina.items);
  }
}
