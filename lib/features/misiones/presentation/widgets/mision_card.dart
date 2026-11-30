import 'package:flutter/material.dart';
import 'package:smartcart/core/ui/roles/roles_ui.dart';
import 'package:smartcart/features/misiones/domain/entities/mision.dart';

class MisionCard extends StatelessWidget {
  final Mision mision;
  final VoidCallback? onReportar;

  const MisionCard({super.key, required this.mision, this.onReportar});

  @override
  Widget build(BuildContext context) {
    final t = TemaRol.of(context);
    return TarjetaSuave(
      onTap: onReportar,
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: t.suave,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.flag_outlined, color: t.primario),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(mision.producto,
                    style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: t.texto)),
                const SizedBox(height: 3),
                Text('${mision.comercio} • ${mision.motivo.texto}',
                    style: TextStyle(fontSize: 12.5, color: t.textoGris)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          EtiquetaEstado.marca('+${mision.puntos} pts'),
        ],
      ),
    );
  }
}
