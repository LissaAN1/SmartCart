import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smartcart/core/pagination/paginated_bloc.dart';
import 'package:smartcart/core/ui/pagination/paginated_list_view.dart';
import 'package:smartcart/core/ui/roles/roles_ui.dart';
import 'package:smartcart/features/canje/domain/entities/canje.dart';
import 'package:smartcart/features/canje/presentation/widgets/canje_item.dart';

/// HU-26: historial de canjes del colaborador. La lista se carga por páginas.
///
/// Necesita un `PaginatedBloc<Canje>` arriba en el árbol (lo provee
/// `AppRouter`).
class MisCanjesPage extends StatelessWidget {
  const MisCanjesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = TemaRol.colaborador;
    return PantallaRol(
      tema: t,
      barraSuperior: BarraTituloRol(
        titulo: 'Mis canjes',
        mostrarAtras: true,
        acciones: [
          IconButton(
            tooltip: 'Actualizar',
            icon: Icon(Icons.refresh, color: t.texto),
            onPressed: () =>
                context.read<PaginatedBloc<Canje>>().add(PaginatedStarted()),
          ),
        ],
      ),
      cuerpo: PaginatedListView<Canje>(
        emptyMessage: 'Aún no has canjeado incentivos.',
        itemBuilder: (context, canje) => CanjeItem(canje: canje),
      ),
    );
  }
}
