import 'package:flutter/material.dart';
import 'package:smartcart/core/ui/roles/roles_ui.dart';
import 'package:smartcart/features/canje/domain/entities/canje.dart';
import 'package:smartcart/features/reportes/presentation/reporte_formato.dart';

/// Una fila del historial de canjes: el incentivo, cuándo y los puntos que
/// costó.
class CanjeItem extends StatelessWidget {
  final Canje canje;

  const CanjeItem({super.key, required this.canje});

  @override
  Widget build(BuildContext context) {
    final t = TemaRol.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: t.suave,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.card_giftcard, color: t.primario),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(canje.nombre,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                        color: t.texto)),
                const SizedBox(height: 2),
                Text(formatoFechaHora(canje.creadoEn),
                    style: TextStyle(fontSize: 12.5, color: t.textoGris)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text('-${canje.puntos} pts',
              style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: ColoresEstado.rojo)),
        ],
      ),
    );
  }
}
