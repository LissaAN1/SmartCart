import 'package:smartcart/core/pagination/paged_result.dart';
import 'package:smartcart/features/entregas/domain/entities/entrega.dart';

/// HU-22: lo que el repartidor lee y hace con las entregas. La base valida
/// que sea un repartidor aprobado y disponible, y que la entrega sea suya.
abstract class EntregasRepository {
  /// Órdenes con entrega listas y sin repartidor. Sin disponibilidad activa
  /// la base no devuelve ninguna.
  Future<PagedResult<SolicitudEntrega>> solicitudes(PageRequest request);

  /// Toma la solicitud. Si otro repartidor la tomó antes falla con "Esta
  /// solicitud ya no está disponible".
  Future<void> aceptar(String idOrden);

  /// La entrega que tiene en curso, o `null`.
  Future<EntregaEnCurso?> enCurso();

  /// Recogió el pedido en el comercio: la orden pasa a "En camino".
  Future<void> confirmarRecogida(String idOrden);

  /// Entregó el pedido con el código del cliente: la orden queda
  /// "Entregada".
  Future<EntregaFinalizada> confirmarEntrega(String idOrden, String codigo);

  Future<ResumenRepartidor> resumenHoy();
}
