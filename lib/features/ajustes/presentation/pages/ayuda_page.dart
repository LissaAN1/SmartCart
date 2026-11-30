import 'package:flutter/material.dart';
import 'package:smartcart/core/routes/app_routes.dart';
import 'package:smartcart/core/ui/roles/roles_ui.dart';
import 'package:smartcart/features/ajustes/presentation/widgets/preguntas_frecuentes.dart';

class AyudaPage extends StatelessWidget {
  final RolTema tema;

  const AyudaPage({super.key, required this.tema});

  @override
  Widget build(BuildContext context) {
    final t = TemaRol.de(tema);
    final preguntas = PreguntasFrecuentes.de(tema);
    return PantallaRol(
      tema: t,
      barraSuperior: const BarraTituloRol(
        titulo: 'Ayuda y soporte',
        mostrarAtras: true,
      ),
      cuerpo: ListView(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
        children: [
          const TituloSeccion(titulo: 'PREGUNTAS FRECUENTES'),
          for (final p in preguntas)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: TarjetaSuave(
                child: Theme(
                  data: Theme.of(context)
                      .copyWith(dividerColor: Colors.transparent),
                  child: ExpansionTile(
                    tilePadding: EdgeInsets.zero,
                    childrenPadding: const EdgeInsets.only(bottom: 12),
                    expandedCrossAxisAlignment: CrossAxisAlignment.start,
                    title: Text(p.pregunta,
                        style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            color: t.texto)),
                    children: [
                      Text(p.respuesta,
                          style: TextStyle(fontSize: 13.5, color: t.textoGris)),
                    ],
                  ),
                ),
              ),
            ),
          if (tema != RolTema.admin) ...[
            const SizedBox(height: 14),
            const TituloSeccion(titulo: '¿NECESITAS MÁS AYUDA?'),
            GrupoMenu(
              items: [
                ItemMenu(
                  icono: Icons.feedback_outlined,
                  titulo: 'Quejas y reclamos',
                  subtitulo: 'Cuéntanos tu caso y el administrador te responde',
                  onTap: () => Navigator.of(context)
                      .pushNamed(AppRoutes.quejas, arguments: tema),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
