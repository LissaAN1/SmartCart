import 'package:flutter/material.dart';
import 'package:smartcart/core/ui/roles/widgets/menu.dart';
import 'package:smartcart/core/ui/roles/widgets/titulo_seccion.dart';
import 'package:smartcart/core/ui/roles/widgets/varios.dart';

class SeccionSoporte extends StatelessWidget {
  final List<ItemMenu> extras;
  final VoidCallback? onQuejas;

  const SeccionSoporte({
    super.key,
    this.extras = const [],
    this.onQuejas,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const TituloSeccion(titulo: 'CUENTA Y SOPORTE'),
        GrupoMenu(
          items: [
            ...extras,
            ItemMenu(
              icono: Icons.feedback_outlined,
              titulo: 'Quejas y reclamos',
              subtitulo: 'Cuéntanos qué salió mal',
              onTap: onQuejas ?? () => mostrarProximamente(context),
            ),
          ],
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}
