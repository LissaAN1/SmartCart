import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smartcart/core/ui/aviso_ui.dart';
import 'package:smartcart/core/ui/roles/roles_ui.dart';
import 'package:smartcart/core/utils/format_helpers.dart';
import 'package:smartcart/features/orders/domain/entities/estado_orden.dart';
import 'package:smartcart/features/orders/domain/entities/orden_comercio.dart';
import 'package:smartcart/features/orders/domain/transiciones_orden.dart';
import 'package:smartcart/features/orders/presentation/bloc/orden_comercio_bloc.dart';
import 'package:smartcart/features/orders/presentation/widgets/etiqueta_estado_orden.dart';

/// HU-21: una orden con sus productos y las acciones que permite su estado.
///
/// Necesita un `OrdenComercioBloc` arriba en el árbol (lo da `AppRouter`).
class OrdenComercioDetallePage extends StatelessWidget {
  const OrdenComercioDetallePage({super.key});

  @override
  Widget build(BuildContext context) {
    return PantallaRol(
      tema: TemaRol.comercio,
      barraSuperior: const BarraTituloRol(
        titulo: 'Detalle de la orden',
        mostrarAtras: true,
      ),
      cuerpo: BlocConsumer<OrdenComercioBloc, OrdenComercioState>(
        listenWhen: (previous, current) =>
            current.aviso != null && current.aviso!.id != previous.aviso?.id,
        listener: (context, state) {
          if (esPantallaActual(context)) mostrarAviso(context, state.aviso!);
        },
        builder: (context, state) {
          final orden = state.orden;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            children: [
              _Encabezado(orden: orden),
              const SizedBox(height: 14),
              _Productos(orden: orden),
              const SizedBox(height: 18),
              _Acciones(orden: orden, guardando: state.guardando),
            ],
          );
        },
      ),
    );
  }
}

class _Encabezado extends StatelessWidget {
  final OrdenComercio orden;

  const _Encabezado({required this.orden});

  @override
  Widget build(BuildContext context) {
    final t = TemaRol.of(context);
    return TarjetaSuave(
      radio: 20,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Orden #${orden.numero}',
              style: TextStyle(
                  fontSize: 20, fontWeight: FontWeight.w800, color: t.texto)),
          const SizedBox(height: 8),
          EtiquetaEstadoOrden(orden.estado),
          const SizedBox(height: 10),
          Text(orden.cliente.isEmpty ? 'Cliente' : orden.cliente,
              style: TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                  color: t.texto)),
          Text('${orden.tipoEntrega.label} · ${fechaHora(orden.creadoEn)}',
              style: TextStyle(fontSize: 13, color: t.textoGris)),
        ],
      ),
    );
  }
}

class _Productos extends StatelessWidget {
  final OrdenComercio orden;

  const _Productos({required this.orden});

  @override
  Widget build(BuildContext context) {
    final t = TemaRol.of(context);
    return TarjetaSuave(
      radio: 20,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('PRODUCTOS',
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                  color: t.textoGris)),
          for (final p in orden.productos)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${p.cantidad} × ${p.nombre}',
                            style: TextStyle(fontSize: 14.5, color: t.texto)),
                        Text(
                          '${p.marca == null || p.marca!.isEmpty ? '' : '${p.marca} · '}'
                          '${formatoCop(p.precioUnitario)} c/u',
                          style:
                              TextStyle(fontSize: 12.5, color: t.textoGris),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(formatoCop(p.subtotal),
                      style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: t.texto)),
                ],
              ),
            ),
          Divider(height: 26, color: t.borde),
          Row(
            children: [
              Expanded(
                child: Text('Total',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: t.texto)),
              ),
              Text(formatoCop(orden.total),
                  style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      color: t.primarioOscuro)),
            ],
          ),
        ],
      ),
    );
  }
}

/// Solo las acciones que permite el estado actual (HU-21, escenario 3).
class _Acciones extends StatelessWidget {
  final OrdenComercio orden;
  final bool guardando;

  const _Acciones({required this.orden, required this.guardando});

  static String _texto(EstadoOrden siguiente) => switch (siguiente) {
        EstadoOrden.aceptada => 'Aceptar orden',
        EstadoOrden.enPreparacion => 'Marcar en preparación',
        EstadoOrden.listaParaRecoger => 'Marcar lista para recoger',
        EstadoOrden.recogida => 'Confirmar recogida',
        _ => siguiente.label,
      };

  Future<void> _rechazar(BuildContext context) async {
    final bloc = context.read<OrdenComercioBloc>();
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('¿Rechazar la orden #${orden.numero}?'),
        content: const Text('Avisaremos al cliente. No se puede deshacer.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Rechazar'),
          ),
        ],
      ),
    );
    if (confirmado == true) {
      bloc.add(EstadoOrdenSolicitado(EstadoOrden.rechazada));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = TemaRol.of(context);
    final siguiente =
        TransicionesOrden.siguiente(orden.estado, orden.tipoEntrega);
    final puedeRechazar = TransicionesOrden.puedeRechazar(orden.estado);
    if (siguiente == null) {
      final terminada =
          orden.estado.completada || orden.estado == EstadoOrden.rechazada;
      return Text(
        terminada
            ? 'Esta orden ya terminó.'
            : 'El repartidor se encarga de recogerla y entregarla.',
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 14, color: t.textoGris),
      );
    }
    return Column(
      children: [
        BotonPrimario(
          texto: _texto(siguiente),
          cargando: guardando,
          onTap: () => context
              .read<OrdenComercioBloc>()
              .add(EstadoOrdenSolicitado(siguiente)),
        ),
        if (puedeRechazar)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: TextButton.icon(
              onPressed: guardando ? null : () => _rechazar(context),
              style:
                  TextButton.styleFrom(foregroundColor: ColoresEstado.rojo),
              icon: const Icon(Icons.close),
              label: const Text('Rechazar orden'),
            ),
          ),
      ],
    );
  }
}
