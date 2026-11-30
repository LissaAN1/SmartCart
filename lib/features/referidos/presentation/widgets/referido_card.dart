import 'package:flutter/material.dart';
import 'package:smartcart/core/ui/roles/roles_ui.dart';
import 'package:smartcart/core/utils/format_helpers.dart';
import 'package:smartcart/features/referidos/domain/entities/referido.dart';

class ReferidoCard extends StatelessWidget {
  final Referido referido;

  const ReferidoCard({super.key, required this.referido});

  @override
  Widget build(BuildContext context) {
    final t = TemaRol.of(context);
    return TarjetaSuave(
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: t.suave,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.group_add_outlined, color: t.primario),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(referido.nombre,
                    style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: t.texto)),
                const SizedBox(height: 3),
                Text(fechaCorta(referido.creadoEn),
                    style: TextStyle(fontSize: 12.5, color: t.textoGris)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          EtiquetaEstado.marca('+${referido.puntos} pts'),
        ],
      ),
    );
  }
}
