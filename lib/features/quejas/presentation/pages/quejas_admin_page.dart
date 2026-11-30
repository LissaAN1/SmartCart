import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smartcart/core/pagination/paginated_bloc.dart';
import 'package:smartcart/core/ui/pagination/paginated_list_view.dart';
import 'package:smartcart/core/ui/roles/roles_ui.dart';
import 'package:smartcart/features/quejas/domain/entities/queja.dart';
import 'package:smartcart/features/quejas/presentation/bloc/gestionar_queja_bloc.dart';
import 'package:smartcart/features/quejas/presentation/widgets/queja_card.dart';
import 'package:smartcart/features/quejas/presentation/widgets/respuesta_queja_dialog.dart';

class QuejasAdminPage extends StatelessWidget {
  const QuejasAdminPage({super.key});

  Future<void> _responder(BuildContext context, Queja queja) async {
    final bloc = context.read<GestionarQuejaBloc>();
    final respuesta = await pedirRespuestaQueja(context);
    if (respuesta != null) bloc.add(QuejaResuelta(queja, respuesta));
  }

  @override
  Widget build(BuildContext context) {
    final t = TemaRol.admin;
    return BlocListener<GestionarQuejaBloc, GestionarQuejaState>(
      listenWhen: (anterior, actual) =>
          anterior.status != actual.status &&
          (actual.status == GestionarQuejaStatus.success ||
              actual.status == GestionarQuejaStatus.failure),
      listener: (context, state) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(state.mensaje ?? '')));
        if (state.status == GestionarQuejaStatus.success) {
          context.read<PaginatedBloc<Queja>>().add(PaginatedStarted());
        }
      },
      child: PantallaRol(
        tema: t,
        barraSuperior: BarraTituloRol(
          titulo: 'Quejas',
          mostrarAtras: true,
          acciones: [
            IconButton(
              tooltip: 'Actualizar',
              icon: Icon(Icons.refresh, color: t.texto),
              onPressed: () =>
                  context.read<PaginatedBloc<Queja>>().add(PaginatedStarted()),
            ),
          ],
        ),
        cuerpo: PaginatedListView<Queja>(
          emptyMessage: 'No hay información disponible',
          itemBuilder: (context, queja) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: BlocBuilder<GestionarQuejaBloc, GestionarQuejaState>(
              builder: (context, estado) {
                final ocupado = estado.status == GestionarQuejaStatus.loading;
                return QuejaCard(
                  queja: queja,
                  mostrarAutor: true,
                  ocupado: ocupado,
                  esteOcupado: ocupado && estado.idEnProceso == queja.id,
                  onEnRevision: () => context
                      .read<GestionarQuejaBloc>()
                      .add(QuejaEnRevision(queja)),
                  onResponder: () => _responder(context, queja),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
