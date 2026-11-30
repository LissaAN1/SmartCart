import 'package:flutter/material.dart';
import 'package:smartcart/core/ui/roles/roles_ui.dart';
import 'package:smartcart/features/quejas/domain/entities/queja.dart';
import 'package:smartcart/features/reportes/presentation/reporte_formato.dart';

class QuejaCard extends StatelessWidget {
  final Queja queja;
  final bool mostrarAutor;
  final bool ocupado;
  final bool esteOcupado;
  final VoidCallback? onEnRevision;
  final VoidCallback? onResponder;

  const QuejaCard({
    super.key,
    required this.queja,
    this.mostrarAutor = false,
    this.ocupado = false,
    this.esteOcupado = false,
    this.onEnRevision,
    this.onResponder,
  });

  @override
  Widget build(BuildContext context) {
    final t = TemaRol.of(context);
    final respuesta = queja.respuesta;
    final resuelta = queja.estado == EstadoQueja.resuelta;
    return TarjetaSuave(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(queja.asunto,
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: t.texto)),
              ),
              const SizedBox(width: 8),
              switch (queja.estado) {
                EstadoQueja.abierta =>
                  EtiquetaEstado.pendiente(queja.estado.nombre),
                EstadoQueja.enRevision => EtiquetaEstado.info(queja.estado.nombre),
                EstadoQueja.resuelta => EtiquetaEstado.exito(queja.estado.nombre),
              },
            ],
          ),
          const SizedBox(height: 4),
          Text(
            mostrarAutor && queja.autor.isNotEmpty
                ? '${queja.autor} · ${formatoFechaHora(queja.creadoEn)}'
                : formatoFechaHora(queja.creadoEn),
            style: TextStyle(fontSize: 12, color: t.textoGris),
          ),
          const SizedBox(height: 10),
          Text(queja.descripcion,
              style: TextStyle(fontSize: 13.5, color: t.texto)),
          if (respuesta != null && respuesta.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text('Respuesta',
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: t.primario)),
            const SizedBox(height: 2),
            Text(respuesta, style: TextStyle(fontSize: 13.5, color: t.texto)),
          ],
          if (!resuelta && onResponder != null) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                if (queja.estado == EstadoQueja.abierta &&
                    onEnRevision != null) ...[
                  Expanded(
                    child: BotonSuave(
                      texto: 'En revisión',
                      onTap: ocupado ? null : onEnRevision,
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: BotonPrimario(
                    texto: 'Responder',
                    cargando: esteOcupado,
                    onTap: ocupado ? null : onResponder,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
