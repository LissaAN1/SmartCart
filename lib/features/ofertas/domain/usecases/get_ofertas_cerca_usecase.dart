import 'package:smartcart/core/pagination/paged_result.dart';
import 'package:smartcart/features/cliente/domain/usecases/get_cliente_activo_usecase.dart';
import 'package:smartcart/features/ofertas/domain/entities/oferta_cercana.dart';
import 'package:smartcart/features/ofertas/domain/repository/ofertas_repository.dart';

/// Las ofertas del Home y de la pestaña "Ofertas" del cliente: promociones
/// vigentes de comercios aprobados, dentro de su radio si guardó su
/// ubicación (HU-19). Solo para clientes; la base lo vuelve a comprobar.
class GetOfertasCercaUseCase {
  final GetClienteActivoUseCase _cliente;
  final OfertasRepository _ofertas;

  GetOfertasCercaUseCase({
    required GetClienteActivoUseCase cliente,
    required OfertasRepository ofertas,
  })  : _cliente = cliente,
        _ofertas = ofertas;

  Future<PagedResult<OfertaCercana>> call(
    PageRequest request, {
    String? categoria,
  }) async {
    await _cliente();
    return _ofertas.ofertasCerca(request, categoria: categoria);
  }
}
