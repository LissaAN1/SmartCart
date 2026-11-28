// lib/src/features/repartidor/ui/screens/repartidor_home_screen.dart
// Home del REPARTIDOR ("Panel del Mensajero"), con datos reales: la
// disponibilidad (HU-08) y, desde la HU-22, el resumen de hoy, la entrega en
// curso y los pedidos disponibles.
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smartcart/core/pagination/paginated_bloc.dart';
import 'package:smartcart/core/ui/pagination/paginated_list_view.dart';
import 'package:smartcart/core/utils/format_helpers.dart';
import 'package:smartcart/features/entregas/domain/entities/entrega.dart';
import 'package:smartcart/features/entregas/domain/entregas_reglas.dart';
import 'package:smartcart/features/entregas/presentation/widgets/entrega_widgets.dart';
import '../../../../core/ui/roles/roles_ui.dart';
import '../widgets/repartidor_widgets.dart';

/// Solo lo ve un repartidor aprobado. Mientras no lo esté, `RolShell` le
/// muestra `RepartidorEstadoPage` en su lugar (HU-08).
class RepartidorHomeScreen extends StatelessWidget {
  final ValueChanged<int>? onTab;

  /// Disponibilidad guardada del repartidor (dato real).
  final bool enLinea;

  /// `null` mientras se guarda el cambio (el interruptor queda inactivo).
  final ValueChanged<bool>? onCambioDisponible;

  /// HU-22: lo hecho hoy.
  final ResumenRepartidor resumen;

  /// HU-22: la entrega que tiene en curso. Mientras la tenga no acepta otra.
  final EntregaEnCurso? enCurso;
  final VoidCallback? onAbrirRuta;

  /// HU-22: hay un `PaginatedBloc<SolicitudEntrega>` arriba con los pedidos
  /// disponibles. Sin él (por ejemplo en las pruebas de navegación) la
  /// sección muestra el mensaje de lista vacía.
  final bool conSolicitudes;

  /// La solicitud que se está aceptando (su botón queda inactivo).
  final String? aceptando;
  final ValueChanged<SolicitudEntrega>? onAceptar;

  const RepartidorHomeScreen({
    super.key,
    this.onTab,
    this.enLinea = false,
    this.onCambioDisponible,
    this.resumen = const ResumenRepartidor(),
    this.enCurso,
    this.onAbrirRuta,
    this.conSolicitudes = false,
    this.aceptando,
    this.onAceptar,
  });

  static const _padding = EdgeInsets.fromLTRB(16, 18, 16, 32);

  @override
  Widget build(BuildContext context) {
    final mostrarLista = conSolicitudes && enLinea && enCurso == null;
    return PantallaRol(
      tema: TemaRol.repartidor,
      navItems: navRepartidor,
      tabActiva: 0,
      onTab: onTab,
      barraSuperior: const BarraTituloRol(titulo: 'Panel del Mensajero'),
      cuerpo: mostrarLista
          ? PaginatedListView<SolicitudEntrega>(
              padding: _padding,
              encabezado: _encabezado(context),
              emptyMessage: EntregasReglas.sinSolicitudes,
              itemBuilder: (context, s) => Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: PedidoDisponibleCard(
                  key: ValueKey('solicitud-${s.idOrden}'),
                  comercio: s.comercio,
                  codigoOrden: '#${EntregasReglas.codigoOrden(s.numero)}',
                  tarifa: formatoCop(s.tarifa),
                  origen: s.direccionComercio,
                  destino: s.direccionEntrega ?? 'Ubicación guardada del cliente',
                  distancia: EntregasReglas.distancia(s.distanciaM),
                  tiempo: EntregasReglas.tiempo(s.distanciaM),
                  onAceptar: aceptando == null && onAceptar != null
                      ? () => onAceptar!(s)
                      : null,
                ),
              ),
            )
          : ListView(
              padding: _padding,
              children: [
                _encabezado(context),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Text(
                    !enLinea
                        ? EntregasReglas.sinDisponibilidad
                        : enCurso != null
                            ? 'Termina tu entrega en curso para aceptar otra.'
                            : EntregasReglas.sinSolicitudes,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      color: TemaRol.repartidor.textoGris,
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _encabezado(BuildContext context) {
    final entrega = enCurso;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // ══ DISPONIBILIDAD ══
        TarjetaDisponibilidad(
          enLinea: enLinea,
          onCambio: onCambioDisponible,
        ),

        // ══ RESUMEN DEL DÍA ══
        const TituloSeccion(
          titulo: 'RESUMEN DE HOY',
          icono: Icons.trending_up,
        ),
        ResumenHoy(resumen: resumen),

        // ══ ENTREGA EN CURSO ══
        if (entrega != null) ...[
          const SizedBox(height: 16),
          TarjetaEntregaEnCurso(entrega: entrega, onAbrir: onAbrirRuta),
        ],

        // ══ PEDIDOS ══
        if (conSolicitudes)
          BlocBuilder<PaginatedBloc<SolicitudEntrega>,
              PaginatedState<SolicitudEntrega>>(
            builder: (context, state) => _tituloPedidos(
              enLinea && entrega == null ? state.items.length : 0,
            ),
          )
        else
          _tituloPedidos(0),
      ],
    );
  }

  Widget _tituloPedidos(int cuantos) => TituloSeccion(
        titulo: 'Pedidos Disponibles',
        icono: Icons.bolt,
        estilo: EstiloTitulo.grande,
        accion: cuantos > 0 ? '$cuantos cerca' : null,
      );
}
