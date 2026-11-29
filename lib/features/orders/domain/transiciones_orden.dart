import 'package:smartcart/features/orders/domain/entities/estado_orden.dart';
import 'package:smartcart/features/orders/domain/entities/tipo_entrega.dart';

/// Cómo puede cambiar una orden desde el comercio (HU-21). Las mismas reglas
/// están en `cambiar_estado_orden()` (docs/sql/sprint3_hu21.sql): si cambias
/// una, cámbiala en los dos lados.
abstract final class TransicionesOrden {
  /// El único estado al que el comercio puede avanzar la orden, o `null` si
  /// ya no le corresponde cambiarla.
  static EstadoOrden? siguiente(EstadoOrden actual, TipoEntrega tipo) =>
      switch (actual) {
        EstadoOrden.generada => EstadoOrden.aceptada,
        EstadoOrden.aceptada => EstadoOrden.enPreparacion,
        EstadoOrden.enPreparacion => EstadoOrden.listaParaRecoger,
        // Con entrega, "En camino" y "Entregada" son del repartidor (HU-22).
        EstadoOrden.listaParaRecoger =>
          tipo == TipoEntrega.recogida ? EstadoOrden.recogida : null,
        _ => null,
      };

  /// Solo se rechaza una orden recién generada.
  static bool puedeRechazar(EstadoOrden actual) =>
      actual == EstadoOrden.generada;

  /// Si el comercio puede pasar la orden de [desde] a [hacia].
  static bool permitida(
    EstadoOrden desde,
    EstadoOrden hacia,
    TipoEntrega tipo,
  ) =>
      hacia == EstadoOrden.rechazada
          ? puedeRechazar(desde)
          : siguiente(desde, tipo) == hacia;
}
