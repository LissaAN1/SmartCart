import 'package:flutter/material.dart';
import 'package:smartcart/core/ui/roles/roles_ui.dart';
import 'package:smartcart/core/utils/format_helpers.dart';
import 'package:smartcart/features/entregas/domain/entities/entrega.dart';
import 'package:smartcart/features/entregas/domain/entregas_reglas.dart';
import 'package:smartcart/features/seguimiento/presentation/widgets/orden_widgets.dart';
import 'package:url_launcher/url_launcher.dart';

/// Abre el marcador del teléfono con [numero]. Las pruebas lo reemplazan.
typedef LlamarTelefono = Future<void> Function(String numero);

/// Abre la app de teléfono con el número ya marcado.
Future<void> llamarConTelefono(String numero) async {
  await launchUrl(Uri(scheme: 'tel', path: numero.replaceAll(' ', '')));
}

/// HU-22: la entrega que el repartidor tiene en curso, arriba del Home.
/// Tocarla abre "Ruta en curso".
class TarjetaEntregaEnCurso extends StatelessWidget {
  final EntregaEnCurso entrega;
  final VoidCallback? onAbrir;

  const TarjetaEntregaEnCurso({super.key, required this.entrega, this.onAbrir});

  @override
  Widget build(BuildContext context) {
    final t = TemaRol.of(context);
    final destino = entrega.enCamino
        ? 'Lleva el pedido a ${EntregasReglas.nombreCorto(entrega.cliente)}'
        : 'Recoge el pedido en ${entrega.comercio}';
    return Material(
      color: t.primario,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onAbrir,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: t.superficie.withValues(alpha: 0.18),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  entrega.enCamino
                      ? Icons.two_wheeler
                      : Icons.storefront_outlined,
                  color: t.superficie,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ENTREGA EN CURSO · '
                      '${EntregasReglas.codigoOrden(entrega.numero)}',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                        color: t.superficie.withValues(alpha: 0.85),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      destino,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: t.superficie,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward, color: t.superficie),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Resumen de hoy": entregas, kilómetros y calificación.
class ResumenHoy extends StatelessWidget {
  final ResumenRepartidor resumen;

  const ResumenHoy({super.key, required this.resumen});

  @override
  Widget build(BuildContext context) {
    final calificacion = resumen.calificacion;
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: TarjetaMetrica(
                valor: '${resumen.entregas}',
                etiqueta: resumen.entregas == 1 ? 'entrega' : 'entregas',
                icono: Icons.inventory_2_outlined,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TarjetaMetrica(
                valor: EntregasReglas.distancia(resumen.distanciaM),
                etiqueta: 'recorrido',
                icono: Icons.pedal_bike,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TarjetaMetrica(
                valor:
                    calificacion == null ? '—' : calificacion.toStringAsFixed(1),
                etiqueta: 'calificación',
                icono: Icons.star_border_rounded,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: TarjetaMetrica(
                valor: formatoCop(resumen.propinas),
                etiqueta: 'propinas hoy',
                icono: Icons.volunteer_activism_outlined,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TarjetaMetrica(
                valor: '${resumen.puntosSmart}',
                etiqueta: 'Puntos Smart',
                icono: Icons.bolt,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Una parada de la ruta: recogida en el comercio o entrega al cliente,
/// con su dirección y el botón para llamar.
class TarjetaParada extends StatelessWidget {
  final bool esRecogida;
  final int numero;
  final String nombre;
  final String direccion;
  final String? telefono;

  /// Es la próxima parada (se resalta).
  final bool activa;
  final LlamarTelefono llamar;

  const TarjetaParada({
    super.key,
    required this.esRecogida,
    required this.numero,
    required this.nombre,
    required this.direccion,
    this.telefono,
    this.activa = false,
    this.llamar = llamarConTelefono,
  });

  @override
  Widget build(BuildContext context) {
    final t = TemaRol.of(context);
    final tel = telefono?.trim() ?? '';
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: activa ? t.suave : t.superficie,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: activa ? t.primario.withValues(alpha: 0.3) : t.borde),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 48,
                decoration: BoxDecoration(
                  color: esRecogida ? ColoresEstado.ambarSuave : t.suave,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  esRecogida
                      ? Icons.storefront_outlined
                      : Icons.inventory_2_outlined,
                  color: esRecogida ? ColoresEstado.ambar : t.primario,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${esRecogida ? 'RECOGIDA' : 'ENTREGA'} · '
                      '${EntregasReglas.codigoOrden(numero)}',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                        color: t.textoGris,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      nombre,
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                        color: t.texto,
                      ),
                    ),
                    Text(
                      direccion,
                      style: TextStyle(fontSize: 13, color: t.textoGris),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (tel.isNotEmpty) ...[
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => llamar(tel),
              icon: const Icon(Icons.call_outlined, size: 18),
              // El botón ya pone el texto en un Flexible.
              label: Text(
                'Llamar · $tel',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: t.primario,
                side: BorderSide(color: t.borde),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// "Estado del viaje": aceptada, recogida en el comercio y entrega.
class EstadoViaje extends StatelessWidget {
  final EntregaEnCurso entrega;

  const EstadoViaje({super.key, required this.entrega});

  @override
  Widget build(BuildContext context) {
    final recogida = entrega.recogidaEn;
    final pasos = [
      (
        titulo: 'Pedido aceptado',
        detalle: horaCorta(entrega.asignadaEn),
        hecho: true,
        actual: false,
      ),
      (
        titulo: entrega.comercio,
        detalle: recogida != null
            ? 'Recogido · ${horaCorta(recogida)}'
            : 'Ve a recoger el pedido',
        hecho: recogida != null,
        actual: recogida == null,
      ),
      (
        titulo: EntregasReglas.nombreCorto(entrega.cliente),
        detalle: entrega.enCamino ? 'En camino' : 'Pendiente',
        hecho: false,
        actual: entrega.enCamino,
      ),
    ];
    final t = TemaRol.of(context);
    return TarjetaSuave(
      radio: 20,
      child: Column(
        children: [
          for (var i = 0; i < pasos.length; i++)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: 26,
                    child: Column(
                      children: [
                        Container(
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: pasos[i].hecho ? t.primario : t.superficie,
                            border: Border.all(
                              color: pasos[i].hecho || pasos[i].actual
                                  ? t.primario
                                  : t.borde,
                              width: 2,
                            ),
                          ),
                          child: pasos[i].hecho
                              ? Icon(Icons.check, size: 14, color: t.superficie)
                              : pasos[i].actual
                                  ? Center(
                                      child: Container(
                                        width: 10,
                                        height: 10,
                                        decoration: BoxDecoration(
                                          color: t.primario,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                    )
                                  : null,
                        ),
                        if (i < pasos.length - 1)
                          Expanded(
                            child: Container(
                              width: 2,
                              color: pasos[i].hecho ? t.primario : t.borde,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                          bottom: i < pasos.length - 1 ? 18 : 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            pasos[i].titulo,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: pasos[i].hecho || pasos[i].actual
                                  ? t.texto
                                  : t.textoGris,
                            ),
                          ),
                          Text(
                            pasos[i].detalle,
                            style:
                                TextStyle(fontSize: 12.5, color: t.textoGris),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
