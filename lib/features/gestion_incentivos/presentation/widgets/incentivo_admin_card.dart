import 'package:flutter/material.dart';
import 'package:smartcart/core/ui/roles/roles_ui.dart';
import 'package:smartcart/features/gestion_incentivos/domain/entities/incentivo_admin.dart';

class IncentivoAdminCard extends StatelessWidget {
  final IncentivoAdmin incentivo;
  final VoidCallback? onEditar;

  const IncentivoAdminCard({
    super.key,
    required this.incentivo,
    this.onEditar,
  });

  @override
  Widget build(BuildContext context) {
    final t = TemaRol.of(context);
    return TarjetaSuave(
      onTap: onEditar,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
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
                child: Text(incentivo.nombre,
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: t.texto)),
              ),
              const SizedBox(width: 8),
              Text('${incentivo.costoPuntos} pts',
                  style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: t.primario)),
            ],
          ),
          if (incentivo.descripcion.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(incentivo.descripcion,
                style: TextStyle(fontSize: 13, color: t.textoGris)),
          ],
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: incentivo.activo
                ? EtiquetaEstado.exito('Disponible')
                : EtiquetaEstado.pendiente('Desactivado'),
          ),
        ],
      ),
    );
  }
}
