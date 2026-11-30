import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smartcart/components/error_message.dart';
import 'package:smartcart/core/routes/app_routes.dart';
import 'package:smartcart/core/ui/aviso_ui.dart';
import 'package:smartcart/core/ui/roles/roles_ui.dart';
import 'package:smartcart/core/utils/format_helpers.dart';
import 'package:smartcart/features/chat_entrega/presentation/pages/chat_entrega_page.dart';
import 'package:smartcart/features/entregas/domain/entities/entrega.dart';
import 'package:smartcart/features/entregas/domain/entregas_reglas.dart';
import 'package:smartcart/features/entregas/presentation/bloc/ruta_entrega_bloc.dart';
import 'package:smartcart/features/entregas/presentation/pages/confirmar_entrega_page.dart';
import 'package:smartcart/features/entregas/presentation/widgets/entrega_widgets.dart';
import 'package:smartcart/features/seguimiento/presentation/widgets/orden_widgets.dart';
import 'package:smartcart/features/ubicacion/presentation/widgets/mapa_establecimientos.dart';

/// HU-22: "Ruta en curso", como en el diseño: el mapa con el trayecto, el
/// estado del viaje, las paradas (recogida y entrega) y el botón del paso
/// que sigue. Al terminar la entrega muestra "¡Entrega completada!".
///
/// Necesita un `RutaEntregaBloc` arriba en el árbol (lo provee `AppRouter`).
class RutaEntregaPage extends StatelessWidget {
  /// Reloj de la pantalla; las pruebas lo fijan.
  final DateTime Function() ahora;
  final LlamarTelefono llamar;

  const RutaEntregaPage({
    super.key,
    this.ahora = DateTime.now,
    this.llamar = llamarConTelefono,
  });

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<RutaEntregaBloc, RutaEntregaState>(
      listenWhen: (antes, ahora) =>
          ahora.aviso != null && antes.aviso?.id != ahora.aviso?.id,
      listener: (context, state) {
        if (esPantallaActual(context)) mostrarAviso(context, state.aviso!);
      },
      builder: (context, state) {
        final finalizada = state.finalizada;
        return PantallaRol(
          tema: TemaRol.repartidor,
          barraSuperior: BarraTituloRol(
            titulo: finalizada != null ? 'Entrega Finalizada' : 'Ruta en curso',
            mostrarAtras: true,
            onAtras: () => Navigator.of(context).pop(),
          ),
          cuerpo: finalizada != null
              ? _EntregaCompletada(finalizada: finalizada, ahora: ahora())
              : _cuerpo(context, state),
        );
      },
    );
  }

  Widget _cuerpo(BuildContext context, RutaEntregaState state) {
    if (state.status == RutaStatus.failed) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ErrorMessage(
                message: state.errorMessage ?? 'No pudimos cargar tu ruta.',
              ),
              TextButton(
                onPressed: () =>
                    context.read<RutaEntregaBloc>().add(RutaIniciada()),
                child: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      );
    }
    if (state.status != RutaStatus.ready) {
      return const Center(child: CircularProgressIndicator());
    }
    final entrega = state.entrega;
    if (entrega == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.map_outlined,
                  size: 56, color: TemaRol.repartidor.textoGris),
              const SizedBox(height: 12),
              Text(
                EntregasReglas.sinEntregaEnCurso,
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 15, color: TemaRol.repartidor.textoGris),
              ),
            ],
          ),
        ),
      );
    }
    return Column(
      children: [
        Expanded(child: _Ruta(entrega: entrega, llamar: llamar)),
        _BarraAccion(
          entrega: entrega,
          enviando: state.enviando,
          ahora: ahora(),
          llamar: llamar,
        ),
      ],
    );
  }
}

class _Ruta extends StatelessWidget {
  final EntregaEnCurso entrega;
  final LlamarTelefono llamar;

  const _Ruta({required this.entrega, required this.llamar});

  @override
  Widget build(BuildContext context) {
    final t = TemaRol.of(context);
    final comercio = entrega.comercioUbicacion;
    final destino = entrega.ubicacionEntrega;
    // La próxima parada: el comercio hasta recoger; luego, el cliente.
    final proxima = entrega.enCamino ? destino : comercio;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Stack(
          children: [
            if (proxima != null)
              MapaEstablecimientos(
                centro: proxima,
                etiquetaCentro: 'Próxima parada',
                puntos: [
                  if (comercio != null)
                    PuntoMapa(ubicacion: comercio, titulo: entrega.comercio),
                  if (destino != null)
                    PuntoMapa(
                      ubicacion: destino,
                      titulo: EntregasReglas.nombreCorto(entrega.cliente),
                    ),
                ],
                ruta: [
                  if (comercio != null) comercio,
                  if (destino != null) destino,
                ],
                alto: 220,
              )
            else
              Container(
                height: 120,
                decoration: BoxDecoration(
                  color: t.suave,
                  borderRadius: BorderRadius.circular(22),
                ),
                alignment: Alignment.center,
                child: Text(
                  'Sin ubicación en el mapa',
                  style: TextStyle(color: t.textoGris),
                ),
              ),
            Positioned(
              left: 12,
              right: 12,
              top: 12,
              child: _ProximaParada(entrega: entrega),
            ),
          ],
        ),
        const SizedBox(height: 12),
        BotonSuave(
          texto: 'Chat con el cliente',
          icono: Icons.chat_bubble_outline,
          onTap: () => Navigator.of(context).pushNamed(
            AppRoutes.chatEntrega,
            arguments: ChatEntregaArgs(
              idOrden: entrega.idOrden,
              tema: RolTema.repartidor,
              titulo: 'Chat con el cliente',
            ),
          ),
        ),
        TituloSeccion(
          titulo: 'Estado del viaje',
          estilo: EstiloTitulo.grande,
          accion: entrega.enCamino ? '1 parada pendiente' : '2 paradas pendientes',
        ),
        EstadoViaje(entrega: entrega),
        const TituloSeccion(
          titulo: 'Detalle de paradas',
          estilo: EstiloTitulo.grande,
        ),
        TarjetaParada(
          esRecogida: true,
          numero: entrega.numero,
          nombre: entrega.comercio,
          direccion: entrega.comercioDireccion,
          telefono: entrega.comercioTelefono,
          activa: !entrega.enCamino,
          llamar: llamar,
        ),
        const SizedBox(height: 12),
        TarjetaParada(
          esRecogida: false,
          numero: entrega.numero,
          nombre: EntregasReglas.nombreCorto(entrega.cliente),
          direccion: entrega.direccionEntrega ?? 'Ubicación guardada del cliente',
          telefono: entrega.clienteTelefono,
          activa: entrega.enCamino,
          llamar: llamar,
        ),
        const SizedBox(height: 12),
        Text(
          '${entrega.productos == 1 ? '1 producto' : '${entrega.productos} productos'}'
          // Contraentrega: cobra los productos y el domicilio.
          ' · Cobrar al cliente ${formatoCop(entrega.total + entrega.tarifa)}',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12.5, color: t.textoGris),
        ),
      ],
    );
  }
}

/// La pastilla sobre el mapa: "PRÓXIMA PARADA 1.2 km • 4 min  SC-109".
class _ProximaParada extends StatelessWidget {
  final EntregaEnCurso entrega;

  const _ProximaParada({required this.entrega});

  @override
  Widget build(BuildContext context) {
    final t = TemaRol.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: t.superficie.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(Icons.near_me_outlined, size: 20, color: t.primario),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entrega.enCamino ? 'HACIA EL CLIENTE' : 'HACIA EL COMERCIO',
                  style: TextStyle(
                    fontSize: 10.5,
                    letterSpacing: 0.6,
                    color: t.textoGris,
                  ),
                ),
                Text(
                  '${EntregasReglas.distancia(entrega.distanciaM)} • '
                  '${EntregasReglas.tiempo(entrega.distanciaM)}',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: t.texto,
                  ),
                ),
              ],
            ),
          ),
          EtiquetaEstado(
            texto: EntregasReglas.codigoOrden(entrega.numero),
            color: t.primario,
            fondo: t.suave,
          ),
        ],
      ),
    );
  }
}

/// Abajo: distancia y hora estimada de llegada, y el botón del paso que
/// sigue ("Confirmar recogida" o "Confirmar entrega").
class _BarraAccion extends StatelessWidget {
  final EntregaEnCurso entrega;
  final bool enviando;
  final DateTime ahora;
  final LlamarTelefono llamar;

  const _BarraAccion({
    required this.entrega,
    required this.enviando,
    required this.ahora,
    required this.llamar,
  });

  @override
  Widget build(BuildContext context) {
    final t = TemaRol.of(context);
    final minutos = EntregasReglas.minutos(entrega.distanciaM);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: BoxDecoration(
        color: t.superficie,
        border: Border(top: BorderSide(color: t.borde)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: _Dato(
                    etiqueta: 'DISTANCIA TOTAL',
                    valor: EntregasReglas.distancia(entrega.distanciaM),
                  ),
                ),
                _Dato(
                  etiqueta: 'LLEGADA ESTIMADA',
                  valor: minutos == null
                      ? '—'
                      : horaCorta(ahora.add(Duration(minutes: minutos))),
                  alFinal: true,
                  color: t.primario,
                ),
              ],
            ),
            const SizedBox(height: 12),
            BotonPrimario(
              key: const Key('boton-ruta'),
              texto: entrega.enCamino ? 'Confirmar entrega' : 'Confirmar recogida',
              cargando: enviando,
              onTap: () {
                final bloc = context.read<RutaEntregaBloc>();
                if (!entrega.enCamino) {
                  bloc.add(RecogidaConfirmada());
                  return;
                }
                Navigator.of(context).push(MaterialPageRoute<void>(
                  builder: (_) => BlocProvider.value(
                    value: bloc,
                    child: ConfirmarEntregaPage(llamar: llamar),
                  ),
                ));
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _Dato extends StatelessWidget {
  final String etiqueta;
  final String valor;
  final bool alFinal;
  final Color? color;

  const _Dato({
    required this.etiqueta,
    required this.valor,
    this.alFinal = false,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final t = TemaRol.of(context);
    return Column(
      crossAxisAlignment:
          alFinal ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(etiqueta,
            style: TextStyle(
                fontSize: 11, letterSpacing: 0.5, color: t.textoGris)),
        Text(
          valor,
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: color ?? t.texto,
          ),
        ),
      ],
    );
  }
}

/// Escenario 3 terminado: "¡Entrega completada!", la ganancia del viaje, el
/// tiempo y el resumen.
class _EntregaCompletada extends StatelessWidget {
  final EntregaFinalizada finalizada;
  final DateTime ahora;

  const _EntregaCompletada({required this.finalizada, required this.ahora});

  @override
  Widget build(BuildContext context) {
    final t = TemaRol.of(context);
    void volver() => Navigator.of(context).pop();
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        Center(
          child: Container(
            width: 96,
            height: 96,
            decoration: const BoxDecoration(
              color: ColoresEstado.verdeSuave,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.check_rounded,
                size: 56, color: ColoresEstado.verde),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          '¡EXCELENTE TRABAJO!',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
            color: t.texto,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          '¡Entrega completada!',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w900,
            color: t.texto,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Has finalizado el pedido '
          '#${EntregasReglas.codigoOrden(finalizada.numero)} con éxito. '
          'El cliente ya tiene su pedido.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 14, color: t.textoGris),
        ),
        const SizedBox(height: 22),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [t.primario, t.primarioOscuro],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            children: [
              Text(
                'GANANCIA DE ESTE VIAJE',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                  color: t.superficie.withValues(alpha: 0.85),
                ),
              ),
              const SizedBox(height: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '${formatoCop(finalizada.tarifa)} COP',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                    color: t.superficie,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (finalizada.puntos > 0) ...[
          const SizedBox(height: 14),
          TarjetaSuave(
            radio: 20,
            child: Row(
              children: [
                Icon(Icons.bolt, color: t.primario),
                const SizedBox(width: 10),
                Text(
                  '+${finalizada.puntos} Puntos Smart',
                  key: const Key('puntos-entrega'),
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: t.texto,
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: TarjetaMetrica(
                valor: '${finalizada.minutos} min',
                etiqueta: 'tiempo total',
                icono: Icons.schedule,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TarjetaMetrica(
                valor: horaCorta(finalizada.entregadaEn),
                etiqueta: 'entregado',
                icono: Icons.event_available_outlined,
              ),
            ),
          ],
        ),
        const TituloSeccion(titulo: 'Resumen del pedido', estilo: EstiloTitulo.grande),
        TarjetaSuave(
          radio: 20,
          child: Column(
            children: [
              _Linea('Productos', formatoCop(finalizada.total)),
              const SizedBox(height: 10),
              _Linea('Domicilio (tu ganancia)', formatoCop(finalizada.tarifa),
                  negrita: true),
              const SizedBox(height: 10),
              _Linea('Cobrado al cliente',
                  formatoCop(finalizada.total + finalizada.tarifa)),
              if ((finalizada.direccionEntrega ?? '').isNotEmpty) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: t.suave,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.place_outlined, color: t.primario),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Punto de entrega',
                                style: TextStyle(
                                    fontSize: 11.5, color: t.textoGris)),
                            Text(finalizada.direccionEntrega!,
                                style:
                                    TextStyle(fontSize: 14, color: t.texto)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 22),
        BotonPrimario(
          texto: 'Siguiente entrega',
          iconoFinal: Icons.arrow_forward,
          onTap: volver,
        ),
        const SizedBox(height: 10),
        BotonSuave(texto: 'Volver al inicio', onTap: volver),
      ],
    );
  }
}

class _Linea extends StatelessWidget {
  final String texto;
  final String valor;
  final bool negrita;

  const _Linea(this.texto, this.valor, {this.negrita = false});

  @override
  Widget build(BuildContext context) {
    final t = TemaRol.of(context);
    final estilo = TextStyle(
      fontSize: 14.5,
      fontWeight: negrita ? FontWeight.w800 : FontWeight.w400,
      color: negrita ? t.texto : t.textoGris,
    );
    return Row(
      children: [
        Expanded(child: Text(texto, style: estilo)),
        Text(valor, style: estilo),
      ],
    );
  }
}
