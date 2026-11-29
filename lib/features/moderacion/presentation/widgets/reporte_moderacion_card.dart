import 'package:flutter/material.dart';
import 'package:smartcart/core/ui/roles/roles_ui.dart';
import 'package:smartcart/features/moderacion/domain/entities/reporte_moderacion.dart';
import 'package:smartcart/features/reportes/presentation/reporte_formato.dart';

/// Un reporte de la bandeja de moderación (HU-27). Los de colaboradores
/// tienen Validar, Rechazar y Sancionar; los de clientes, "Marcar como
/// revisado". Mientras hay una decisión en curso los botones quedan
/// deshabilitados.
class ReporteModeracionCard extends StatelessWidget {
  final ReporteModeracion reporte;
  final bool ocupado;
  final bool esteOcupado;
  final VoidCallback onValidar;
  final VoidCallback onRechazar;
  final VoidCallback onSancionar;
  final VoidCallback onRevisado;

  const ReporteModeracionCard({
    super.key,
    required this.reporte,
    required this.ocupado,
    required this.esteOcupado,
    required this.onValidar,
    required this.onRechazar,
    required this.onSancionar,
    required this.onRevisado,
  });

  @override
  Widget build(BuildContext context) {
    final t = TemaRol.of(context);
    final actual = reporte.precioActual;
    final motivo = reporte.motivo;
    return TarjetaSuave(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(reporte.producto,
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: t.texto)),
              ),
              const SizedBox(width: 8),
              reporte.esDeColaborador
                  ? const EtiquetaEstado.pendiente('Colaborador')
                  : const EtiquetaEstado.info('Cliente'),
            ],
          ),
          const SizedBox(height: 2),
          Text('${reporte.comercio} • ${formatoFechaHora(reporte.creadoEn)}',
              style: TextStyle(fontSize: 12.5, color: t.textoGris)),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _Precio(
                    etiqueta:
                        reporte.esDeColaborador ? 'Reportado' : 'Precio visto',
                    valor: formatoPesos(reporte.precio),
                    destacado: true),
              ),
              Expanded(
                child: _Precio(
                    etiqueta: 'Registrado',
                    valor: actual == null ? 'Sin precio' : formatoPesos(actual)),
              ),
            ],
          ),
          if (motivo != null && motivo.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(motivo, style: TextStyle(fontSize: 13, color: t.textoGris)),
          ],
          const SizedBox(height: 14),
          if (reporte.esDeColaborador) ...[
            Row(
              children: [
                Expanded(
                  child: BotonPrimario(
                    texto: 'Validar',
                    cargando: esteOcupado,
                    onTap: ocupado ? null : onValidar,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: BotonSuave(
                    texto: 'Rechazar',
                    onTap: ocupado ? null : onRechazar,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            BotonSuave(
              texto: 'Sancionar',
              onTap: ocupado ? null : onSancionar,
            ),
          ] else
            BotonPrimario(
              texto: 'Marcar como revisado',
              cargando: esteOcupado,
              onTap: ocupado ? null : onRevisado,
            ),
        ],
      ),
    );
  }
}

class _Precio extends StatelessWidget {
  final String etiqueta;
  final String valor;
  final bool destacado;

  const _Precio({
    required this.etiqueta,
    required this.valor,
    this.destacado = false,
  });

  @override
  Widget build(BuildContext context) {
    final t = TemaRol.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(etiqueta, style: TextStyle(fontSize: 12, color: t.textoGris)),
        Text(valor,
            style: TextStyle(
                fontSize: 16,
                fontWeight: destacado ? FontWeight.w800 : FontWeight.w600,
                color: t.texto)),
      ],
    );
  }
}
