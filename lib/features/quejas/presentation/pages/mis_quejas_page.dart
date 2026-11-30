import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smartcart/core/pagination/paginated_bloc.dart';
import 'package:smartcart/core/ui/pagination/paginated_list_view.dart';
import 'package:smartcart/core/ui/roles/roles_ui.dart';
import 'package:smartcart/features/quejas/domain/entities/queja.dart';
import 'package:smartcart/features/quejas/presentation/bloc/enviar_queja_bloc.dart';
import 'package:smartcart/features/quejas/presentation/widgets/queja_card.dart';
import 'package:smartcart/features/quejas/presentation/widgets/queja_form_dialog.dart';

class MisQuejasPage extends StatelessWidget {
  final RolTema tema;

  const MisQuejasPage({super.key, required this.tema});

  Future<void> _nueva(BuildContext context) async {
    final bloc = context.read<EnviarQuejaBloc>();
    final datos = await pedirQueja(context);
    if (datos != null) {
      bloc.add(QuejaEnviada(asunto: datos.asunto, descripcion: datos.descripcion));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = TemaRol.de(tema);
    return BlocListener<EnviarQuejaBloc, EnviarQuejaState>(
      listenWhen: (anterior, actual) =>
          anterior.status != actual.status &&
          (actual.status == EnviarQuejaStatus.success ||
              actual.status == EnviarQuejaStatus.failure),
      listener: (context, state) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(state.mensaje ?? '')));
        if (state.status == EnviarQuejaStatus.success) {
          context.read<PaginatedBloc<Queja>>().add(PaginatedStarted());
        }
      },
      child: PantallaRol(
        tema: t,
        barraSuperior: BarraTituloRol(
          titulo: 'Quejas y reclamos',
          mostrarAtras: true,
          acciones: [
            IconButton(
              tooltip: 'Nueva queja',
              icon: Icon(Icons.add, color: t.texto),
              onPressed: () => _nueva(context),
            ),
          ],
        ),
        cuerpo: PaginatedListView<Queja>(
          emptyMessage: 'Aún no has enviado quejas',
          itemBuilder: (context, queja) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: QuejaCard(queja: queja),
          ),
        ),
      ),
    );
  }
}
