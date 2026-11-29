import 'package:flutter/material.dart';
import 'package:smartcart/core/ui/roles/roles_ui.dart';
import 'package:smartcart/features/orders/domain/entities/estado_orden.dart';

/// El estado de una orden con su color: ámbar mientras espera al comercio,
/// azul en camino de cumplirse, verde completada y rojo rechazada.
class EtiquetaEstadoOrden extends StatelessWidget {
  final EstadoOrden estado;

  const EtiquetaEstadoOrden(this.estado, {super.key});

  @override
  Widget build(BuildContext context) => switch (estado) {
        EstadoOrden.generada => EtiquetaEstado.pendiente(estado.label),
        EstadoOrden.aceptada ||
        EstadoOrden.enPreparacion ||
        EstadoOrden.listaParaRecoger ||
        EstadoOrden.enCamino =>
          EtiquetaEstado.info(estado.label),
        EstadoOrden.recogida ||
        EstadoOrden.entregada =>
          EtiquetaEstado.exito(estado.label),
        EstadoOrden.rechazada => EtiquetaEstado.error(estado.label),
      };
}
