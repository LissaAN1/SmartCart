import 'package:flutter/material.dart';
import 'package:smartcart/core/utils/format_helpers.dart';
import 'package:smartcart/features/orders/domain/entities/orden_comercio.dart';
import 'package:smartcart/features/orders/presentation/widgets/etiqueta_estado_orden.dart';
import 'package:smartcart/features/reportes/presentation/reporte_formato.dart';
import '../../../../core/ui/roles/roles_ui.dart';

/// Pestañas del comercio: 0 Inicio, 1 Orden (HU-21), 2 Catálogo (HU-10),
/// 3 Comunidad (HU-15) y 4 Perfil. Quitamos "Quejas" del prototipo porque
/// ninguna historia la cubre.
const navComercio = [
  ItemNav(Icons.grid_view_outlined, 'Inicio', iconoActivo: Icons.grid_view_rounded),
  ItemNav(Icons.inventory_2_outlined, 'Orden', iconoActivo: Icons.inventory_2),
  ItemNav(Icons.storefront_outlined, 'Catálogo', iconoActivo: Icons.storefront),
  ItemNav(Icons.people_outline, 'Comunidad', iconoActivo: Icons.people),
  ItemNav(Icons.person_outline, 'Perfil', iconoActivo: Icons.person),
];

/// Tarjeta de orden reciente del comercio.
class OrdenComercioCard extends StatelessWidget {
  final OrdenComercio orden;
  final VoidCallback? onVerDetalle;

  const OrdenComercioCard({
    super.key,
    required this.orden,
    this.onVerDetalle,
  });

  @override
  Widget build(BuildContext context) {
    final t = TemaRol.of(context);
    return TarjetaSuave(
      radio: 22,
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
      onTap: onVerDetalle,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text('#${orden.numero}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: t.texto)),
              ),
              Icon(Icons.schedule, size: 15, color: t.textoGris),
              const SizedBox(width: 4),
              Flexible(
                child: Text(formatoFechaHora(orden.creadoEn),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 13, color: t.textoGris)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: EtiquetaEstadoOrden(orden.estado),
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(orden.cliente.isEmpty ? 'Cliente' : orden.cliente,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: t.texto)),
                    const SizedBox(height: 2),
                    Text(
                        '${orden.unidades} ${orden.unidades == 1 ? 'unidad' : 'unidades'}',
                        style: TextStyle(fontSize: 14, color: t.textoGris)),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(formatoCop(orden.total),
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: t.primario)),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Text('Ver detalle',
                          style: TextStyle(fontSize: 13, color: t.primario)),
                      Icon(Icons.chevron_right, size: 18, color: t.primario),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Tarjeta "Tip de Crecimiento" con texto resaltado y botón.
class TarjetaTip extends StatelessWidget {
  final String titulo;
  final String textoAntes;
  final String? resaltado;
  final String textoDespues;
  final String? textoBoton;
  final VoidCallback? onBoton;

  const TarjetaTip({
    super.key,
    required this.titulo,
    required this.textoAntes,
    this.resaltado,
    this.textoDespues = '',
    this.textoBoton,
    this.onBoton,
  });

  @override
  Widget build(BuildContext context) {
    final t = TemaRol.of(context);
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Color.alphaBlend(
            t.primarioOscuro.withValues(alpha: 0.08), t.fondo),
        borderRadius: BorderRadius.circular(26),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(titulo,
              style: TextStyle(
                  fontSize: 17, fontWeight: FontWeight.w700, color: t.texto)),
          const SizedBox(height: 8),
          Text.rich(
            TextSpan(
              style: TextStyle(
                  fontSize: 14.5,
                  height: 1.5,
                  color: t.texto.withValues(alpha: 0.75)),
              children: [
                TextSpan(text: textoAntes),
                if (resaltado != null)
                  TextSpan(
                      text: resaltado,
                      style: TextStyle(
                          color: t.primario, fontWeight: FontWeight.w700)),
                TextSpan(text: textoDespues),
              ],
            ),
          ),
          if (textoBoton != null) ...[
            const SizedBox(height: 18),
            BotonSuave(texto: textoBoton!, onTap: onBoton),
          ],
        ],
      ),
    );
  }
}

enum EstadoQueja { pendiente, resuelto }

/// Queja o reclamo recibido por el comercio.
class QuejaCard extends StatelessWidget {
  final String titulo;
  final String fecha;
  final String descripcion;
  final EstadoQueja estado;
  final VoidCallback? onTap;

  const QuejaCard({
    super.key,
    required this.titulo,
    required this.fecha,
    required this.descripcion,
    required this.estado,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = TemaRol.of(context);
    final resuelta = estado == EstadoQueja.resuelto;
    return TarjetaSuave(
      radio: 22,
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(16, 18, 12, 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
                color: t.suave, borderRadius: BorderRadius.circular(12)),
            child: Icon(resuelta ? Icons.error_outline : Icons.schedule,
                color: t.primario),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(titulo,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w700,
                              color: t.texto)),
                    ),
                    const SizedBox(width: 8),
                    Text(fecha,
                        style: TextStyle(fontSize: 12, color: t.textoGris)),
                  ],
                ),
                const SizedBox(height: 4),
                Text(descripcion,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 13.5, color: t.textoGris)),
                const SizedBox(height: 10),
                resuelta
                    ? const EtiquetaEstado.exito('Resuelto')
                    : const EtiquetaEstado.pendiente('Pendiente'),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 18, left: 4),
            child: Icon(Icons.chevron_right, color: t.textoGris),
          ),
        ],
      ),
    );
  }
}