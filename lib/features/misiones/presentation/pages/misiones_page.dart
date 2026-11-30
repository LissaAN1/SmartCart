import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smartcart/core/pagination/paginated_bloc.dart';
import 'package:smartcart/core/routes/app_routes.dart';
import 'package:smartcart/core/ui/pagination/paginated_list_view.dart';
import 'package:smartcart/core/ui/roles/roles_ui.dart';
import 'package:smartcart/features/misiones/domain/entities/mision.dart';
import 'package:smartcart/features/misiones/presentation/widgets/mision_card.dart';

class MisionesPage extends StatelessWidget {
  const MisionesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = TemaRol.colaborador;
    return PantallaRol(
      tema: t,
      barraSuperior: BarraTituloRol(
        titulo: 'Misiones',
        mostrarAtras: true,
        acciones: [
          IconButton(
            tooltip: 'Actualizar',
            icon: Icon(Icons.refresh, color: t.texto),
            onPressed: () =>
                context.read<PaginatedBloc<Mision>>().add(PaginatedStarted()),
          ),
        ],
      ),
      cuerpo: PaginatedListView<Mision>(
        emptyMessage: 'No hay información disponible',
        itemBuilder: (context, mision) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: MisionCard(
            mision: mision,
            onReportar: () => Navigator.of(context)
                .pushNamed(AppRoutes.reporteEstablecimiento),
          ),
        ),
      ),
    );
  }
}
